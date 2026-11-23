#!/bin/bash

echo "generateTable 6"

tableName="customers"

psql -d piscineds -c "
SELECT *
FROM customers
LEFT JOIN items
USING (product_id);
"