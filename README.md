# Lakehouse Learning Environment

A local data platform for learning **PySpark, Delta Lake, Apache Iceberg, and Apache Hudi**.
Simulates a real multi-node data engineering setup on your laptop using Docker.

## What's inside

```
1 Spark Master + 2 Workers (Spark 3.5.3)
MinIO               → local S3-compatible object storage
Nessie              → git-like catalog for Iceberg tables
JupyterLab          → notebook workspace
```

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Docker Desktop | 4.x+ | https://www.docker.com/products/docker-desktop |
| make | any | comes with macOS/Linux |

> **Windows users:** run commands inside WSL2

---

## Quickstart

### 1. Clone the repo
```bash
git clone <repo-url>
cd lake
```

### 2. Download JARs (one-time, ~1.2 GB)
```bash
make setup
```
This downloads the Delta Lake, Iceberg, Hudi, and S3A JARs into `./jars/`.
JARs are gitignored — every teammate runs this once.

### 3. Start the cluster
```bash
make start
```
First run builds the Docker image (~5 min). Subsequent starts take ~20 seconds.

### 4. Open your workspace

| URL | What it is |
|-----|-----------|
| http://localhost:8888 | JupyterLab — write notebooks here |
| http://localhost:8080 | Spark Master UI — see cluster and running jobs |
| http://localhost:8081 | Worker 1 UI |
| http://localhost:8082 | Worker 2 UI |
| http://localhost:9001 | MinIO Console — browse S3 buckets (minioadmin / minioadmin123) |
| http://localhost:19120 | Nessie API — Iceberg catalog |
| http://localhost:4040 | Spark App UI — appears only when a job is running |

---

## SparkSession (use this in every notebook)

```python
from pyspark.sql import SparkSession

spark = SparkSession.builder \
    .master("spark://spark-master:7077") \
    .appName("your-app-name") \
    .getOrCreate()
```

---

## S3 buckets

MinIO auto-creates these buckets on first start:

| Bucket | Purpose |
|--------|---------|
| `delta-lake` | Delta Lake tables |
| `iceberg` | Iceberg tables |
| `hudi` | Hudi tables |
| `data` | raw / input data |

S3 path format: `s3a://bucket-name/path/to/table`

---

## Project structure

```
lake/
├── Makefile                    ← all commands (setup, start, stop, clean, logs)
├── docker-compose.yml          ← defines all 7 services
├── .env                        ← MinIO credentials
├── docker/
│   ├── Dockerfile              ← single image for Spark + Jupyter (built once)
│   └── start.sh                ← JupyterLab startup script
├── conf/
│   └── spark-defaults.conf     ← Spark config: extensions, catalogs, S3A settings
├── scripts/
│   └── download_jars.sh        ← downloads all JARs (run via make setup)
├── jars/                       ← gitignored, populated by make setup
├── notebooks/                  ← your learning notebooks go here
└── data/                       ← sample datasets
```

---

## Common commands

```bash
make setup    # download JARs (run once)
make start    # start all containers
make stop     # stop all containers
make restart  # stop + start
make clean    # stop + delete all data (MinIO volumes)
make logs     # tail logs from all containers
make status   # show running containers
```

---

## Tips

- **Kill a job** → use http://localhost:4040 (Jobs tab)
- **Kill an app** → use http://localhost:8080 (kills the whole SparkSession)
- **Rebuild the image** after Dockerfile changes → `make restart`
- **Fresh start** → `make clean && make start`
- **Spark App UI (4040)** only works while a SparkSession is active in a notebook

---

## Learning notebooks

Work through these in order:

| Notebook | Topic | Status |
|----------|-------|--------|
| `00_environment_check.ipynb` | Verify cluster, workers, MinIO | ✅ Done |
| `01_pyspark_fundamentals.ipynb` | Lazy eval, DAG, shuffle, AQE, partitions | ✅ Done |
| `02_delta_lake.ipynb` | ACID transactions, time travel, schema evolution, upserts, compaction, VACUUM | ✅ Done |
| `03_iceberg_nessie.ipynb` | Iceberg catalogs, Nessie branching | 🔜 Coming |
| `04_hudi.ipynb` | COW vs MOR, upserts, incremental queries | 🔜 Coming |
