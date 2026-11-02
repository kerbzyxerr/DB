SELECT
    p.patient_id,
    p.full_name AS patient
FROM medical.patients p
WHERE NOT EXISTS (
    SELECT 1
    FROM medical.appointments a
    WHERE a.patient_id = p.patient_id
      AND a.status = 'completed'
)
ORDER BY p.full_name;
