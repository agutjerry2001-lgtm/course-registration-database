-- =====================================================================
-- 04_student_security_testing.sql
-- Connect as: S2025021 (student, role student_role)
-- Prerequisite: 01_create_database.sql and 03_security.sql were run.
-- Run each statement separately and compare with the expected result.
-- =====================================================================
USE course_registration_db;

-- S1  Expected: allowed; only the rows of student S2025021
SELECT * FROM v_my_transcript;

-- S2  Expected: Error 1142, SELECT command denied
SELECT * FROM students;

-- S3  Expected: Error 1142, UPDATE command denied (nothing is changed)
UPDATE enrollments SET exam_score = 60;

-- S4  Expected: Error 1370, EXECUTE command denied
CALL register_student('S2025021', 'CS301', 1, '2026-2027 Autumn');

-- S5  Expected: Error 1644, Section not found (raised by the procedure)
CALL register_me('XX999', 1, '2026-2027 Autumn');
