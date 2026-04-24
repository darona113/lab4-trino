#!/bin/sh
set -e

echo "Waiting for Trino catalog connectivity..."
until trino --server http://trino:8080 --execute "SHOW CATALOGS" >/dev/null 2>&1; do
  sleep 5
done

echo "Running ETL star schema..."
trino --server http://trino:8080 --file /opt/trino/sql/01_star_schema.sql

echo "Running marts..."
trino --server http://trino:8080 --file /opt/trino/sql/02_reports.sql

echo "Running verification..."
trino --server http://trino:8080 --file /opt/trino/sql/03_verification.sql

echo "Done."
