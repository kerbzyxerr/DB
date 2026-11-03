BEGIN;

CREATE TABLE medical.appointment_doctors (
    appointment_id BIGINT NOT NULL
        REFERENCES medical.appointments(appointment_id)
        ON DELETE CASCADE,
    doctor_id BIGINT NOT NULL
        REFERENCES medical.doctors(doctor_id)
        ON DELETE RESTRICT,
    PRIMARY KEY (appointment_id, doctor_id)
);

-- Preserve each existing appointment-to-doctor assignment before
-- replacing the one-to-many column with the junction table.
INSERT INTO medical.appointment_doctors (appointment_id, doctor_id)
SELECT appointment_id, doctor_id
FROM medical.appointments;

ALTER TABLE medical.appointments
    ADD COLUMN prescription TEXT,
    DROP COLUMN doctor_id;

INSERT INTO medical.appointment_doctors (appointment_id, doctor_id)
VALUES (1, 3);

UPDATE medical.appointments
SET prescription = 'Общий анализ крови, консультация невролога'
WHERE appointment_id = 1;

COMMIT;
