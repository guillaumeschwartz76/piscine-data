#!/bin/bash

echo "generateTable 3 clean"

name_Table3="customers"

psql -d piscineds -c "

WITH duplicates AS (
    SELECT
        ctid,
        event_time,
        LAG(event_time) OVER (
            PARTITION BY user_id, user_session, event_type, product_id
            ORDER BY event_time
        ) AS previous_time
    FROM customers
)
DELETE FROM customers
WHERE ctid IN (
    SELECT ctid
    FROM duplicates
    WHERE event_time - previous_time <= INTERVAL '1 second'
);"