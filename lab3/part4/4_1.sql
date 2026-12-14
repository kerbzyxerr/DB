BEGIN;

SELECT * FROM medical.monthly_appointment_stats WHERE month = DATE '2026-01-01';

UPDATE medical.appointments
SET ends_at = ends_at + INTERVAL '10 minutes'
WHERE patient_id = (
    SELECT patient_id FROM medical.patients WHERE medical_record_no = 'P-930001'
)
AND starts_at = TIMESTAMPTZ '2026-01-10 10:00+03';

SELECT * FROM medical.monthly_appointment_stats WHERE month = DATE '2026-01-01';

SELECT SUM(EXTRACT(EPOCH FROM (ends_at - starts_at)) / 60) AS actual_minutes
FROM medical.appointments
WHERE status = 'completed'
  AND starts_at >= TIMESTAMPTZ '2026-01-01 00:00+03'
  AND starts_at < TIMESTAMPTZ '2026-02-01 00:00+03';

REFRESH MATERIALIZED VIEW medical.monthly_appointment_stats;

SELECT * FROM medical.monthly_appointment_stats WHERE month = DATE '2026-01-01';

ROLLBACK;

SELECT * FROM medical.monthly_appointment_stats WHERE month = DATE '2026-01-01';
