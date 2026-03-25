#!/usr/bin/env bash
# Downloads all required JARs into ./jars/
# Run this ONCE before starting the cluster: make setup
# All versions are pinned for Spark 3.5.x / Scala 2.12

set -e

JAR_DIR="$(dirname "$0")/../jars"
mkdir -p "$JAR_DIR"

MAVEN="https://repo1.maven.org/maven2"

download() {
  local name="$1"
  local url="$2"
  local file="$JAR_DIR/$(basename "$url")"

  if [ -f "$file" ]; then
    echo "  [skip] $name already exists"
    return
  fi

  echo "  [download] $name ..."
  if ! curl -fsSL "$url" -o "$file"; then
    echo "  [ERROR] Failed to download $name from $url"
    rm -f "$file"
    exit 1
  fi
  echo "  [ok] $name"
}

echo ""
echo "=== Delta Lake 3.3.2 (Spark 3.5, Scala 2.12) ==="
download "delta-spark"   "$MAVEN/io/delta/delta-spark_2.12/3.3.2/delta-spark_2.12-3.3.2.jar"
download "delta-storage" "$MAVEN/io/delta/delta-storage/3.3.2/delta-storage-3.3.2.jar"

echo ""
echo "=== Apache Iceberg 1.9.1 (Spark 3.5, Scala 2.12) ==="
download "iceberg-spark-runtime" "$MAVEN/org/apache/iceberg/iceberg-spark-runtime-3.5_2.12/1.9.1/iceberg-spark-runtime-3.5_2.12-1.9.1.jar"

echo ""
echo "=== Apache Hudi 1.0.2 (Spark 3.5, Scala 2.12) ==="
# NOTE: Hudi 1.1+ switched default artifact to Scala 2.13. 1.0.2 is the last Scala 2.12 build.
download "hudi-bundle" "$MAVEN/org/apache/hudi/hudi-spark3.5-bundle_2.12/1.0.2/hudi-spark3.5-bundle_2.12-1.0.2.jar"

echo ""
echo "=== Hadoop AWS + AWS SDK (for S3A / MinIO) ==="
download "hadoop-aws"         "$MAVEN/org/apache/hadoop/hadoop-aws/3.3.6/hadoop-aws-3.3.6.jar"
download "aws-java-sdk-bundle" "$MAVEN/com/amazonaws/aws-java-sdk-bundle/1.12.367/aws-java-sdk-bundle-1.12.367.jar"

echo ""
echo "All JARs downloaded to $JAR_DIR"
echo "Total size: $(du -sh "$JAR_DIR" | cut -f1)"
echo ""
echo "Next step: make start"
