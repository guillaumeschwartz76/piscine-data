#!/bin/bash
set -euo pipefail

echo "generateTable 2 items"

repertoire="/tmp/csv/item"
fichier_items="$repertoire/item.csv"

if [ -d "$repertoire" ] && [ -f "$fichier_items" ]; then
    echo "repertoir csv item found"

    psql -d piscineds -v ON_ERROR_STOP=1 -c "DROP TABLE IF EXISTS items;"

    psql -d piscineds -v ON_ERROR_STOP=1 -c "CREATE TABLE items (
        product_id INTEGER,
        category_id BIGINT,
        category_code VARCHAR(50),
        brand VARCHAR(50)
    );"

    psql -d piscineds -v ON_ERROR_STOP=1 -c "\copy items FROM '$fichier_items' DELIMITER ',' CSV HEADER;"
    psql -d piscineds -v ON_ERROR_STOP=1 -c "GRANT ALL PRIVILEGES ON TABLE \"items\" TO \"gschwart\";"

    echo "items table create"
else
    echo "repertoir csv item or item.csv not found: erreur" >&2
    exit 1
fi