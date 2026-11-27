-- 3. Impact des retards de livraison sur la satisfaction
SELECT
    is_late                                              AS en_retard,
    COUNT(DISTINCT order_id)                             AS total_commandes,
    ROUND(AVG(delivery_days), 1)                         AS delai_moyen_jours,
    ROUND(AVG(estimated_days), 1)                        AS delai_estime_jours,
    ROUND(AVG(review_score), 2)                          AS note_moyenne
FROM analytics.fact_order_items
WHERE order_status = 'delivered' AND is_late IS NOT NULL
GROUP BY is_late
ORDER BY is_late;
