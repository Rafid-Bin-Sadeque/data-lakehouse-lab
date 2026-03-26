# Architecture — How Everything Fits Together

## The One-Line Summary

**Spark computes. MinIO stores. Delta/Iceberg/Hudi are metadata layers. Nessie is a catalog. The JARs teach Spark how to talk to all of them.**

---

## Layer Map

```
┌─────────────────────────────────────────────────────────────┐
│  YOU (notebook)                                             │
│  write PySpark code                                         │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│  COMPUTE LAYER                                              │
│                                                             │
│  jupyter (driver)  ──────►  spark-master                   │
│                                  │                          │
│                          ┌───────┴───────┐                  │
│                    spark-worker-1   spark-worker-2          │
│                    (executes tasks)  (executes tasks)       │
└──────────────────────────┬──────────────────────────────────┘
                           │ read/write files
┌──────────────────────────▼──────────────────────────────────┐
│  STORAGE LAYER                                              │
│                                                             │
│  MinIO  (s3a://delta-lake/, s3a://iceberg/, s3a://hudi/)   │
│  └── stores Parquet files  (the actual data rows)          │
│  └── stores _delta_log/    (Delta metadata)                │
│  └── stores metadata/      (Iceberg metadata)              │
└──────────────────────────┬──────────────────────────────────┘
                           │ table registration (Iceberg only)
┌──────────────────────────▼──────────────────────────────────┐
│  CATALOG LAYER                                              │
│                                                             │
│  Nessie  — tracks which Iceberg tables exist, their        │
│            schemas, and which snapshot is current.         │
│            Like a git repo for table metadata.             │
└─────────────────────────────────────────────────────────────┘
```

---

## What Each Container Does

| Container | Role | Talks to |
|-----------|------|----------|
| `jupyter` | Driver — your code runs here, orchestrates the job | spark-master, MinIO, Nessie |
| `spark-master` | Cluster manager — assigns tasks to workers | spark-worker-1/2 |
| `spark-worker-1/2` | Executors — run tasks in parallel | MinIO (direct) |
| `minio` | Object storage — holds all Parquet + metadata files | - |
| `nessie` | Iceberg catalog — tracks table names, schemas, snapshots | MinIO |
| `minio-init` | One-shot — creates the 4 buckets on first start, then exits | MinIO |

---

## What Each JAR Does

| JAR | Teaches Spark... | Needed for |
|-----|-----------------|------------|
| `delta-spark` | how to read/write Delta format, MERGE, OPTIMIZE, VACUUM | Delta tables |
| `delta-storage` | how to write the `_delta_log/` atomically on S3 | Delta on MinIO/S3 |
| `hadoop-aws` | how to talk to S3-compatible storage over `s3a://` | any s3a:// path |
| `aws-java-sdk-bundle` | the actual HTTP client that calls MinIO's API | any s3a:// path |
| `iceberg-spark-runtime` | how to read/write Iceberg format, partition evolution | Iceberg tables |
| `hudi-spark-bundle` | how to read/write Hudi format, COW vs MOR | Hudi tables |

> `hadoop-aws` + `aws-java-sdk-bundle` are shared by Delta, Iceberg, and Hudi —
> all three ultimately store files on MinIO via `s3a://`.

---

## The Table Formats — What They Actually Are

All three formats store data as **Parquet files on MinIO**. The difference is how they manage metadata:

| Format | Metadata lives in | Catalog needed? |
|--------|------------------|-----------------|
| **Delta** | `_delta_log/` folder alongside the data on MinIO | No — path-based |
| **Iceberg** | `metadata/` folder on MinIO + catalog for table registry | Yes — needs Nessie (or Glue/Hive) |
| **Hudi** | `.hoodie/` folder alongside the data on MinIO | No — path-based |

**Delta and Hudi are self-contained** — point Spark at an `s3a://` path and it finds everything.

**Iceberg needs a catalog** — Nessie maps `nessie.db.table_name` to the actual `s3a://` path and current snapshot. This is what enables Iceberg's branching/tagging features.

---

## What Happens When You Run a Write

```python
df.write.format("delta").mode("overwrite").save("s3a://delta-lake/orders")
```

1. Driver (Jupyter) splits DataFrame into tasks (1 per partition = 4 tasks)
2. Tasks sent to workers via spark-master
3. Each worker writes its partition as a Parquet file directly to MinIO
4. Driver writes `_delta_log/00000000000000000001.json` to MinIO — this is the atomic commit
5. If step 4 never happens (crash), the Parquet files exist but the table is unchanged

```
jupyter ──► spark-master ──► worker-1 ──► MinIO (parquet files)
                         └──► worker-2 ──► MinIO (parquet files)
jupyter ──────────────────────────────────► MinIO (_delta_log commit)
```

---

## The spark-defaults.conf Role

This file is mounted into **all containers** and loaded at Spark startup. It means you never have to configure JARs, S3A credentials, or catalog settings in your notebooks — they're inherited automatically.

```
spark.driver.extraClassPath   /opt/spark-jars/*   ← loads all JARs on driver
spark.executor.extraClassPath /opt/spark-jars/*   ← loads all JARs on workers
spark.hadoop.fs.s3a.endpoint  http://minio:9000   ← points s3a:// at MinIO
spark.sql.extensions          io.delta.sql...     ← enables Delta SQL syntax
spark.sql.catalog.nessie      ...                 ← wires up Iceberg + Nessie
```

---

## Summary

```
Your code
   → runs on Spark (compute)
   → data stored as Parquet on MinIO (storage)
   → Delta/Iceberg/Hudi manage metadata on top of those Parquet files (format layer)
   → Nessie tracks Iceberg table names and snapshots (catalog layer)
   → JARs teach Spark how to speak each format and talk to MinIO
```

MinIO is the only thing that actually holds bytes. Everything else is coordination.
