SELECT
    a.status,
    COUNT(*) AS appointments_count,
    COUNT(DISTINCT a.patient_id) AS patients_count
FROM medical.appointments a
GROUP BY a.status
ORDER BY a.status;


SELECT
    d.full_name AS doctor,
    COUNT(*) AS patients_count,
    ROUND(AVG(x.visits_count), 2) AS avg_visits_per_patient,
    MAX(x.visits_count) AS max_visits_per_patient
FROM medical.doctors d
JOIN (
    SELECT
        ad.doctor_id,
        a.patient_id,
        COUNT(*) AS visits_count
    FROM medical.appointment_doctors ad
    JOIN medical.appointments a
        ON a.appointment_id = ad.appointment_id
    GROUP BY ad.doctor_id, a.patient_id
) AS x
    ON x.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.full_name
HAVING AVG(x.visits_count) > 1
ORDER BY avg_visits_per_patient DESC, doctor;


SELECT
    s.name AS specialty,
    COUNT(DISTINCT a.appointment_id) AS appointments_count,
    COUNT(DISTINCT a.patient_id) AS patients_count,
    MIN(a.starts_at) AS first_appointment,
    MAX(a.starts_at) AS last_appointment
FROM medical.specialties s
JOIN medical.doctors d
    ON d.specialty_id = s.specialty_id
LEFT JOIN medical.appointment_doctors ad
    ON ad.doctor_id = d.doctor_id
LEFT JOIN medical.appointments a
    ON a.appointment_id = ad.appointment_id
GROUP BY s.specialty_id, s.name
ORDER BY appointments_count DESC, specialty;
