-- Commandes « delivered » sans date de livraison
SELECT COUNT(DISTINCT order_id) FROM analytics.fact_order_items
WHERE order_status = 'delivered' AND delivered_at IS NULL;
