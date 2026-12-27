-- Zippto Night Owl — Data Quality Audit Checks (DuckDB SQL)
-- Run against the cleaned DuckDB tables after the cleaning pipeline.

SELECT 'duplicate_delivered_order_ids' AS check_name,
       COUNT(*)-COUNT(DISTINCT order_id) AS violation_count,
       CASE WHEN COUNT(*)=COUNT(DISTINCT order_id) THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders_clean;

SELECT 'invalid_city_names' AS check_name,COUNT(*) AS violation_count,
       CASE WHEN COUNT(*)=0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders_clean WHERE city NOT IN ('Bengaluru','Mumbai','Gurugram','Hyderabad');

SELECT 'test_orders_present' AS check_name,COUNT(*) AS violation_count,
       CASE WHEN COUNT(*)=0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders_clean WHERE is_test=TRUE;

SELECT 'non_delivered_orders_present' AS check_name,COUNT(*) AS violation_count,
       CASE WHEN COUNT(*)=0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders_clean WHERE status<>'DELIVERED';

SELECT 'orphan_refunds' AS check_name,COUNT(*) AS violation_count,
       CASE WHEN COUNT(*)=0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM refunds_clean r LEFT JOIN orders_clean o ON r.base_order_id=o.order_id
WHERE o.order_id IS NULL;

SELECT 'refund_reconciliation_diff' AS check_name,
       ROUND(ABS((SELECT SUM(refund_amount_inr) FROM orders_clean)-
                 (SELECT SUM(ABS(gmv)) FROM refunds_clean)),4) AS violation_count,
       CASE WHEN ABS((SELECT SUM(refund_amount_inr) FROM orders_clean)-
                     (SELECT SUM(ABS(gmv)) FROM refunds_clean))<0.01
            THEN 'PASS' ELSE 'FAIL' END AS status;

SELECT 'null_critical_fields' AS check_name,COUNT(*) AS violation_count,
       CASE WHEN COUNT(*)=0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders_clean
WHERE order_id IS NULL OR customer_id IS NULL OR store_id IS NULL OR rider_id IS NULL
   OR city IS NULL OR created_at_ist IS NULL OR gmv IS NULL OR delivered_minutes IS NULL;

SELECT 'pre_launch_night_orders' AS check_name,COUNT(*) AS violation_count,
       CASE WHEN COUNT(*)=0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders_clean WHERE is_since_launch=FALSE AND is_night=TRUE;

SELECT 'non_night_store_at_night' AS check_name,COUNT(*) AS violation_count,
       CASE WHEN COUNT(*)=0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders_clean o JOIN stores s ON o.store_id=s.store_id
WHERE o.is_night=TRUE AND s.night_enabled=FALSE;

SELECT 'invalid_numeric_values' AS check_name,COUNT(*) AS violation_count,
       CASE WHEN COUNT(*)=0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM orders_clean
WHERE gmv<=0 OR discount<0 OR delivery_fee<0 OR delivered_minutes<0 OR promised_minutes<=0;

SELECT COUNT(*) AS total_store_nights,COUNT(DISTINCT store_id) AS night_enabled_stores,
       COUNT(DISTINCT order_date_ist) AS distinct_nights,
       SUM(CASE WHEN order_count=0 THEN 1 ELSE 0 END) AS zero_order_store_nights,
       SUM(fixed_night_cost_inr) AS total_night_store_fixed_cost_inr
FROM store_nights;

SELECT experiment_group,COUNT(*) AS assigned_users,
       COUNT(DISTINCT customer_id) AS distinct_users
FROM experiment_assignment GROUP BY experiment_group ORDER BY experiment_group;
