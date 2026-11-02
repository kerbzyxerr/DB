WITH visits AS (
    SELECT
        d.doctor_id,
        s.name AS specialty,
        a.appointment_id,
        a.status
    FROM medical.doctors d
    JOIN medical.specialties s
        ON s.specialty_id = d.specialty_id
    LEFT JOIN medical.appointment_doctors ad
        ON ad.doctor_id = d.doctor_id
    LEFT JOIN medical.appointments a
        ON a.appointment_id = ad.appointment_id
),
doctor_totals AS (
    SELECT
        doctor_id,
        specialty,
        COUNT(appointment_id) AS total_visits
    FROM visits
    GROUP BY doctor_id, specialty
),
doctor_completed AS (
    SELECT
        doctor_id,
        COUNT(appointment_id) AS completed_visits
    FROM visits
    WHERE status = 'completed'
    GROUP BY doctor_id
),
specialty_summary AS (
    SELECT
        dt.specialty,
        COUNT(*) AS doctors_count,
        SUM(dt.total_visits) AS total_visits,
        SUM(COALESCE(dc.completed_visits, 0)) AS completed_visits,
        ROUND(AVG(dt.total_visits), 2) AS avg_visits_per_doctor,
        MAX(dt.total_visits) AS max_visits_per_doctor
    FROM doctor_totals dt
    LEFT JOIN doctor_completed dc
        ON dc.doctor_id = dt.doctor_id
    GROUP BY dt.specialty
)
SELECT
    specialty,
    doctors_count,
    total_visits,
    completed_visits,
    avg_visits_per_doctor,
    max_visits_per_doctor
FROM specialty_summary
ORDER BY total_visits DESC, specialty;
