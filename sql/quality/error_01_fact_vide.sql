-- La table de faits ne doit pas être vide
SELECT CASE WHEN COUNT(*) = 0 THEN 1 ELSE 0 END FROM analytics.fact_order_items;
