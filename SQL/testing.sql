-- =====================================================================
-- testing.sql
-- Course Registration and Academic Records Database (MySQL 8.0)
-- Database Fundamentals & Systems, NUIST
--
-- PURPOSE   Integrity and procedure tests. Every statement in Parts A to C
--           is MEANT TO FAIL: it deliberately breaks one rule, and the
--           expected error is given in the comment above it.
--           Part D tests register_student and restores the data at the end.
-- PREREQ    A fresh run of 01_create_database.sql (76 enrollments, and
--           section_id 14 = SE210, 2026-2027 Autumn).
-- HOW TO RUN Run the statements ONE AT A TIME in MySQL Workbench, as an
--           administrative account. Running the whole file at once stops at
--           the first error.
-- =====================================================================
USE course_registration_db;

-- ---------------------------------------------------------------------
-- Part A. Constraint tests on departments, courses, lecturers, semesters,
--         course_sections
-- ---------------------------------------------------------------------

-- A1  Duplicate department code. Expected: Error 1062 (UNIQUE)
INSERT INTO departments (dept_code, dept_name) VALUES ('CS', 'Computing');

-- A2  Credits out of range. Expected: Error 3819 (CHECK)
INSERT INTO courses (course_code, title, credits, department_id)
VALUES ('XX999', 'Test Course', 9, 1);

-- A3  Department that does not exist. Expected: Error 1452 (FOREIGN KEY)
INSERT INTO lecturers (full_name, email, department_id)
VALUES ('Test Person', 'test@example.edu', 99);

-- A4  Semester that ends before it starts. Expected: Error 3819 (CHECK)
INSERT INTO semesters (name, start_date, end_date)
VALUES ('Bad Term', '2027-06-30', '2027-02-01');

-- A5  Same course, semester and section number twice. Expected: Error 1062 (UNIQUE)
INSERT INTO course_sections (course_id, semester_id, lecturer_id, section_number, classroom, capacity)
VALUES (
  (SELECT course_id   FROM courses   WHERE course_code='CS101'),
  (SELECT semester_id FROM semesters WHERE name='2025-2026 Autumn'),
  (SELECT lecturer_id FROM lecturers WHERE email='li.wei@example.edu'),
  1, 'A999', 40);

-- ---------------------------------------------------------------------
-- Part B. Constraint tests on enrollments
-- ---------------------------------------------------------------------

-- B1  Same student, same section twice. Expected: Error 1062 (UNIQUE)
INSERT INTO enrollments (student_id, section_id)
VALUES ((SELECT student_id FROM students WHERE student_number='S2025021'),
        (SELECT cs.section_id FROM course_sections cs
           JOIN courses c   ON c.course_id = cs.course_id
           JOIN semesters s ON s.semester_id = cs.semester_id
          WHERE c.course_code='CS101' AND cs.section_number=1 AND s.name='2025-2026 Autumn'));

-- B2  Coursework above 40. Expected: Error 3819 (CHECK)
INSERT INTO enrollments (student_id, section_id, status, coursework_score, exam_score)
VALUES ((SELECT student_id FROM students WHERE student_number='S2025030'), 1, 'Completed', 45, 50);

-- B3  Exam above 60. Expected: Error 3819 (CHECK)
INSERT INTO enrollments (student_id, section_id, status, coursework_score, exam_score)
VALUES ((SELECT student_id FROM students WHERE student_number='S2025030'), 1, 'Completed', 30, 61);

-- B4  Invalid status. Expected: Error 3819 (CHECK)
INSERT INTO enrollments (student_id, section_id, status)
VALUES ((SELECT student_id FROM students WHERE student_number='S2025030'), 1, 'Pending');

-- B5  Student that does not exist. Expected: Error 1452 (FOREIGN KEY)
INSERT INTO enrollments (student_id, section_id) VALUES (9999, 1);

-- ---------------------------------------------------------------------
-- Part C. UPDATE and DELETE restrictions
-- ---------------------------------------------------------------------

-- C1  An UPDATE cannot break a CHECK either. Expected: Error 3819 (CHECK)
UPDATE enrollments SET exam_score = 75
WHERE student_id = (SELECT student_id FROM students WHERE student_number = 'S2025021');

-- C2  Cannot delete a course that has sections. Expected: Error 1451 (FOREIGN KEY, RESTRICT)
DELETE FROM courses WHERE course_code = 'CS101';

-- C3  Cannot delete a department that has courses, students or lecturers.
--     Expected: Error 1451 (FOREIGN KEY, RESTRICT)
DELETE FROM departments WHERE dept_code = 'CS';

-- C4  Cannot delete a student who has enrollments. Expected: Error 1451 (FOREIGN KEY, RESTRICT)
DELETE FROM students WHERE student_number = 'S2025021';

-- ---------------------------------------------------------------------
-- Part D. Stored procedure register_student (SE210, 2026-2027 Autumn)
-- ---------------------------------------------------------------------

-- R1  Register a student. Expected: succeeds (enrollments 76 -> 77)
CALL register_student('S2025030', 'SE210', 1, '2026-2027 Autumn');

-- R2  Duplicate registration. Expected: Error 1062
CALL register_student('S2025030', 'SE210', 1, '2026-2027 Autumn');

-- R3  Expected: total_after_dup = 77 (the failed call was rolled back)
SELECT COUNT(*) AS total_after_dup FROM enrollments;

-- R4  Make the section full (capacity lowered to the current enrollment)
UPDATE course_sections SET capacity = 4 WHERE section_id = 14;

-- R5  Expected: Error 1644, Section is full
CALL register_student('S2025027', 'SE210', 1, '2026-2027 Autumn');

-- R6  Expected: seats_left = 0, then total_after_full = 77
SELECT seats_left FROM v_section_summary
WHERE course_code = 'SE210' AND semester = '2026-2027 Autumn';
SELECT COUNT(*) AS total_after_full FROM enrollments;

-- R7  Expected: Error 1644, Section not found
CALL register_student('S2025027', 'XX999', 1, '2026-2027 Autumn');

-- R8  Expected: Error 1644, Student not found
CALL register_student('S9999999', 'SE210', 1, '2026-2027 Autumn');

-- R9  Restore the original data (capacity back to 35, test enrollment removed)
UPDATE course_sections SET capacity = 35 WHERE section_id = 14;
DELETE FROM enrollments
WHERE student_id = (SELECT student_id FROM students WHERE student_number = 'S2025030');

-- R10 Expected: total = 76 again, and capacity 35 for SE210
SELECT COUNT(*) AS total FROM enrollments;
SELECT capacity, enrolled, seats_left FROM v_section_summary
WHERE course_code = 'SE210' AND semester = '2026-2027 Autumn';
