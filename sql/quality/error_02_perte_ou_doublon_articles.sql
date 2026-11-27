-- Autant de lignes dans la table de faits que d'articles bruts (ni perte, ni doublon après les jointures)
SELECT ABS((SELECT COUNT(*) FROM raw.order_items) - (SELECT COUNT(*) FROM analytics.fact_order_items));
