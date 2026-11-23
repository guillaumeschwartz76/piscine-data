#!/bin/bash

echo "generateTable 2 customers"

name_Table="customers"

psql -d piscineds -c "DROP TABLE IF EXISTS \"$name_Table\";"

psql -d piscineds -c "CREATE TABLE \"$name_Table\" (
event_time TIMESTAMPTZ,
event_type VARCHAR(50),
product_id INTEGER,
price NUMERIC(10,2),
user_id BIGINT,
user_session UUID
);"

echo "création table customers"
psql -d piscineds -c "GRANT ALL PRIVILEGES ON TABLE \"$name_Table\" TO \"gschwart\";"



# UNION ALL fusionne les tables et conserve les doublons contrairement a UNION
psql -d piscineds -c "
INSERT INTO customers
SELECT *
FROM data_2022_oct
UNION ALL
SELECT *
FROM data_2022_nov
UNION ALL
SELECT *
FROM data_2022_dec
UNION ALL
SELECT *
FROM data_2023_jan;"

#ou l'on crée la table customers avec les colonnes et les types de la 1er table
#CREATE TABLE customers AS
#SELECT * FROM data_2022_oct
#UNION ALL
#SELECT * FROM data_2022_nov
#UNION ALL
#SELECT * FROM data_2022_dec
#UNION ALL
#SELECT * FROM data_2023_jan;