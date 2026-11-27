-- Vue « à plat » pour Tableau : faits + toutes les dimensions
CREATE VIEW analytics.v_order_items AS
SELECT
    f.*,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    s.seller_city,
    s.seller_state,
    p.category,
    p.weight_g,
    d.year,
    d.quarter,
    d.month,
    d.year_month,
    d.weekday,
    d.is_weekend
FROM analytics.fact_order_items f
JOIN analytics.dim_customers c ON c.customer_id = f.customer_id
JOIN analytics.dim_sellers   s ON s.seller_id   = f.seller_id
JOIN analytics.dim_products  p ON p.product_id  = f.product_id
JOIN analytics.dim_date      d ON d.date_key    = f.date_key;
