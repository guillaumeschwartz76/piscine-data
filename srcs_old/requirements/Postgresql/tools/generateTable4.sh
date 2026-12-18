

#!/bin/bash

echo "generateTable 4 clean"

name_Table3="customers"

psql -d piscineds -c "
-- 1. Suppression des doublons strictement identiques
-- self join

DELETE FROM customers AS a
USING customers AS b
WHERE a.ctid < b.ctid
AND a.event_time = b.event_time
AND a.event_type = b.event_type
AND a.product_id = b.product_id
AND a.user_id = b.user_id
AND a.user_session = b.user_session;


-- 2. Suppression des événements répétés à une seconde d'intervalle
-- donnée temporairement stocker cte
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
WHERE c.ctid = d.ctid;"
