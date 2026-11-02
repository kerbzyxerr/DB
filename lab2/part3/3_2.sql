SELECT
    p.patient_id,
    p.full_name AS patient
FROM medical.patients p
WHERE EXISTS (
    SELECT 1
    FROM medical.appointments a
    JOIN medical.appointment_diagnoses ad
        ON ad.appointment_id = a.appointment_id
    JOIN medical.diagnoses di
        ON di.diagnosis_id = ad.diagnosis_id
    WHERE a.patient_id = p.patient_id
      AND a.status = 'completed'
      AND di.code = 'I10'
)
ORDER BY p.full_name;