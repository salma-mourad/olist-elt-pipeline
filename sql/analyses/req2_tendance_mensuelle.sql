-- 2. Tendance mensuelle des ventes et panier moyen
SELECT
    d.year_month                                         AS mois,
    COUNT(DISTINCT f.order_id)                           AS total_commandes,
    ROUND(SUM(f.price), 2)                               AS chiffre_affaires,
    ROUND(SUM(f.price) / COUNT(DISTINCT f.order_id), 2)  AS panier_moyen
FROM analytics.fact_order_items f
JOIN analytics.dim_date d ON d.date_key = f.date_key
WHERE f.order_status = 'delivered'
GROUP BY d.year_month
ORDER BY d.year_month;
