-- Clés étrangères obligatoires
SELECT COUNT(*) FROM analytics.fact_order_items
WHERE customer_id IS NULL OR product_id IS NULL OR seller_id IS NULL OR date_key IS NULL;
