# Lake — Local Lakehouse Learning Environment

## What this project is
A local data platform for learning PySpark, Delta Lake, Apache Iceberg, and Apache Hudi.
Simulates a real multi-node data engineering setup using Docker Compose.

## Stack
- **Spark 3.5.3** — compute engine (1 master + 2 workers, 2 cores/2GB each)
- **MinIO** — S3-compatible object storage (simulates AWS S3)
- **Nessie** — Git-like catalog for Iceberg tables
- **JupyterLab** — notebook workspace

## Key URLs
- Jupyter Lab:    http://localhost:8888
- Spark Master:   http://localhost:8080
- Worker 1:       http://localhost:8081
- Worker 2:       http://localhost:8082
- MinIO Console:  http://localhost:9001  (minioadmin / minioadmin123)
- Nessie API:     http://localhost:19120/api/v1
- Spark App UI:   http://localhost:4040  (only when a job is running)

## MinIO buckets
- `delta-lake` — Delta Lake tables
- `iceberg`    — Iceberg tables (warehouse path: s3a://iceberg/warehouse)
- `hudi`       — Hudi tables
- `data`       — raw/input data

## How to start
```bash
make setup   # download JARs (~1.2GB, only needed once)
make start   # build image + start all containers
make stop    # stop containers
make clean   # stop + delete all data volumes
```

## JARs (in ./jars/, gitignored — run make setup)
- delta-spark_2.12-3.3.2.jar + delta-storage-3.3.2.jar
- iceberg-spark-runtime-3.5_2.12-1.9.1.jar
- hudi-spark3.5-bundle_2.12-1.0.2.jar
- hadoop-aws-3.3.6.jar + aws-java-sdk-bundle-1.12.367.jar

## SparkSession template (use in every notebook)
```python
from pyspark.sql import SparkSession

spark = SparkSession.builder \
    .master("spark://spark-master:7077") \
    .appName("your-app-name") \
    .getOrCreate()
```

## Learning progress
- [x] 00_environment_check   — cluster, workers, MinIO connectivity
- [x] 01_pyspark_fundamentals — lazy eval, DAG, shuffle, AQE, partitions
- [ ] 02_delta_lake
- [ ] 03_iceberg_nessie
- [ ] 04_hudi

## Key concepts covered so far
- Transformations (lazy) vs Actions (trigger execution)
- DAG and Whole-Stage Codegen
- Shuffle = stage boundary = data moves across workers
- AQE intercepts after shuffle, coalesces small partitions
- defaultParallelism = total cores, shuffle.partitions = 200 default
- Kill jobs from 4040, not 8080 (8080 kills entire application)
