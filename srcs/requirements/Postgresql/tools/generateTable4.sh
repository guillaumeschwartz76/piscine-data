#!/bin/bash
set -euo pipefail

echo "generateTable 4 suppression doublon"

psql -d piscineds -v ON_ERROR_STOP=1 -c "
-- 1. Suppression des doublons strictement identiques
DELETE FROM customers AS a
USING customers AS b
WHERE a.ctid < b.ctid
  AND a.event_time IS NOT DISTINCT FROM b.event_time
  AND a.event_type IS NOT DISTINCT FROM b.event_type
  AND a.product_id IS NOT DISTINCT FROM b.product_id
  AND a.price IS NOT DISTINCT FROM b.price
  AND a.user_id IS NOT DISTINCT FROM b.user_id
  AND a.user_session IS NOT DISTINCT FROM b.user_session;

-- 2. Suppression des événements répétés à une seconde d'intervalle ou moins
WITH ordered_events AS (
    SELECT
        ctid,
        event_time,
        LAG(event_time) OVER (
            PARTITION BY user_id, user_session, event_type, product_id
            ORDER BY event_time, ctid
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
"