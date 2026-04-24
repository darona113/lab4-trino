#!/bin/sh
set -e
trino --server http://localhost:8080 --file /opt/trino/sql/01_star_schema.sql
trino --server http://localhost:8080 --file /opt/trino/sql/02_reports.sql
trino --server http://localhost:8080 --file /opt/trino/sql/03_verification.sql
