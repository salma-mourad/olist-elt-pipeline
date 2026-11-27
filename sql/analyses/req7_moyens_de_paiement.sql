-- 7. Moyens de paiement
SELECT
    main_payment_type                                    AS moyen_paiement,
    COUNT(DISTINCT order_id)                             AS total_commandes,
    ROUND(SUM(price), 2)                                 AS chiffre_affaires,
    ROUND(AVG(payment_installments), 1)                  AS nb_mensualites_moyen
FROM analytics.fact_order_items
WHERE order_status = 'delivered' AND main_payment_type IS NOT NULL
GROUP BY main_payment_type
ORDER BY total_commandes DESC;
