SELECT
    p.patient_id,
    p.full_name AS patient,
    (
        SELECT COUNT(*)
        FROM medical.appointments a
        WHERE a.patient_id = p.patient_id
          AND a.status = 'cancelled'
    ) AS cancelled_appointments
FROM medical.patients p
ORDER BY cancelled_appointments DESC, p.full_name;