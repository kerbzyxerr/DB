CREATE OR REPLACE VIEW medical.doctor_duration_rating AS
WITH doctor_stats AS (
    SELECT
        d.doctor_id,
        d.full_name AS doctor,
        s.specialty_id,
        s.name AS specialty,
        COUNT(a.appointment_id) AS completed_count,
        AVG(EXTRACT(EPOCH FROM (a.ends_at - a.starts_at)) / 60) AS avg_minutes
    FROM medical.doctors d
    JOIN medical.specialties s
        ON s.specialty_id = d.specialty_id
    LEFT JOIN medical.appointment_doctors ad
        ON ad.doctor_id = d.doctor_id
    LEFT JOIN medical.appointments a
        ON a.appointment_id = ad.appointment_id
       AND a.status = 'completed'
    GROUP BY d.doctor_id, d.full_name, s.specialty_id, s.name
)
SELECT
    doctor_id,
    doctor,
    specialty_id,
    specialty,
    completed_count,
    ROUND(avg_minutes, 2) AS avg_minutes,
    DENSE_RANK() OVER (
        PARTITION BY specialty_id
        ORDER BY avg_minutes DESC NULLS LAST
    ) AS place
FROM doctor_stats;

SELECT
    doctor,
    specialty,
    completed_count,
    avg_minutes,
    place
FROM medical.doctor_duration_rating
WHERE place = 1
  AND completed_count > 0
ORDER BY specialty, doctor_id;
