#!/bin/bash
set -e

export TPCH_QUERIES_FOLDER=/home/pbeerelly_google_com/java-benchmark-iceberg/queries/tpch
export TPCDS_QUERIES_FOLDER=/home/pbeerelly_google_com/java-benchmark-iceberg/queries/tpcds
export JAVA_BENCHMARK_DIR=/home/pbeerelly_google_com/java-benchmark-iceberg
export SPARK_MASTER_URL=spark://10.182.15.235:7077
export RESULT_OUTPUT_GCS_PATH=gs://pbeerelly-test-jars/ajay-benchmarking-results/partitioned
export SPARK_HOME=/opt/spark
export CATALOG_NAME="gcs_prod_partitioned"
export CATALOG_WAREHOUSE="gs://gcs-hyd-iceberg-benchmark-warehouse/partitioned_warehouse"

# Compile benchmark runner
cd $JAVA_BENCHMARK_DIR
sudo mkdir -p /tmp/spark-events
sudo chmod 1777 /tmp/spark-events
mvn clean package
chmod +x *.sh
export BENCHMARK_JAR_PATH="$(find $JAVA_BENCHMARK_DIR/target -name 'java-benchmarking-iceberg-*-jar-with-dependencies.jar')"
if [ -z "$BENCHMARK_JAR_PATH" ]; then
    echo "Error: Benchmark JAR not found!"
    exit 1
fi

# RUN With SF1
TPCDS_DATA_DB="tpcds_sf1" TPCH_DATA_DB="tpch_sf1" ./spark_submit_without_analytics_core.sh
TPCDS_DATA_DB="tpcds_sf1" TPCH_DATA_DB="tpch_sf1" ./spark_submit_with_analytics_core.sh
TPCDS_DATA_DB="tpcds_sf1" TPCH_DATA_DB="tpch_sf1" ./spark_submit_analytics_core_with_otel_telemetry.sh

# # RUN With SF10
TPCDS_DATA_DB="tpcds_sf10" TPCH_DATA_DB="tpch_sf10" ./spark_submit_without_analytics_core.sh
TPCDS_DATA_DB="tpcds_sf10" TPCH_DATA_DB="tpch_sf10" ./spark_submit_with_analytics_core.sh
TPCDS_DATA_DB="tpcds_sf10" TPCH_DATA_DB="tpch_sf10" ./spark_submit_analytics_core_with_otel_telemetry.sh
# # RUN With SF100
TPCDS_DATA_DB="tpcds_sf100" TPCH_DATA_DB="tpch_sf100" ./spark_submit_without_analytics_core.sh
TPCDS_DATA_DB="tpcds_sf100" TPCH_DATA_DB="tpch_sf100" ./spark_submit_with_analytics_core.sh
TPCDS_DATA_DB="tpcds_sf100" TPCH_DATA_DB="tpch_sf100" ./spark_submit_analytics_core_with_otel_telemetry.sh

# # RUN With SF1000
TPCDS_DATA_DB="tpcds_sf1000" TPCH_DATA_DB="tpch_sf1000" ./spark_submit_analytics_core_with_otel_telemetry.sh
TPCDS_DATA_DB="tpcds_sf1000" TPCH_DATA_DB="tpch_sf1000" ./spark_submit_with_analytics_core.sh
TPCDS_DATA_DB="tpcds_sf1000" TPCH_DATA_DB="tpch_sf1000" ./spark_submit_without_analytics_core.sh

