-- 5. Top 15 des catégories par chiffre d'affaires
SELECT
    p.category                                           AS categorie,
    COUNT(DISTINCT f.order_id)                           AS total_commandes,
    ROUND(SUM(f.price), 2)                               AS chiffre_affaires,
    ROUND(AVG(f.review_score), 2)                        AS note_moyenne
FROM analytics.fact_order_items f
JOIN analytics.dim_products p ON p.product_id = f.product_id
WHERE f.order_status = 'delivered'
GROUP BY p.category
ORDER BY chiffre_affaires DESC
LIMIT 15;
