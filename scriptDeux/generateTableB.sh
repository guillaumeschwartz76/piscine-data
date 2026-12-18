#!/bin/bash
set -euo pipefail

echo "== Enrichissement de customers par lots (sans DROP) =="

psql -v ON_ERROR_STOP=1 -d piscineds <<'SQL'
ALTER TABLE customers
    ADD COLUMN IF NOT EXISTS category_id BIGINT,
    ADD COLUMN IF NOT EXISTS category_code VARCHAR(255),
    ADD COLUMN IF NOT EXISTS brand VARCHAR(255);

DROP TABLE IF EXISTS items_temp;
CREATE TABLE items_temp AS
SELECT
    product_id,
    MAX(category_id) AS category_id,
    MAX(NULLIF(TRIM(category_code), '')) AS category_code,
    MAX(NULLIF(TRIM(brand), '')) AS brand
FROM items
GROUP BY product_id;

CREATE INDEX IF NOT EXISTS idx_items_temp_product_id ON items_temp (product_id);
CREATE INDEX IF NOT EXISTS idx_customers_product_id_null_cat
    ON customers (product_id)
    WHERE category_id IS NULL AND category_code IS NULL AND brand IS NULL;
SQL

# Mise à jour par tranches de 500 000 lignes (ajuste selon la RAM de ta VM)
BATCH_SIZE=500000

while true; do
    UPDATED=$(psql -v ON_ERROR_STOP=1 -t -A -d piscineds <<SQL
WITH batch AS (
    SELECT ctid
    FROM customers
    WHERE category_id IS NULL
      AND category_code IS NULL
      AND brand IS NULL
    LIMIT ${BATCH_SIZE}
),
upd AS (
    UPDATE customers AS c
    SET
        category_id = i.category_id,
        category_code = i.category_code,
        brand = i.brand
    FROM batch AS b
    JOIN items_temp AS i ON i.product_id = (SELECT product_id FROM customers WHERE ctid = b.ctid)
    WHERE c.ctid = b.ctid
    RETURNING 1
)
SELECT COUNT(*) FROM upd;
SQL
)
    echo "Lignes mises à jour dans ce lot : ${UPDATED:-0}"
    [ "${UPDATED:-0}" -eq 0 ] && break
done

psql -v ON_ERROR_STOP=1 -d piscineds -c "DROP TABLE IF EXISTS items_temp;"
