-- 4. Note client vs délai de livraison et frais de port
SELECT
    review_score                                         AS note,
    COUNT(DISTINCT order_id)                             AS total_commandes,
    ROUND(AVG(delivery_days), 1)                         AS delai_moyen_jours,
    ROUND(AVG(freight_value), 2)                         AS frais_port_moyens,
    ROUND(SUM(price), 2)                                 AS chiffre_affaires
FROM analytics.fact_order_items
WHERE order_status = 'delivered' AND review_score IS NOT NULL
GROUP BY review_score
ORDER BY review_score DESC;
