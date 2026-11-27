-- 1. Volume et chiffre d'affaires (commandes livrées)
SELECT
    COUNT(*)                                             AS total_articles,
    COUNT(DISTINCT order_id)                             AS total_commandes,
    ROUND(SUM(price), 2)                                 AS chiffre_affaires,
    ROUND(SUM(freight_value), 2)                         AS frais_de_port,
    ROUND(SUM(price) / COUNT(DISTINCT order_id), 2)      AS panier_moyen
FROM analytics.fact_order_items
WHERE order_status = 'delivered';
