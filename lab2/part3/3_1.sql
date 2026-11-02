WITH doctor_counts AS (
    SELECT
        d.doctor_id,
        d.full_name,
        d.specialty_id,
        COUNT(a.appointment_id) AS completed_count
    FROM medical.doctors d
    LEFT JOIN medical.appointment_doctors ad
        ON ad.doctor_id = d.doctor_id
    LEFT JOIN medical.appointments a
        ON a.appointment_id = ad.appointment_id
       AND a.status = 'completed'
    GROUP BY d.doctor_id, d.full_name, d.specialty_id
)
SELECT
    dc.full_name AS doctor,
    s.name AS specialty,
    dc.completed_count
FROM doctor_counts dc
JOIN medical.specialties s
    ON s.specialty_id = dc.specialty_id
WHERE dc.completed_count > (
    SELECT AVG(other_dc.completed_count)
    FROM doctor_counts other_dc
    WHERE other_dc.specialty_id = dc.specialty_id
)
ORDER BY specialty, completed_count DESC, doctor;
