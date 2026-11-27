-- Advanced SQL analysis for Meesho Sales Analytics (SQLite)

-- 1. Month-over-month revenue change (CTE + LAG window function)
WITH monthly AS (
    SELECT
        month,
        ROUND(SUM(quantity * unit_price), 2) AS revenue,
        CASE month
            WHEN 'April' THEN 1
            WHEN 'May' THEN 2
            WHEN 'June' THEN 3
        END AS month_no
    FROM orders
    GROUP BY month
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month_no) AS prev_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY month_no))
        / LAG(revenue) OVER (ORDER BY month_no),
        1
    ) AS pct_change
FROM monthly
ORDER BY month_no;

-- 2. Category revenue rank within each month (CTE + RANK, PARTITION BY)
WITH cat_rev AS (
    SELECT
        month,
        category,
        ROUND(SUM(quantity * unit_price), 2) AS revenue,
        CASE month
            WHEN 'April' THEN 1
            WHEN 'May' THEN 2
            WHEN 'June' THEN 3
        END AS month_no
    FROM orders
    GROUP BY month, category
)
SELECT
    month,
    category,
    revenue,
    RANK() OVER (PARTITION BY month ORDER BY revenue DESC) AS rank_in_month
FROM cat_rev
ORDER BY month_no, rank_in_month;

-- 3. Category share of total revenue (CTE + SUM OVER)
WITH cat AS (
    SELECT
        category,
        ROUND(SUM(quantity * unit_price), 2) AS revenue
    FROM orders
    GROUP BY category
)
SELECT
    category,
    revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (), 1) AS pct_share,
    RANK() OVER (ORDER BY revenue DESC) AS rnk
FROM cat
ORDER BY rnk;
