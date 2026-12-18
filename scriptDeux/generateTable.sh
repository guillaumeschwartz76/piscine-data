#!/bin/bash
set -euo pipefail

echo "generate table begin"

repertoire="/tmp/csv/customer"

if [ -d "$repertoire" ]; then
    echo "repertoir csv customer found"
else
    echo "repertoir csv customer not found: erreur" >&2
    exit 1
fi

for fichier in "$repertoire"/*.csv; do
    [ -e "$fichier" ] || continue

    filename=$(basename "$fichier")
    clean_name="${filename%%.*}"

    psql -d piscineds -v ON_ERROR_STOP=1 -c "DROP TABLE IF EXISTS \"$clean_name\";"

    psql -d piscineds -v ON_ERROR_STOP=1 -c "CREATE TABLE \"$clean_name\" (
        event_time TIMESTAMPTZ,
        event_type VARCHAR(50),
        product_id INTEGER,
        price NUMERIC(10,2),
        user_id BIGINT,
        user_session UUID
    );"

    psql -d piscineds -v ON_ERROR_STOP=1 -c "\COPY \"$clean_name\" FROM '$fichier' DELIMITER ',' CSV HEADER;"
    psql -d piscineds -v ON_ERROR_STOP=1 -c "GRANT ALL PRIVILEGES ON TABLE \"$clean_name\" TO \"gschwart\";"

    echo "$clean_name table create"
done