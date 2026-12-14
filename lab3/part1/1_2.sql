WITH visits AS (
    SELECT
        a.appointment_id,
        a.patient_id,
        p.full_name AS patient,
        a.starts_at,
        LAG(a.starts_at) OVER (
            PARTITION BY a.patient_id
            ORDER BY a.starts_at, a.appointment_id
        ) AS previous_starts_at
    FROM medical.appointments a
    JOIN medical.patients p
        ON p.patient_id = a.patient_id
    WHERE a.status = 'completed'
)
SELECT
    appointment_id,
    patient_id,
    patient,
    starts_at,
    previous_starts_at,
    starts_at - previous_starts_at AS time_since_previous
FROM visits
ORDER BY patient_id, starts_at, appointment_id;
