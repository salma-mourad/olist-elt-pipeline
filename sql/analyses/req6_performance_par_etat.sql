-- 6. Ventes, délais et retards par État du client
SELECT
    c.customer_state                                     AS etat,
    COUNT(DISTINCT f.order_id)                           AS total_commandes,
    ROUND(SUM(f.price), 2)                               AS chiffre_affaires,
    ROUND(AVG(f.delivery_days), 1)                       AS delai_moyen_jours,
    ROUND(100.0 * AVG(CASE WHEN f.is_late THEN 1 ELSE 0 END), 1) AS taux_retard_pct,
    ROUND(AVG(f.review_score), 2)                        AS note_moyenne
FROM analytics.fact_order_items f
JOIN analytics.dim_customers c ON c.customer_id = f.customer_id
WHERE f.order_status = 'delivered' AND f.delivered_at IS NOT NULL
GROUP BY c.customer_state
ORDER BY chiffre_affaires DESC;
