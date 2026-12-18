#!/bin/bash
set -euo pipefail

echo "generateTable 3 customers and Union all"

name_Table="customers"

psql -d piscineds -v ON_ERROR_STOP=1 -c "DROP TABLE IF EXISTS \"$name_Table\";"

psql -d piscineds -v ON_ERROR_STOP=1 -c "CREATE TABLE \"$name_Table\" (
    event_time TIMESTAMPTZ,
    event_type VARCHAR(50),
    product_id INTEGER,
    price NUMERIC(10,2),
    user_id BIGINT,
    user_session UUID
);"

echo "création table customers"
psql -d piscineds -v ON_ERROR_STOP=1 -c "GRANT ALL PRIVILEGES ON TABLE \"$name_Table\" TO \"gschwart\";"

# UNION ALL fusionne les tables et conserve les doublons contrairement à UNION
psql -d piscineds -v ON_ERROR_STOP=1 -c "
INSERT INTO customers
SELECT * FROM data_2022_oct
UNION ALL
SELECT * FROM data_2022_nov
UNION ALL
SELECT * FROM data_2022_dec
UNION ALL
SELECT * FROM data_2023_jan
UNION ALL
SELECT * FROM data_2023_feb;"