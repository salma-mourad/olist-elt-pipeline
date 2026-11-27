-- Dimension calendrier, couvrant toute la période des commandes
CREATE TABLE analytics.dim_date AS
SELECT
    d::DATE                          AS date_key,
    EXTRACT(YEAR    FROM d)::INT     AS year,
    EXTRACT(QUARTER FROM d)::INT     AS quarter,
    EXTRACT(MONTH   FROM d)::INT     AS month,
    TO_CHAR(d, 'YYYY-MM')            AS year_month,
    EXTRACT(DAY     FROM d)::INT     AS day,
    EXTRACT(ISODOW  FROM d)::INT     AS weekday,      -- 1 = lundi ... 7 = dimanche
    EXTRACT(ISODOW  FROM d) IN (6, 7) AS is_weekend
FROM generate_series(
        (SELECT MIN(order_purchase_timestamp::TIMESTAMP)::DATE FROM raw.orders),
        (SELECT MAX(order_purchase_timestamp::TIMESTAMP)::DATE FROM raw.orders),
        INTERVAL '1 day'
     ) AS d;

ALTER TABLE analytics.dim_date ADD PRIMARY KEY (date_key);
