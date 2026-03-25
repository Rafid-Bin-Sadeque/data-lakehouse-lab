# Single image used by spark-master, spark-worker-1, spark-worker-2, and jupyter.
# Each service overrides CMD in docker-compose.yml.

FROM eclipse-temurin:17-jre-jammy

# ─── System dependencies ──────────────────────────────────────────────────────
RUN apt-get update && apt-get install -y \
    python3 python3-pip curl wget procps \
    && rm -rf /var/lib/apt/lists/* \
    && ln -sf /usr/bin/python3 /usr/bin/python

# ─── Spark 3.5.3 ─────────────────────────────────────────────────────────────
ENV SPARK_VERSION=3.5.3
ENV SPARK_HOME=/opt/spark
ENV PATH="${PATH}:${SPARK_HOME}/bin:${SPARK_HOME}/sbin"
ENV PYSPARK_PYTHON=python3
ENV PYSPARK_DRIVER_PYTHON=python3

RUN wget -q "https://archive.apache.org/dist/spark/spark-${SPARK_VERSION}/spark-${SPARK_VERSION}-bin-hadoop3.tgz" \
    -O /tmp/spark.tgz \
    && tar -xzf /tmp/spark.tgz -C /opt/ \
    && mv "/opt/spark-${SPARK_VERSION}-bin-hadoop3" "${SPARK_HOME}" \
    && rm /tmp/spark.tgz

# ─── Python packages ──────────────────────────────────────────────────────────
# delta-spark is installed with --no-deps because it would pull pyspark (300MB+)
# which we already have from the Spark install above.
# pyiceberg uses pyarrow for file I/O (no heavy s3fs/aiobotocore chain).
RUN pip3 install --no-cache-dir \
    jupyterlab==4.4.0 \
    boto3 \
    pandas \
    pyarrow \
    faker \
    && pip3 install --no-cache-dir --no-deps delta-spark==3.3.0 \
    && pip3 install --no-cache-dir "pyiceberg[pyarrow]"

# ─── Jupyter startup script ───────────────────────────────────────────────────
COPY start.sh /start.sh
RUN chmod +x /start.sh

WORKDIR /opt/spark

EXPOSE 7077 8080 8081 8082 8888 4040 4041
