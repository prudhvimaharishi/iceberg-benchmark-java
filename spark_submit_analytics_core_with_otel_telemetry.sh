#!/bin/bash
set -e

export ICEBERG_SPARK_JAR="gs://pbeerelly-test-jars/jars/iceberg-spark-runtime-4-telemetry.jar,gs://pbeerelly-test-jars/jars/iceberg-gcp-bundle-4-telemetry.jar"
export BENCHMARK_TAG="analytics_core_otel_final"
export BENCHMARK_RUN_ID="${BENCHMARK_TAG}-$(date +%Y%m%d%H%M%S)-$(uuidgen)"

echo "BENCHMARK_RUN_ID: ${BENCHMARK_RUN_ID}"
echo "BENCHMARK_TAG: ${BENCHMARK_TAG}"
echo "ICEBERG_SPARK_JAR: ${ICEBERG_SPARK_JAR}"

sudo /opt/spark/bin/spark-submit \
  --master $SPARK_MASTER_URL \
  --jars $ICEBERG_SPARK_JAR \
  --packages ch.cern.sparkmeasure:spark-measure_2.13:0.27 \
  --conf spark.hadoop.hive.cli.print.header=true \
  --conf spark.eventLog.enabled=false \
  --class com.google.cloud.gcs.IcebergBenchmark \
  --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions \
  --conf spark.sql.catalog.$CATALOG_NAME=org.apache.iceberg.spark.SparkCatalog \
  --conf spark.sql.catalog.$CATALOG_NAME.type=hadoop \
  --conf spark.sql.catalog.$CATALOG_NAME.io-impl=org.apache.iceberg.gcp.gcs.GCSFileIO \
  --conf spark.sql.catalog.$CATALOG_NAME.warehouse=$CATALOG_WAREHOUSE \
  --conf spark.sql.catalog.$CATALOG_NAME.hadoop.fs.AbstractFileSystem.gs.impl=com.google.cloud.hadoop.fs.gcs.GoogleHadoopFS \
  --conf spark.sql.iceberg.vectorization.enabled=true \
  --conf spark.hadoop.fs.AbstractFileSystem.gs.impl=com.google.cloud.hadoop.fs.gcs.GoogleHadoopFS \
  --conf spark.sql.shuffle.partitions=480 \
  --conf spark.dynamicAllocation.enabled=false \
  --conf spark.sql.catalog.$CATALOG_NAME.gcs.analytics-core.enabled=true \
  --conf "spark.sql.catalog.$CATALOG_NAME.gcs.analytics-core.telemetry.opentelemetry.enabled=true" \
  --conf "spark.sql.catalog.$CATALOG_NAME.gcs.analytics-core.telemetry.opentelemetry.provider-type=LOGGING" \
  --conf "spark.sql.catalog.$CATALOG_NAME.gcs.analytics-core.telemetry.opentelemetry.export-interval-seconds=60" \
  --driver-memory 32g \
  --executor-memory 24g \
  --executor-cores 4 \
  --num-executors 32 \
  $BENCHMARK_JAR_PATH \
  --tpcds-dir $TPCDS_QUERIES_FOLDER \
  --tpch-dir $TPCH_QUERIES_FOLDER \
  --tpcds-data-db $TPCDS_DATA_DB \
  --tpch-data-db $TPCH_DATA_DB \
  --catalog-name $CATALOG_NAME \
  --run-id "${BENCHMARK_RUN_ID}" \
  --output-gcs-path $RESULT_OUTPUT_GCS_PATH \
  ${BENCHMARK_TAG:+--tag "${BENCHMARK_TAG}"}