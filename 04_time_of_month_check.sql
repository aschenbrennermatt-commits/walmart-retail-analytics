-- Is a holiday lift real, or just the time of month?
-- Lift = week revenue / average revenue of the weeks 2 and 3 before and after, minus 1.
-- Early month = week starts on the 31st to the 6th. Late month = week starts on the 17th to the 23rd.
-- Tables: dbo.fact_sales and dbo.dim_week, built in 03_build_star_schema.ipynb.

-- Query 1: all stores together. Compare each event with ordinary early and late weeks.
WITH weekly AS (
    SELECT k.week_index, k.week_start, k.major_event, SUM(f.revenue) AS revenue
    FROM dbo.fact_sales AS f
    JOIN dbo.dim_week AS k ON k.wm_yr_wk = f.wm_yr_wk
    GROUP BY k.week_index, k.week_start, k.major_event
),
lift AS (
    SELECT a.week_index, a.week_start, a.major_event,
           a.revenue / AVG(b.revenue) - 1 AS lift
    FROM weekly AS a
    JOIN weekly AS b ON ABS(b.week_index - a.week_index) IN (2, 3)
    GROUP BY a.week_index, a.week_start, a.major_event, a.revenue
),
labelled AS (
    SELECT lift,
           CASE
               WHEN major_event <> 'No major event' THEN major_event
               WHEN DAY(week_start) >= 31 OR DAY(week_start) <= 6 THEN 'Ordinary week: early month'
               WHEN DAY(week_start) BETWEEN 17 AND 23 THEN 'Ordinary week: late month'
               ELSE 'Ordinary week: other'
           END AS week_type
    FROM lift
)
SELECT week_type,
       COUNT(*) AS weeks,
       100 * AVG(lift) AS avg_lift_pct,
       100 * MIN(lift) AS min_lift_pct,
       100 * MAX(lift) AS max_lift_pct
FROM labelled
GROUP BY week_type
ORDER BY avg_lift_pct DESC;

-- Query 2: Thanksgiving against ordinary late-month weeks, for each store and department.
-- min_thanksgiving_pct above 0 means the lift was positive every year.
WITH weekly AS (
    SELECT f.store_id, f.dept_id, k.week_index, k.week_start, k.major_event,
           SUM(f.revenue) AS revenue
    FROM dbo.fact_sales AS f
    JOIN dbo.dim_week AS k ON k.wm_yr_wk = f.wm_yr_wk
    GROUP BY f.store_id, f.dept_id, k.week_index, k.week_start, k.major_event
),
lift AS (
    SELECT a.store_id, a.dept_id, a.week_index, a.week_start, a.major_event,
           a.revenue / AVG(b.revenue) - 1 AS lift
    FROM weekly AS a
    JOIN weekly AS b
      ON b.store_id = a.store_id
     AND b.dept_id = a.dept_id
     AND ABS(b.week_index - a.week_index) IN (2, 3)
    GROUP BY a.store_id, a.dept_id, a.week_index, a.week_start, a.major_event, a.revenue
)
SELECT store_id, dept_id,
       100 * AVG(CASE WHEN major_event = 'Thanksgiving' THEN lift END) AS thanksgiving_pct,
       100 * MIN(CASE WHEN major_event = 'Thanksgiving' THEN lift END) AS min_thanksgiving_pct,
       100 * AVG(CASE WHEN major_event = 'No major event'
                       AND DAY(week_start) BETWEEN 17 AND 23 THEN lift END) AS ordinary_late_month_pct
FROM lift
GROUP BY store_id, dept_id
ORDER BY thanksgiving_pct DESC;
