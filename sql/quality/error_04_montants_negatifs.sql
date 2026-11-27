-- Prix et frais de port positifs
SELECT COUNT(*) FROM analytics.fact_order_items WHERE price < 0 OR freight_value < 0;
