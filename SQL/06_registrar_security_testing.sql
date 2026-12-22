-- =====================================================================
-- 06_registrar_security_testing.sql
-- Connect as: registrar1 (registry staff, role registry_staff)
-- Prerequisite: 01_create_database.sql and 03_security.sql were run.
-- Run each statement separately and compare with the expected result.
-- =====================================================================
USE course_registration_db;

-- R1  Expected: allowed (adds one enrollment for S2025030)
CALL register_student('S2025030', 'SE210', 1, '2026-2027 Autumn');

-- R2  Cleanup of R1: expected allowed (registry staff hold DELETE)
DELETE FROM enrollments
WHERE student_id = (SELECT student_id FROM students WHERE student_number = 'S2025030');

-- R3  Expected: Error 1142, DROP command denied (the table is not dropped)
DROP TABLE students;
