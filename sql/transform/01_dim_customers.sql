-- Dimension clients
CREATE TABLE analytics.dim_customers AS
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    INITCAP(customer_city)  AS customer_city,
    UPPER(customer_state)   AS customer_state
FROM raw.customers;

ALTER TABLE analytics.dim_customers ADD PRIMARY KEY (customer_id);
