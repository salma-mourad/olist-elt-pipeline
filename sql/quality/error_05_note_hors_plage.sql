-- Note client entre 1 et 5 (ou absente)
SELECT COUNT(*) FROM analytics.fact_order_items WHERE review_score NOT BETWEEN 1 AND 5;
