#!/usr/bin/env bash
#
# End-to-end runner for the VoltDB column-masking demo.
# Compiles the UDF, loads it into the running VoltDB, creates the schema,
# inserts sample data and runs the masked vs. unmasked queries.
#
# Prereq: VoltDB is already running and reachable on localhost:21212.

set -euo pipefail

VOLT_HOME="/Users/biplab/Downloads/voltdb-mac-14.0.1-x86_64"
DEMO_DIR="${VOLT_HOME}/masking_demo"
SQLCMD="${VOLT_HOME}/bin/sqlcmd"
VOLT_JAR="${VOLT_HOME}/voltdb/voltdb-14.0.1.jar"

cd "${DEMO_DIR}"

echo "==> [1/6] Compiling MaskingUtils.java"
rm -rf build && mkdir -p build
javac --release 11 -classpath "${VOLT_JAR}" -d build src/myapp/functions/MaskingUtils.java

echo "==> [2/6] Packaging masking-udf.jar"
jar cf masking-udf.jar -C build .

echo "==> [3/6] Resetting any prior functions/table"
"${SQLCMD}" < 01_reset.sql

echo "==> [4/6] Loading UDF classes into VoltDB"
echo "LOAD CLASSES masking-udf.jar;" | "${SQLCMD}"

echo "==> [5/6] Creating schema + registering functions + loading data"
"${SQLCMD}" < 02_schema.sql
"${SQLCMD}" < 03_data.sql

echo "==> [6/6] Running queries (raw vs. masked)"
"${SQLCMD}" < 04_queries.sql

echo "==> Done."
