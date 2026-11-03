SELECT
    p.patient_id,
    p.full_name AS patient
FROM medical.patients p
WHERE NOT EXISTS (
    SELECT 1
    FROM medical.specialties s
    WHERE NOT EXISTS (
        SELECT 1
        FROM medical.appointments a
        JOIN medical.appointment_doctors ad
            ON ad.appointment_id = a.appointment_id
        JOIN medical.doctors d
            ON d.doctor_id = ad.doctor_id
        WHERE a.patient_id = p.patient_id
          AND d.specialty_id = s.specialty_id
          AND a.status = 'completed'
    )
)
ORDER BY p.full_name;
