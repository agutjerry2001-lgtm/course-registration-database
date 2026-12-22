-- =====================================================================
-- 05_lecturer_security_testing.sql
-- Connect as: lecturer_liwei (lecturer, role lecturer_role)
-- Prerequisite: 01_create_database.sql and 03_security.sql were run.
-- Run each statement separately and compare with the expected result.
-- =====================================================================
USE course_registration_db;

-- L1  Expected: allowed (a no-op update of a permitted column, so the
--     stored scores are not changed by the test)
UPDATE enrollments SET exam_score = exam_score WHERE enrollment_id = 1;

-- L2  Expected: Error 1143, UPDATE command denied for column 'status'
UPDATE enrollments SET status = 'Dropped' WHERE enrollment_id = 1;

-- L3  Expected: Error 1142, SELECT command denied
SELECT * FROM students;

-- L4  Expected: allowed
SELECT * FROM v_section_summary;
