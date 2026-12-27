-- Zippto Night Owl — All 12 Business Questions (DuckDB SQL)
-- Night = 00:00 <= IST time < 04:00; launch = 2026-09-28 00:00 IST.
-- orders_clean contains delivered, non-test, deduplicated orders only.

-- Q1: Delivered orders after cleaning (all 16 weeks)
SELECT COUNT(*) AS delivered_orders_all_16_weeks FROM orders_clean;

-- Q2: Net GMV (GMV minus refunds) by city since launch, ranked
SELECT city, ROUND(SUM(gmv),2) AS gross_gmv_inr,
       ROUND(SUM(refund_amount_inr),2) AS refunds_inr,
       ROUND(SUM(gmv-refund_amount_inr),2) AS net_gmv_inr,
       RANK() OVER (ORDER BY SUM(gmv-refund_amount_inr) DESC) AS city_rank
FROM orders_clean WHERE is_since_launch=TRUE
GROUP BY city ORDER BY net_gmv_inr DESC;

-- Q3: Share of orders since launch that are night orders (%)
SELECT COUNT(*) AS total_orders_since_launch,
       SUM(CASE WHEN is_night THEN 1 ELSE 0 END) AS night_orders,
       ROUND(100.0*SUM(CASE WHEN is_night THEN 1 ELSE 0 END)/COUNT(*),2) AS night_order_share_pct
FROM orders_clean WHERE is_since_launch=TRUE;

-- Q4: Average order value (GMV) for night and day orders since launch
SELECT CASE WHEN is_night THEN 'Night' ELSE 'Day' END AS period,
       COUNT(*) AS orders, ROUND(AVG(gmv),2) AS aov_gmv_inr
FROM orders_clean WHERE is_since_launch=TRUE
GROUP BY is_night ORDER BY is_night DESC;

-- Q5: On-time delivery % (delivered_minutes <= promised_minutes)
SELECT CASE WHEN is_night THEN 'Night' ELSE 'Day' END AS period,
       COUNT(*) AS orders,
       SUM(CASE WHEN delivered_minutes<=promised_minutes THEN 1 ELSE 0 END) AS on_time_orders,
       ROUND(100.0*AVG(CASE WHEN delivered_minutes<=promised_minutes THEN 1.0 ELSE 0.0 END),2) AS on_time_pct
FROM orders_clean WHERE is_since_launch=TRUE
GROUP BY is_night ORDER BY is_night DESC;

-- Q6: Contribution margin per order, including every enabled store-night
WITH order_totals AS (
  SELECT is_night, COUNT(*) AS orders,
         SUM(net_revenue_inr-rider_cost_inr-packaging_cost_inr) AS cm_excl_store_inr
  FROM orders_clean WHERE is_since_launch=TRUE GROUP BY is_night
), store_fixed AS (
  SELECT SUM(fixed_night_cost_inr) AS total_night_store_cost_inr FROM store_nights
)
SELECT CASE WHEN o.is_night THEN 'Night' ELSE 'Day' END AS period,
       o.orders, ROUND(o.cm_excl_store_inr/o.orders,2) AS cm_excl_store_per_order_inr,
       ROUND(CASE WHEN o.is_night THEN s.total_night_store_cost_inr ELSE 0 END,2) AS fixed_store_cost_inr,
       ROUND((o.cm_excl_store_inr-CASE WHEN o.is_night THEN s.total_night_store_cost_inr ELSE 0 END)/o.orders,2) AS cm_per_order_inr
FROM order_totals o CROSS JOIN store_fixed s ORDER BY o.is_night DESC;

-- Q7: City with most negative contribution margin per night order
WITH city_night AS (
  SELECT city, COUNT(*) AS night_orders,
         SUM(net_revenue_inr-rider_cost_inr-packaging_cost_inr) AS cm_excl_store_inr
  FROM orders_clean WHERE is_since_launch=TRUE AND is_night=TRUE GROUP BY city
), city_fixed AS (
  SELECT city, COUNT(*) AS store_nights,
         SUM(CASE WHEN order_count=0 THEN 1 ELSE 0 END) AS zero_order_store_nights,
         SUM(fixed_night_cost_inr) AS fixed_night_cost_inr
  FROM store_nights GROUP BY city
)
SELECT n.city,n.night_orders,f.zero_order_store_nights,
       ROUND(n.cm_excl_store_inr-f.fixed_night_cost_inr,2) AS total_night_cm_inr,
       ROUND((n.cm_excl_store_inr-f.fixed_night_cost_inr)/n.night_orders,2) AS night_cm_per_order_inr
FROM city_night n JOIN city_fixed f ON n.city=f.city
ORDER BY night_cm_per_order_inr ASC;

-- Q8: Night repeat rate (% of night customers with >= 2 night orders)
WITH cust_night AS (
  SELECT customer_id,COUNT(*) AS night_orders
  FROM orders_clean WHERE is_since_launch=TRUE AND is_night=TRUE GROUP BY customer_id
)
SELECT COUNT(*) AS night_customers,
       SUM(CASE WHEN night_orders>=2 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0*SUM(CASE WHEN night_orders>=2 THEN 1 ELSE 0 END)/COUNT(*),2) AS night_repeat_rate_pct
FROM cust_night;

-- Q9: Refund rate (refunded GMV as % of GMV) for night and day
SELECT CASE WHEN is_night THEN 'Night' ELSE 'Day' END AS period,
       ROUND(SUM(gmv),2) AS gross_gmv_inr,
       ROUND(SUM(refund_amount_inr),2) AS refunded_gmv_inr,
       ROUND(100.0*SUM(refund_amount_inr)/SUM(gmv),2) AS refund_rate_pct
FROM orders_clean WHERE is_since_launch=TRUE
GROUP BY is_night ORDER BY is_night DESC;

-- Q10: Duplicate order rows removed (raw rows minus distinct order_id)
SELECT COUNT(*) AS raw_rows,COUNT(DISTINCT order_id) AS unique_order_ids,
       COUNT(*)-COUNT(DISTINCT order_id) AS duplicate_order_rows_removed
FROM read_csv_auto('data/raw/orders.csv');

-- Q11: Raw rows with timestamps stamped in UTC ('Z' suffix)
SELECT COUNT(*) AS raw_utc_rows
FROM read_csv('data/raw/orders.csv',types={'created_at':'VARCHAR'})
WHERE RIGHT(TRIM(created_at),1)='Z';

-- Q12: Experiment night orders per assigned user (ITT; include zero-order users)
WITH user_night AS (
  SELECT e.customer_id,e.experiment_group,COALESCE(n.night_orders,0) AS night_orders
  FROM experiment_assignment e
  LEFT JOIN (
    SELECT customer_id,COUNT(*) AS night_orders
    FROM orders_clean WHERE is_since_launch=TRUE AND is_night=TRUE GROUP BY customer_id
  ) n ON e.customer_id=n.customer_id
), grp AS (
  SELECT experiment_group,COUNT(*) AS assigned_users,
         SUM(night_orders) AS total_night_orders,AVG(night_orders) AS night_orders_per_user
  FROM user_night GROUP BY experiment_group
)
SELECT t.assigned_users AS free_delivery_users,c.assigned_users AS control_users,
       ROUND(t.night_orders_per_user,4) AS free_delivery_orders_per_user,
       ROUND(c.night_orders_per_user,4) AS control_orders_per_user,
       ROUND(100.0*(t.night_orders_per_user-c.night_orders_per_user)/c.night_orders_per_user,2) AS pct_lift
FROM grp t JOIN grp c
ON t.experiment_group='free_delivery' AND c.experiment_group='control';
