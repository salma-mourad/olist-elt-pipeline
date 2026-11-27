-- Dimension vendeurs
CREATE TABLE analytics.dim_sellers AS
SELECT
    seller_id,
    seller_zip_code_prefix,
    INITCAP(seller_city)  AS seller_city,
    UPPER(seller_state)   AS seller_state
FROM raw.sellers;

ALTER TABLE analytics.dim_sellers ADD PRIMARY KEY (seller_id);
