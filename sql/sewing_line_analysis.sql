-- =====================================================
-- STEP 1: CREATE AND SELECT THE PROJECT SCHEMA
-- =====================================================

DROP SCHEMA IF EXISTS sewing_project CASCADE;

CREATE SCHEMA sewing_project;

SET search_path TO sewing_project;


-- =====================================================
-- STEP 2: CREATE THE OPERATIONS TABLE
-- =====================================================

CREATE TABLE operations (
    operation_sequence INTEGER,
    operation_id VARCHAR(10) PRIMARY KEY,
    operation_name VARCHAR(100),
    machine_type VARCHAR(50),
    smv NUMERIC(6,2),
    assigned_operators INTEGER,
    hourly_line_target INTEGER,
    theoretical_capacity NUMERIC(8,2),
    expected_role VARCHAR(50)
);


-- =====================================================
-- STEP 3: CREATE THE HOURLY DATA TABLE
-- =====================================================

CREATE TABLE hourly_data (
    record_id VARCHAR(20) PRIMARY KEY,
    production_date DATE,
    day_name VARCHAR(15),
    hour_block VARCHAR(20),
    hour_no INTEGER,
    line_id VARCHAR(20),
    style_id VARCHAR(20),
    operation_sequence INTEGER,
    operation_id VARCHAR(10),
    operation_name VARCHAR(100),
    machine_type VARCHAR(50),
    operator_id VARCHAR(20),
    smv NUMERIC(6,2),
    operators_assigned INTEGER,
    hourly_target INTEGER,
    theoretical_capacity NUMERIC(8,2),
    downtime_minutes NUMERIC(8,2),
    idle_minutes NUMERIC(8,2),
    input_received INTEGER,
    opening_wip INTEGER,
    actual_output INTEGER,
    closing_wip INTEGER,
    wip_change INTEGER,
    defect_qty INTEGER,
    achievement_pct NUMERIC(8,4),
    utilisation_pct NUMERIC(8,4),
    defect_rate NUMERIC(8,4),
    bottleneck_status VARCHAR(30),

    FOREIGN KEY (operation_id)
        REFERENCES operations(operation_id)
);


SELECT * FROM sewing_project.operations;

SELECT * FROM sewing_project.hourly_data
LIMIT 20;




-- =====================================================
-- STEP 4: IMPORT THE TWO CSV FILES
-- Change the paths before running
-- =====================================================

COPY operations
FROM 'C:/Sewing_Project/Operations.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    DELIMITER ','
);

COPY hourly_data
FROM 'C:/Sewing_Project/Hourly_Data.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    DELIMITER ','
);


-- =====================================================
-- STEP 5: CREATE THE FINAL BOTTLENECK ANALYSIS
-- =====================================================

CREATE VIEW operation_bottleneck_summary AS
SELECT
    h.operation_id,
    MAX(h.operation_name) AS operation_name,
    MAX(h.machine_type) AS machine_type,
    MAX(h.smv) AS smv,
    ROUND(AVG(h.actual_output), 2) AS average_output,
    ROUND(AVG(h.achievement_pct) * 100, 2) AS achievement_percentage,
    ROUND(AVG(h.closing_wip), 2) AS average_closing_wip,
    SUM(h.wip_change) AS total_wip_change,
    SUM(h.downtime_minutes) AS total_downtime_minutes,
    ROUND(AVG(h.utilisation_pct) * 100, 2) AS utilisation_percentage,
    SUM(h.defect_qty) AS total_defects,
    ROUND(
        SUM(h.defect_qty)::NUMERIC /
        NULLIF(SUM(h.actual_output), 0) * 100,
        2
    ) AS defect_percentage,
    COUNT(*) FILTER (
        WHERE h.bottleneck_status = 'Bottleneck'
    ) AS bottleneck_count
FROM hourly_data h
GROUP BY h.operation_id;


-- Final bottleneck ranking
SELECT
    *,
    CASE
        WHEN bottleneck_count >= 3
            THEN 'Main Bottleneck'
        WHEN total_wip_change > 20
            THEN 'Potential Bottleneck'
        WHEN utilisation_percentage < 70
            THEN 'Waiting / Starved'
        ELSE 'Balanced'
    END AS final_status
FROM operation_bottleneck_summary
ORDER BY bottleneck_count DESC,
         average_closing_wip DESC;



	

SELECT COUNT(*) FROM sewing_project.operations;
SELECT COUNT(*) FROM sewing_project.hourly_data;	




SELECT *
FROM sewing_project.operation_bottleneck_summary
ORDER BY bottleneck_count DESC,
         average_closing_wip DESC;	




SELECT *
FROM sewing_project.hourly_data
LIMIT 20;