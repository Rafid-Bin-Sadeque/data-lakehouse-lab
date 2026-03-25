#!/bin/bash
# Dynamically find the py4j zip so we don't hardcode the version
PY4J_ZIP=$(ls ${SPARK_HOME}/python/lib/py4j-*.zip 2>/dev/null | head -1)

if [ -z "$PY4J_ZIP" ]; then
  echo "ERROR: py4j zip not found in ${SPARK_HOME}/python/lib/"
  exit 1
fi

export PYTHONPATH="${SPARK_HOME}/python:${PY4J_ZIP}"

echo "SPARK_HOME: ${SPARK_HOME}"
echo "PYTHONPATH: ${PYTHONPATH}"
echo "Starting JupyterLab..."

exec python3 -m jupyterlab \
  --ip=0.0.0.0 --port=8888 \
  --no-browser --allow-root \
  --ServerApp.token="" --ServerApp.password="" \
  --notebook-dir=/home/notebooks
