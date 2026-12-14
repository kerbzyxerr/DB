BEGIN;

INSERT INTO medical.specialties (name)
VALUES ('Контрольная специальность ЛР3')
ON CONFLICT (name) DO NOTHING;

INSERT INTO medical.doctors (personnel_no, full_name, specialty_id)
SELECT x.personnel_no, x.full_name, s.specialty_id
FROM (VALUES
    ('D-LR3-01', 'Контрольный врач А'),
    ('D-LR3-02', 'Контрольный врач Б'),
    ('D-LR3-03', 'Контрольный врач В'),
    ('D-LR3-04', 'Контрольный врач без приёмов')
) AS x(personnel_no, full_name)
CROSS JOIN medical.specialties s
WHERE s.name = 'Контрольная специальность ЛР3'
ON CONFLICT (personnel_no) DO NOTHING;

INSERT INTO medical.patients (medical_record_no, full_name, birth_date, sex)
VALUES
    ('P-930001', 'Контрольный пациент А', '2000-01-01', 'M'),
    ('P-930002', 'Контрольный пациент Б', '2001-01-01', 'F')
ON CONFLICT (medical_record_no) DO NOTHING;

INSERT INTO medical.appointments (
    patient_id, starts_at, ends_at, status, complaint
)
SELECT p.patient_id, x.starts_at, x.ends_at, x.status, 'Контрольные данные ЛР3'
FROM (VALUES
    ('P-930001', TIMESTAMPTZ '2026-01-10 10:00+03', TIMESTAMPTZ '2026-01-10 10:20+03', 'completed'),
    ('P-930001', TIMESTAMPTZ '2026-01-12 10:00+03', TIMESTAMPTZ '2026-01-12 10:40+03', 'completed'),
    ('P-930002', TIMESTAMPTZ '2026-01-10 12:00+03', TIMESTAMPTZ '2026-01-10 13:00+03', 'completed'),
    ('P-930002', TIMESTAMPTZ '2026-01-13 12:00+03', TIMESTAMPTZ '2026-01-13 12:30+03', 'completed'),
    ('P-930001', TIMESTAMPTZ '2026-01-14 10:00+03', TIMESTAMPTZ '2026-01-14 10:30+03', 'cancelled'),
    ('P-930001', TIMESTAMPTZ '2026-01-15 10:00+03', TIMESTAMPTZ '2026-01-15 10:30+03', 'scheduled')
) AS x(medical_record_no, starts_at, ends_at, status)
JOIN medical.patients p
    ON p.medical_record_no = x.medical_record_no
ON CONFLICT (patient_id, starts_at) DO NOTHING;

INSERT INTO medical.appointment_doctors (appointment_id, doctor_id)
SELECT a.appointment_id, d.doctor_id
FROM (VALUES
    ('P-930001', TIMESTAMPTZ '2026-01-10 10:00+03', 'D-LR3-01'),
    ('P-930001', TIMESTAMPTZ '2026-01-12 10:00+03', 'D-LR3-01'),
    ('P-930001', TIMESTAMPTZ '2026-01-10 10:00+03', 'D-LR3-02'),
    ('P-930001', TIMESTAMPTZ '2026-01-12 10:00+03', 'D-LR3-02'),
    ('P-930002', TIMESTAMPTZ '2026-01-10 12:00+03', 'D-LR3-03'),
    ('P-930002', TIMESTAMPTZ '2026-01-13 12:00+03', 'D-LR3-02'),
    ('P-930001', TIMESTAMPTZ '2026-01-14 10:00+03', 'D-LR3-01'),
    ('P-930001', TIMESTAMPTZ '2026-01-15 10:00+03', 'D-LR3-01')
) AS x(medical_record_no, starts_at, personnel_no)
JOIN medical.patients p
    ON p.medical_record_no = x.medical_record_no
JOIN medical.appointments a
    ON a.patient_id = p.patient_id AND a.starts_at = x.starts_at
JOIN medical.doctors d
    ON d.personnel_no = x.personnel_no
ON CONFLICT DO NOTHING;

COMMIT;
