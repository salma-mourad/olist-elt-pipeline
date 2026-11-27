-- Commandes livrées sans avis client
SELECT COUNT(DISTINCT order_id) FROM analytics.fact_order_items
WHERE order_status = 'delivered' AND review_score IS NULL;
