-- =====================================================================
-- 03_security.sql
-- Course Registration and Academic Records Database (MySQL 8.0)
-- Database Fundamentals & Systems, Nanjing University of Information Science & Technology (NUIST)
-- Group project: Agu Tamakloe Jerry (202453083006) and Allotey Jessica Emmanuella Akushika (202453083008)
-- Tutor: Ling Tan
--
-- PURPOSE   Role-based access control (least privilege): roles, grants,
--           the student-facing view v_my_transcript, the procedure
--           register_me and three demonstration accounts.
-- RUN ORDER Run AFTER 01_create_database.sql, as an administrative account
--           (for example root). Then run the test scripts 04, 05 and 06,
--           each from its OWN connection logged in as the named account
--           (MySQL Workbench: Database > Manage Connections, or the mysql
--           command-line client).
-- NOTE      The passwords below are placeholders for the course demo only.
--           Never reuse them in a real system.
-- =====================================================================

USE course_registration_db;

-- ---------------------------------------------------------------------
-- Part 1. Student-facing objects
-- v_my_transcript shows a student only their own rows. Student accounts
-- are named after the student number, and USER() returns the account the
-- client connected as, even inside a view that runs with definer rights.
-- ---------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_my_transcript AS
SELECT semester, course_code, title, credits, section_number, lecturer,
       status, coursework_score, exam_score, total_score, grade
FROM v_student_transcript
WHERE student_number = SUBSTRING_INDEX(USER(), '@', 1);

-- register_me lets a student register only themselves: the student number
-- is taken from the connected account, not from a parameter.
DROP PROCEDURE IF EXISTS register_me;
DELIMITER $$
CREATE PROCEDURE register_me (
    IN p_course_code    VARCHAR(15),
    IN p_section_number TINYINT,
    IN p_semester_name  VARCHAR(30)
)
SQL SECURITY DEFINER
BEGIN
    CALL register_student(SUBSTRING_INDEX(USER(), '@', 1),
                          p_course_code, p_section_number, p_semester_name);
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- Part 2. Roles and their privileges (least privilege)
-- ---------------------------------------------------------------------
CREATE ROLE IF NOT EXISTS 'registry_staff', 'lecturer_role', 'student_role';

-- Registry staff: manage the data and run the registration procedure.
-- No CREATE, ALTER, DROP or account management.
GRANT SELECT, INSERT, UPDATE, DELETE ON course_registration_db.* TO 'registry_staff';
GRANT EXECUTE ON PROCEDURE course_registration_db.register_student TO 'registry_staff';

-- Lecturers: read class and transcript information, and record scores only.
GRANT SELECT ON course_registration_db.enrollments           TO 'lecturer_role';
GRANT SELECT ON course_registration_db.v_student_transcript  TO 'lecturer_role';
GRANT SELECT ON course_registration_db.v_section_summary     TO 'lecturer_role';
GRANT UPDATE (coursework_score, exam_score)
      ON course_registration_db.enrollments                  TO 'lecturer_role';

-- Students: own transcript, section availability, self-registration.
-- They are NOT granted register_student, which accepts any student number.
GRANT SELECT  ON course_registration_db.v_my_transcript      TO 'student_role';
GRANT SELECT  ON course_registration_db.v_section_summary    TO 'student_role';
GRANT EXECUTE ON PROCEDURE course_registration_db.register_me TO 'student_role';

SHOW GRANTS FOR 'registry_staff';
SHOW GRANTS FOR 'lecturer_role';
SHOW GRANTS FOR 'student_role';

-- ---------------------------------------------------------------------
-- Part 3. Demonstration accounts (password expiry and lockout)
-- ---------------------------------------------------------------------
CREATE USER IF NOT EXISTS 'registrar1'@'localhost'
    IDENTIFIED BY 'Reg#2026_ChangeMe1'
    PASSWORD EXPIRE INTERVAL 90 DAY FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
CREATE USER IF NOT EXISTS 'lecturer_liwei'@'localhost'
    IDENTIFIED BY 'Lec#2026_ChangeMe2'
    PASSWORD EXPIRE INTERVAL 90 DAY FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
CREATE USER IF NOT EXISTS 'S2025021'@'localhost'
    IDENTIFIED BY 'Stu#2026_ChangeMe3'
    PASSWORD EXPIRE INTERVAL 90 DAY FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;

GRANT 'registry_staff' TO 'registrar1'@'localhost';
GRANT 'lecturer_role'  TO 'lecturer_liwei'@'localhost';
GRANT 'student_role'   TO 'S2025021'@'localhost';

-- A role takes effect only when it is active, so set the default roles.
SET DEFAULT ROLE 'registry_staff' TO 'registrar1'@'localhost';
SET DEFAULT ROLE 'lecturer_role'  TO 'lecturer_liwei'@'localhost';
SET DEFAULT ROLE 'student_role'   TO 'S2025021'@'localhost';

-- ---------------------------------------------------------------------
-- Part 4. Inspect the result (administrative account)
-- ---------------------------------------------------------------------
SHOW GRANTS FOR 'registrar1'@'localhost'     USING 'registry_staff';
SHOW GRANTS FOR 'lecturer_liwei'@'localhost' USING 'lecturer_role';
SHOW GRANTS FOR 'S2025021'@'localhost'       USING 'student_role';

-- ---------------------------------------------------------------------
-- Part 5. Tests
-- The access tests are in separate scripts, one per account:
--   04_student_security_testing.sql    (connect as S2025021)
--   05_lecturer_security_testing.sql   (connect as lecturer_liwei)
--   06_registrar_security_testing.sql  (connect as registrar1)
-- ---------------------------------------------------------------------

-- ---------------------------------------------------------------------
-- Part 6. Cleanup (administrative account), optional
-- ---------------------------------------------------------------------
-- DROP USER 'registrar1'@'localhost', 'lecturer_liwei'@'localhost', 'S2025021'@'localhost';
-- DROP ROLE 'registry_staff', 'lecturer_role', 'student_role';
-- DROP VIEW v_my_transcript;
-- DROP PROCEDURE register_me;

-- ---------------------------------------------------------------------
-- Backup (run in a terminal, not in the SQL editor)
-- mysqldump --routines --single-transaction -u root -p course_registration_db > course_registration_db.sql
-- ---------------------------------------------------------------------
