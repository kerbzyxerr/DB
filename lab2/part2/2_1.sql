SELECT
    a.appointment_id,
    p.full_name AS patient,
    d.full_name AS doctor,
    a.starts_at,
    a.status,
    a.prescription
FROM medical.appointments a
JOIN medical.patients p
    ON a.patient_id = p.patient_id
JOIN medical.appointment_doctors ad
    ON a.appointment_id = ad.appointment_id
JOIN medical.doctors d
    ON ad.doctor_id = d.doctor_id
ORDER BY a.starts_at;


SELECT
    d.full_name AS doctor,
    s.name AS specialty
FROM medical.doctors d
JOIN medical.specialties s
    ON d.specialty_id = s.specialty_id
LEFT JOIN medical.appointment_doctors ad
    ON d.doctor_id = ad.doctor_id
WHERE ad.appointment_id IS NULL;


SELECT
    p.full_name AS patient,
    d.full_name AS doctor,
    s.name AS specialty,
    a.starts_at,
    a.prescription
FROM medical.appointments a
JOIN medical.patients p
    ON a.patient_id = p.patient_id
JOIN medical.appointment_doctors ad
    ON a.appointment_id = ad.appointment_id
JOIN medical.doctors d
    ON ad.doctor_id = d.doctor_id
JOIN medical.specialties s
    ON d.specialty_id = s.specialty_id
WHERE a.status = 'completed'
  AND a.prescription IS NOT NULL
  AND p.birth_date <= DATE '2008-11-02'
ORDER BY a.starts_at;