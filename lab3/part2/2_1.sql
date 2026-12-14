CREATE OR REPLACE VIEW medical.appointment_details AS
SELECT
    a.appointment_id,
    a.patient_id,
    p.full_name AS patient,
    a.starts_at,
    a.ends_at,
    a.status,
    a.complaint,
    a.prescription,
    x.doctors
FROM medical.appointments a
JOIN medical.patients p
    ON p.patient_id = a.patient_id
LEFT JOIN LATERAL (
    SELECT STRING_AGG(
        d.full_name || ' (' || s.name || ')', ', ' ORDER BY d.doctor_id
    ) AS doctors
    FROM medical.appointment_doctors ad
    JOIN medical.doctors d
        ON d.doctor_id = ad.doctor_id
    JOIN medical.specialties s
        ON s.specialty_id = d.specialty_id
    WHERE ad.appointment_id = a.appointment_id
) AS x ON TRUE;

BEGIN;

SELECT appointment_id, patient, status, complaint, doctors
FROM medical.appointment_details
WHERE patient_id = (
    SELECT patient_id FROM medical.patients WHERE medical_record_no = 'P-930001'
)
ORDER BY starts_at;

UPDATE medical.appointments
SET complaint = 'Обновлённая жалоба: проверка VIEW'
WHERE patient_id = (
    SELECT patient_id FROM medical.patients WHERE medical_record_no = 'P-930001'
)
AND starts_at = TIMESTAMPTZ '2026-01-15 10:00+03';

SELECT appointment_id, complaint
FROM medical.appointment_details
WHERE patient_id = (
    SELECT patient_id FROM medical.patients WHERE medical_record_no = 'P-930001'
)
AND starts_at = TIMESTAMPTZ '2026-01-15 10:00+03';

ROLLBACK;
