CREATE MATERIALIZED VIEW IF NOT EXISTS medical.monthly_appointment_stats AS
SELECT
    DATE_TRUNC('month', a.starts_at AT TIME ZONE 'Europe/Moscow')::date AS month,
    COUNT(*) AS completed_count,
    COUNT(DISTINCT a.patient_id) AS patients_count,
    SUM(EXTRACT(EPOCH FROM (a.ends_at - a.starts_at)) / 60) AS total_minutes
FROM medical.appointments a
WHERE a.status = 'completed'
GROUP BY DATE_TRUNC('month', a.starts_at AT TIME ZONE 'Europe/Moscow')::date;

REFRESH MATERIALIZED VIEW medical.monthly_appointment_stats;

SELECT *
FROM medical.monthly_appointment_stats
ORDER BY month;
