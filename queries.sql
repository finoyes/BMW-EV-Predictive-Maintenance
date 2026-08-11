-- Query 1: Month-over-Month Average Battery Degradation per Vehicle Model
-- Utilizes CTEs and Window Functions to calculate the change in State of Health (SOH) over time.
WITH MonthlySOH AS (
    SELECT 
        v.model_name,
        DATE_TRUNC('month', t.timestamp) AS log_month,
        AVG(t.battery_health_soh_percent) AS avg_soh
    FROM Telematics_Logs t
    JOIN Vehicles v ON t.vehicle_id = v.vehicle_id
    GROUP BY v.model_name, DATE_TRUNC('month', t.timestamp)
),
MoMDegradation AS (
    SELECT 
        model_name,
        log_month,
        avg_soh,
        LAG(avg_soh) OVER(PARTITION BY model_name ORDER BY log_month) AS prev_month_soh
    FROM MonthlySOH
)
SELECT 
    model_name,
    log_month,
    avg_soh,
    prev_month_soh,
    (prev_month_soh - avg_soh) AS degradation_percent
FROM MoMDegradation
WHERE prev_month_soh IS NOT NULL
ORDER BY model_name, log_month;


-- Query 2: Flag Vehicles Requiring Immediate Maintenance Based on Temperature Anomalies
-- Uses window functions to find consecutive high-temperature events during DC Fast Charging.
WITH TempAnomalies AS (
    SELECT 
        vehicle_id,
        timestamp,
        battery_temperature_c,
        charging_status,
        -- Check if temperature exceeded 45C
        CASE WHEN battery_temperature_c > 45.0 THEN 1 ELSE 0 END AS is_critical_temp
    FROM Telematics_Logs
    WHERE charging_status = 'DC Fast Charging'
),
ConsecutiveAlerts AS (
    SELECT 
        vehicle_id,
        timestamp,
        battery_temperature_c,
        -- Sum critical temps over a rolling window of the last 3 DC charging logs
        SUM(is_critical_temp) OVER (
            PARTITION BY vehicle_id 
            ORDER BY timestamp 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS rolling_critical_count
    FROM TempAnomalies
)
SELECT DISTINCT 
    v.vin,
    v.model_name,
    c.vehicle_id
FROM ConsecutiveAlerts c
JOIN Vehicles v ON c.vehicle_id = v.vehicle_id
WHERE c.rolling_critical_count >= 3;


-- Query 3: Analyze the Correlation Between DC Fast Charging Frequency and SOH Degradation
-- Aggregates DC fast charging counts and correlates them with the overall drop in battery health.
WITH ChargingStats AS (
    SELECT 
        vehicle_id,
        COUNT(CASE WHEN charging_status = 'DC Fast Charging' THEN 1 END) AS dc_charge_count,
        COUNT(*) AS total_logs
    FROM Telematics_Logs
    GROUP BY vehicle_id
),
SOHDrop AS (
    SELECT 
        vehicle_id,
        MAX(battery_health_soh_percent) AS initial_soh,
        MIN(battery_health_soh_percent) AS current_soh
    FROM Telematics_Logs
    GROUP BY vehicle_id
)
SELECT 
    v.vin,
    v.model_name,
    c.dc_charge_count,
    CAST(c.dc_charge_count AS FLOAT) / c.total_logs * 100 AS dc_charging_percentage,
    s.initial_soh,
    s.current_soh,
    (s.initial_soh - s.current_soh) AS total_soh_degradation
FROM ChargingStats c
JOIN SOHDrop s ON c.vehicle_id = s.vehicle_id
JOIN Vehicles v ON c.vehicle_id = v.vehicle_id
ORDER BY total_soh_degradation DESC;