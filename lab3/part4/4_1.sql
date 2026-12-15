BEGIN;

SELECT * FROM medical.monthly_appointment_stats WHERE month = DATE '2026-01-01';

UPDATE medical.appointments
SET ends_at = ends_at + INTERVAL '10 minutes'
WHERE appointment_id = 77;

SELECT * FROM medical.monthly_appointment_stats WHERE month = DATE '2026-01-01';

SELECT SUM(EXTRACT(EPOCH FROM (ends_at - starts_at)) / 60) AS actual_minutes
FROM medical.appointments
WHERE status = 'completed'
    AND DATE_TRUNC('month', starts_at)::date = '2026-01-01';

REFRESH MATERIALIZED VIEW medical.monthly_appointment_stats;

SELECT * FROM medical.monthly_appointment_stats WHERE month = DATE '2026-01-01';

ROLLBACK;

SELECT * FROM medical.monthly_appointment_stats WHERE month = DATE '2026-01-01';
