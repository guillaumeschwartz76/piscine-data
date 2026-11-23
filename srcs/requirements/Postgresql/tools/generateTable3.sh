#!/bin/bash

echo "generateTable 3 clean"

name_Table3="customers"

psql -d piscineds -c "
DELETE FROM customers AS a
USING customers AS b
WHERE a.ctid < b.ctid
AND a.event_time = b.event_time
AND a.event_type = b.event_type
AND a.product_id = b.product_id
AND a.user_id = b.user_id
AND a.user_session = b.user_session

SELECT event_time, event_type, product_id,
    LAG(event_time) OVER (
        PARTITION BY user_id, user_session, event_type, product_id
        ORDER BY event_time) AS previous_time
FROM customers;