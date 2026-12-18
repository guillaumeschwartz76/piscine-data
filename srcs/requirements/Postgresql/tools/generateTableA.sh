#!/bin/bash
set -euo pipefail

echo "== Enrichissement de la table customers A =="

psql -v ON_ERROR_STOP=1 -d piscineds <<'SQL'

DROP TABLE IF EXISTS items_temp;

CREATE TABLE items_temp AS
SELECT
    product_id,
    MAX(category_id) AS category_id,
    MAX(NULLIF(TRIM(category_code), '')) AS category_code,
    MAX(NULLIF(TRIM(brand), '')) AS brand
FROM items
GROUP BY product_id;

CREATE UNIQUE INDEX IF NOT EXISTS idx_items_temp_product_id ON items_temp (product_id);

-- Vérification : une seule ligne par product_id
SELECT
    COUNT(*) AS total_lignes,
    COUNT(DISTINCT product_id) AS produits_distincts
FROM items_temp;

-- Fusion sans perdre aucun événement de customers (LEFT JOIN)
DROP TABLE IF EXISTS customers_enriched;

CREATE TABLE customers_enriched AS
SELECT
    c.*,
    i.category_id,
    i.category_code,
    i.brand
FROM customers AS c
LEFT JOIN items_temp AS i
    ON c.product_id = i.product_id;

-- Vérification qu'aucune ligne de customers n'a été perdue
SELECT
    (SELECT COUNT(*) FROM customers) AS count_avant,
    (SELECT COUNT(*) FROM customers_enriched) AS count_apres,
    COUNT(category_id) AS evenements_avec_categorie,
    COUNT(category_code) AS evenements_avec_code_categorie,
    COUNT(brand) AS evenements_avec_marque
FROM customers_enriched;

-- Remplacement propre de la table customers
DROP TABLE customers;
ALTER TABLE customers_enriched RENAME TO customers;
DROP TABLE IF EXISTS items_temp;

SQL

echo "== ajout complement termine =="