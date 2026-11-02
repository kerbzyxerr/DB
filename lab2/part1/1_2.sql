BEGIN;

INSERT INTO medical.patients (
    medical_record_no,
    full_name,
    birth_date,
    sex,
    phone
)
VALUES (
    'P-910001',
    'Андрей Кузнецов',
    '1998-04-15',
    'M',
    '+79991234567'
);

INSERT INTO medical.appointments (
    patient_id,
    starts_at,
    ends_at,
    status,
    complaint
)
VALUES
    (
        (SELECT patient_id
         FROM medical.patients
         WHERE medical_record_no = 'P-910001'),
        '2026-10-30 13:00+03',
        '2026-10-30 13:30+03',
        'scheduled',
        'Повышенное артериальное давление'
    ),
    (
        (SELECT patient_id
         FROM medical.patients
         WHERE medical_record_no = 'P-910001'),
        '2026-10-31 13:00+03',
        '2026-10-31 13:30+03',
        'cancelled',
        'Повторная консультация'
    );

INSERT INTO medical.appointment_doctors (
    appointment_id,
    doctor_id
)
SELECT a.appointment_id, d.doctor_id
FROM medical.appointments a
JOIN medical.patients p
    ON a.patient_id = p.patient_id
JOIN medical.doctors d
    ON d.doctor_id IN (1, 2)
WHERE p.medical_record_no = 'P-910001'
  AND a.starts_at = '2026-10-30 13:00+03';

INSERT INTO medical.appointment_doctors (
    appointment_id,
    doctor_id
)
SELECT a.appointment_id, 1
FROM medical.appointments a
JOIN medical.patients p
    ON a.patient_id = p.patient_id
WHERE p.medical_record_no = 'P-910001'
  AND a.starts_at = '2026-10-31 13:00+03';


UPDATE medical.appointments
SET
    status = 'completed',
    prescription = 'Контроль давления, ЭКГ, общий анализ крови'
WHERE patient_id = (
    SELECT patient_id
    FROM medical.patients
    WHERE medical_record_no = 'P-910001'
)
AND starts_at = '2026-10-30 13:00+03'
RETURNING appointment_id, status, prescription;


UPDATE medical.appointments
SET status = 'cancelled'
WHERE status = 'scheduled'
  AND starts_at >= '2026-11-03 00:00+03'
  AND starts_at < '2026-11-11 00:00+03'
RETURNING appointment_id, starts_at, status;


DELETE FROM medical.appointments
WHERE patient_id = (
    SELECT patient_id
    FROM medical.patients
    WHERE medical_record_no = 'P-910001'
)
AND starts_at = '2026-10-31 13:00+03'
RETURNING appointment_id, status;

COMMIT;

BEGIN;

UPDATE medical.appointments
SET status = 'cancelled'
WHERE patient_id = (
    SELECT patient_id
    FROM medical.patients
    WHERE medical_record_no = 'P-910001'
)
AND starts_at = '2026-10-30 13:00+03';

SELECT appointment_id, status
FROM medical.appointments
WHERE patient_id = (
    SELECT patient_id
    FROM medical.patients
    WHERE medical_record_no = 'P-910001'
);

ROLLBACK;

SELECT appointment_id, status
FROM medical.appointments
WHERE patient_id = (
    SELECT patient_id
    FROM medical.patients
    WHERE medical_record_no = 'P-910001'
);