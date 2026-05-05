-- 1.Create table
CREATE OR REPLACE TABLE employees (employee_id INT AUTOINCREMENT,level VARCHAR(2) DEFAULT 'L1',manager_id INT,base_salary INT,time_with_company INT,measurement_date DATE);

-- 2. Insert data
-- This is control data
INSERT INTO employees (manager_id, base_salary,time_with_company, measurement_date)
WITH emp_data_control AS (
  SELECT
    UNIFORM(1, 20, RANDOM()) AS manager_id,
    CASE WHEN RANDOM() < 0.3 THEN UNIFORM(3500, 4499, RANDOM()) ELSE UNIFORM(4500, 5500, RANDOM()) END AS base_salary,
    UNIFORM(6, 20, RANDOM()) AS time_with_company,
    DATE_FROM_PARTS(2024, 1, 1) AS measurement_date
  FROM TABLE(GENERATOR(ROWCOUNT => 1000))
)
SELECT * FROM emp_data_control;

-- And, this is test data
INSERT INTO employees (manager_id, base_salary,time_with_company, measurement_date)
WITH managers AS (
  SELECT
    SEQ4() AS manager_id,
    CASE WHEN SEQ4() IN (10) THEN 'high_negative' ELSE 'high_positive' END AS impact
  FROM TABLE(GENERATOR(ROWCOUNT => 20))
),
emp_data AS (
  SELECT
    m.manager_id AS manager_id,
    CASE WHEN RANDOM() < 0.3 THEN UNIFORM(4000, 4999, RANDOM()) ELSE UNIFORM(5000, 6000, RANDOM()) END AS base_salary,
    CASE WHEN m.impact = 'high_negative' THEN UNIFORM(1, 5, RANDOM()) ELSE UNIFORM(6, 20, RANDOM()) END AS time_with_company,
    DATE_FROM_PARTS(2024, 10, 10) AS measurement_date
  FROM TABLE(GENERATOR(ROWCOUNT => 1000))
  JOIN managers AS m ON true
  ORDER BY RANDOM()
)
SELECT * FROM emp_data;


-- 3. Create view for data cleansing
-- use time_with_company as a metric
-- cast manager_id as charset because top_insight auto-recognize data type from data 
CREATE OR REPLACE VIEW FROSTYFRIDAY.WEEK97.employees_labeled AS (
    SELECT
        time_with_company,
        -- base_salary,
        'MGR_' || CAST(manager_id AS VARCHAR) AS manager_id,
        measurement_date = '2024-10-10' AS label
    FROM FROSTYFRIDAY.WEEK97.EMPLOYEES
);
select * from employees_labeled;

-- 4. Create top_insight instance
CREATE OR REPLACE SNOWFLAKE.ML.TOP_INSIGHTS FROSTYFRIDAY.WEEK97.my_top_insights();

-- 5. Which manager is terrible?
CALL FROSTYFRIDAY.WEEK97.my_top_insights!GET_DRIVERS(
    INPUT_DATA => TABLE(FROSTYFRIDAY.WEEK97.employees_labeled),
    LABEL_COLNAME => 'LABEL',
    METRIC_COLNAME => 'TIME_WITH_COMPANY'
);

-- ADDITIONAL: explain top_insight in japanese by AI_COMPELTE
WITH insight_results AS (
    SELECT *
    FROM TABLE(
        FROSTYFRIDAY.WEEK97.my_top_insights!GET_DRIVERS(
            INPUT_DATA => TABLE(FROSTYFRIDAY.WEEK97.employees_labeled),
            LABEL_COLNAME => 'LABEL',
            METRIC_COLNAME => 'TIME_WITH_COMPANY'
        )
    )
),
insight_json AS (
    SELECT ARRAY_AGG(OBJECT_CONSTRUCT(*)) AS data
    FROM insight_results
)
SELECT AI_COMPLETE(
    'claude-4-sonnet',
    'あなたはデータアナリストです。以下はTOP_INSIGHTSのGET_DRIVERSの分析結果です。'
    || 'この結果を日本語でわかりやすく要約してください。'
    || 'どの要因がラベル（2024-10-10に在籍）と在籍期間に最も影響を与えているか説明してください。\n\n'
    || '分析結果:\n' || data::VARCHAR
) AS summary
FROM insight_json;
