WITH durations AS (
    SELECT
        a.appointment_id,
        a.patient_id,
        p.full_name AS patient,
        a.starts_at,
        EXTRACT(EPOCH FROM (a.ends_at - a.starts_at)) / 60 AS minutes
    FROM medical.appointments a
    JOIN medical.patients p
        ON p.patient_id = a.patient_id
    WHERE a.status = 'completed'
),
patient_totals AS (
    SELECT
        *,
        SUM(minutes) OVER (PARTITION BY patient_id) AS total_minutes
    FROM durations
)
SELECT
    appointment_id,
    patient_id,
    patient,
    starts_at,
    ROUND(minutes, 2) AS minutes,
    ROUND(total_minutes, 2) AS total_minutes,
    ROUND(100 * minutes / NULLIF(total_minutes, 0), 2) AS share_percent
FROM patient_totals
ORDER BY patient_id, starts_at, appointment_id;
