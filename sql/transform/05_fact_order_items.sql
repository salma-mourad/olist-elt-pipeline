-- Table de faits : une ligne par article commandé (grain = order_id + order_item_id)
CREATE TABLE analytics.fact_order_items AS
WITH orders AS (
    SELECT
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp::TIMESTAMP       AS purchased_at,
        order_approved_at::TIMESTAMP              AS approved_at,
        order_delivered_carrier_date::TIMESTAMP   AS shipped_at,
        order_delivered_customer_date::TIMESTAMP  AS delivered_at,
        order_estimated_delivery_date::TIMESTAMP  AS estimated_delivery_at
    FROM raw.orders
),
-- Un seul avis par commande : le plus récent
reviews AS (
    SELECT order_id, review_score::INT AS review_score
    FROM (
        SELECT
            order_id,
            review_score,
            ROW_NUMBER() OVER (
                PARTITION BY order_id
                ORDER BY review_answer_timestamp::TIMESTAMP DESC
            ) AS rn
        FROM raw.order_reviews
    ) r
    WHERE rn = 1
),
-- Paiements agrégés par commande
payments AS (
    SELECT
        order_id,
        SUM(payment_value::NUMERIC)                                        AS order_payment_total,
        MAX(payment_installments::INT)                                     AS payment_installments,
        (ARRAY_AGG(payment_type ORDER BY payment_value::NUMERIC DESC))[1]  AS main_payment_type
    FROM raw.order_payments
    GROUP BY order_id
)
SELECT
    i.order_id,
    i.order_item_id::INT                                        AS order_item_id,
    o.customer_id,
    i.product_id,
    i.seller_id,
    o.purchased_at::DATE                                        AS date_key,
    o.order_status,
    o.purchased_at,
    o.approved_at,
    o.shipped_at,
    o.delivered_at,
    o.estimated_delivery_at,
    i.shipping_limit_date::TIMESTAMP                            AS shipping_limit_at,
    i.price::NUMERIC(10, 2)                                     AS price,
    i.freight_value::NUMERIC(10, 2)                             AS freight_value,
    ROUND((EXTRACT(EPOCH FROM o.delivered_at - o.purchased_at) / 86400)::NUMERIC, 2)
                                                                AS delivery_days,
    ROUND((EXTRACT(EPOCH FROM o.estimated_delivery_at - o.purchased_at) / 86400)::NUMERIC, 2)
                                                                AS estimated_days,
    CASE WHEN o.delivered_at IS NULL THEN NULL
         ELSE o.delivered_at > o.estimated_delivery_at END      AS is_late,
    r.review_score,
    p.main_payment_type,
    p.payment_installments
FROM raw.order_items i
JOIN orders        o ON o.order_id = i.order_id
LEFT JOIN reviews  r ON r.order_id = i.order_id
LEFT JOIN payments p ON p.order_id = i.order_id;

ALTER TABLE analytics.fact_order_items
    ADD PRIMARY KEY (order_id, order_item_id),
    ADD FOREIGN KEY (customer_id) REFERENCES analytics.dim_customers (customer_id),
    ADD FOREIGN KEY (product_id)  REFERENCES analytics.dim_products  (product_id),
    ADD FOREIGN KEY (seller_id)   REFERENCES analytics.dim_sellers   (seller_id),
    ADD FOREIGN KEY (date_key)    REFERENCES analytics.dim_date      (date_key);

CREATE INDEX ON analytics.fact_order_items (date_key);
CREATE INDEX ON analytics.fact_order_items (order_status);
