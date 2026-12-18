#!/bin/bash
set -euo pipefail

echo "== Enrichissement de customers =="

psql -v ON_ERROR_STOP=1 -d piscineds <<'SQL'
-- 1. Ajout des colonnes à customers
ALTER TABLE customers
    ADD COLUMN IF NOT EXISTS category_id BIGINT,
    ADD COLUMN IF NOT EXISTS category_code VARCHAR(255),
    ADD COLUMN IF NOT EXISTS brand VARCHAR(255);

-- 2. Table temporaire dédupliquée des items
DROP TABLE IF EXISTS items_temp;
CREATE TABLE items_temp AS
SELECT
    product_id,
    MAX(category_id) AS category_id,
    MAX(NULLIF(TRIM(category_code), '')) AS category_code,
    MAX(NULLIF(TRIM(brand), '')) AS brand
FROM items
GROUP BY product_id;

-- protection anti doublons
CREATE UNIQUE INDEX IF NOT EXISTS idx_items_temp_product_id
    ON items_temp (product_id);

-- 3. Paramètres de session prudents pour éviter de saturer la RAM de la VM
SET LOCAL work_mem = '64MB';
SET LOCAL temp_buffers = '64MB';
SET LOCAL synchronous_commit = off;

-- 4. Mise à jour directe en une seule requête
UPDATE customers AS c
SET
    category_id = i.category_id,
    category_code = i.category_code,
    brand = i.brand
FROM items_temp AS i
WHERE c.product_id = i.product_id;

-- 5. Nettoyage de la table temporaire
DROP TABLE IF EXISTS items_temp;

-- 6. Vérification rapide
SELECT
    COUNT(*) AS total_evenements,
    COUNT(category_id) AS avec_categorie,
    COUNT(category_code) AS avec_code_categorie,
    COUNT(brand) AS avec_marque
FROM customers;
SQL

echo "== Enrichissement terminé =="
