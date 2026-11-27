-- Dimension produits (catégorie traduite en anglais)
CREATE TABLE analytics.dim_products AS
SELECT
    p.product_id,
    p.product_category_name                                   AS category_pt,
    COALESCE(t.product_category_name_english,
             p.product_category_name, 'unknown')              AS category,
    p.product_photos_qty::INT                                 AS photos_qty,
    p.product_weight_g::NUMERIC                               AS weight_g,
    p.product_length_cm::NUMERIC                              AS length_cm,
    p.product_height_cm::NUMERIC                              AS height_cm,
    p.product_width_cm::NUMERIC                               AS width_cm
FROM raw.products p
LEFT JOIN raw.category_translation t
       ON t.product_category_name = p.product_category_name;

ALTER TABLE analytics.dim_products ADD PRIMARY KEY (product_id);
