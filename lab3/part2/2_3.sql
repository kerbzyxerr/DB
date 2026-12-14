CREATE OR REPLACE VIEW medical.scheduled_appointments AS
SELECT appointment_id, patient_id, starts_at, ends_at, status, complaint, prescription
FROM medical.appointments
WHERE status = 'scheduled'
WITH CASCADED CHECK OPTION;

BEGIN;

UPDATE medical.scheduled_appointments
SET prescription = 'Принести результаты анализов'
WHERE patient_id = (
    SELECT patient_id FROM medical.patients WHERE medical_record_no = 'P-930001'
)
AND starts_at = TIMESTAMPTZ '2026-01-15 10:00+03'
RETURNING appointment_id, status, prescription;

DO $$
BEGIN
    BEGIN
        UPDATE medical.scheduled_appointments
        SET status = 'cancelled'
        WHERE patient_id = (
            SELECT patient_id FROM medical.patients WHERE medical_record_no = 'P-930001'
        )
        AND starts_at = TIMESTAMPTZ '2026-01-15 10:00+03';

        RAISE EXCEPTION 'Ошибка проверки: изменение статуса не было отклонено';
    EXCEPTION WHEN with_check_option_violation THEN
        RAISE NOTICE 'Ожидаемый отказ WITH CHECK OPTION: %', SQLERRM;
    END;
END;
$$;

SELECT appointment_id, status, prescription
FROM medical.scheduled_appointments
WHERE patient_id = (
    SELECT patient_id FROM medical.patients WHERE medical_record_no = 'P-930001'
)
AND starts_at = TIMESTAMPTZ '2026-01-15 10:00+03';

ROLLBACK;
