#!/bin/bash
set -euo pipefail

echo "generateTable 4 suppression doublon"

psql -d piscineds -v ON_ERROR_STOP=1 <<'SQL'

-- Augmente la mémoire disponible pour les tris
-- Attention : à adapter à la RAM de ta VM
SET work_mem = '128MB';

WITH ordered_events AS (
    SELECT
        ctid,
        event_time,
        LAG(event_time) OVER (
            PARTITION BY
                user_id,
                user_session,
                event_type,
                product_id
            ORDER BY
                event_time,
                ctid
        ) AS previous_time
    FROM customers
),
duplicates AS (
    SELECT ctid
    FROM ordered_events
    WHERE previous_time IS NOT NULL
      AND event_time - previous_time <= INTERVAL '1 second'
)
DELETE FROM customers AS c
USING duplicates AS d
WHERE c.ctid = d.ctid;

SQL

echo "Suppression terminée"