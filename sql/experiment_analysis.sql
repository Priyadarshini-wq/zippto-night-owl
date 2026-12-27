-- Zippto Night Owl — Free-Delivery Experiment Analysis (DuckDB SQL)
-- Denominator is experiment_assignment, including users with zero orders.

-- 1. Sample Ratio Mismatch (group sizes)
SELECT experiment_group,COUNT(*) AS assigned_users,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),2) AS share_pct
FROM experiment_assignment GROUP BY experiment_group ORDER BY experiment_group;

-- 2. City balance across assigned groups
SELECT c.city,e.experiment_group,COUNT(*) AS users
FROM experiment_assignment e JOIN customers c ON e.customer_id=c.customer_id
GROUP BY c.city,e.experiment_group ORDER BY c.city,e.experiment_group;

-- 3. Pre-launch baseline check (Weeks 1-8)
WITH pre AS (
  SELECT customer_id,COUNT(*) AS pre_orders,SUM(gmv) AS pre_gmv
  FROM orders_clean WHERE is_since_launch=FALSE GROUP BY customer_id
)
SELECT e.experiment_group,COUNT(*) AS assigned_users,
       ROUND(AVG(COALESCE(p.pre_orders,0)),4) AS pre_orders_per_user,
       ROUND(AVG(COALESCE(p.pre_gmv,0)),2) AS pre_gmv_per_user
FROM experiment_assignment e LEFT JOIN pre p ON e.customer_id=p.customer_id
GROUP BY e.experiment_group;

-- 4. Intent-to-treat post-launch night outcomes per assigned user
WITH night AS (
  SELECT customer_id,COUNT(*) AS night_orders,SUM(gmv) AS night_gmv,
         SUM(delivery_fee) AS night_fees,
         SUM(contribution_margin_excl_store_inr) AS night_var_cm
  FROM orders_clean WHERE is_since_launch=TRUE AND is_night=TRUE GROUP BY customer_id
)
SELECT e.experiment_group,COUNT(*) AS assigned_users,
       SUM(CASE WHEN COALESCE(n.night_orders,0)>=1 THEN 1 ELSE 0 END) AS converters,
       ROUND(100.0*AVG(CASE WHEN COALESCE(n.night_orders,0)>=1 THEN 1.0 ELSE 0.0 END),2) AS conversion_pct,
       SUM(COALESCE(n.night_orders,0)) AS total_night_orders,
       ROUND(AVG(COALESCE(n.night_orders,0)),4) AS night_orders_per_user,
       ROUND(AVG(COALESCE(n.night_gmv,0)),2) AS night_gmv_per_user,
       ROUND(AVG(COALESCE(n.night_var_cm,0)),2) AS night_var_cm_per_user,
       ROUND(SUM(COALESCE(n.night_gmv,0))/NULLIF(SUM(COALESCE(n.night_orders,0)),0),2) AS aov_inr,
       ROUND(SUM(COALESCE(n.night_fees,0))/NULLIF(SUM(COALESCE(n.night_orders,0)),0),2) AS avg_delivery_fee_inr
FROM experiment_assignment e LEFT JOIN night n ON e.customer_id=n.customer_id
GROUP BY e.experiment_group ORDER BY e.experiment_group;

-- 5. Weekly novelty effect: orders per assigned user by launch week
WITH grp_sizes AS (
  SELECT experiment_group,COUNT(*) AS n_users FROM experiment_assignment GROUP BY experiment_group
), wk AS (
  SELECT launch_week_num,experiment_group,COUNT(*) AS night_orders
  FROM orders_clean WHERE is_since_launch=TRUE AND is_night=TRUE
  GROUP BY launch_week_num,experiment_group
)
SELECT w.launch_week_num,w.experiment_group,w.night_orders,g.n_users,
       ROUND(1.0*w.night_orders/g.n_users,4) AS orders_per_user
FROM wk w JOIN grp_sizes g ON w.experiment_group=g.experiment_group
ORDER BY w.launch_week_num,w.experiment_group;
