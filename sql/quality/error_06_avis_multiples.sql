-- Une commande = une seule note dans la table de faits
SELECT COUNT(*) FROM (
    SELECT order_id FROM analytics.fact_order_items
    GROUP BY order_id HAVING COUNT(DISTINCT review_score) > 1
) t;
