-- Date de livraison antérieure à la date d'achat
SELECT COUNT(DISTINCT order_id) FROM analytics.fact_order_items WHERE delivered_at < purchased_at;
