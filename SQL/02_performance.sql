-- =====================================================================
-- 02_performance.sql
-- Course Registration and Academic Records Database (MySQL 8.0)
-- Database Fundamentals & Systems, NUIST
--
-- PURPOSE   Performance experiment in a SEPARATE database
--           (course_registration_perf), so the main database is untouched.
--           It loads synthetic data at three scales, then measures four
--           queries (Q1-Q4) with EXPLAIN and the session profiler, adds
--           indexes, and measures again.
-- PREREQ    01_create_database.sql must have been run first (the reference
--           tables are copied from course_registration_db).
-- HOW TO RUN Run it BLOCK BY BLOCK in MySQL Workbench, in the order written,
--           reading each result before moving on. The blocks are labelled
--           Scale A (2,000 students), Scale B (20,000) and Scale C (100,000).
--           Do not run the whole file in one click: the timing blocks must be
--           executed one at a time. If a session is reopened, run the
--           "SESSION START" block first.
-- NOTE      Timings depend on the machine; the report states the hardware used.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS course_registration_perf
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE course_registration_perf;

DROP TABLE IF EXISTS enrollments, course_sections, students,
                     courses, semesters, lecturers, departments;

CREATE TABLE departments     LIKE course_registration_db.departments;
CREATE TABLE lecturers       LIKE course_registration_db.lecturers;
CREATE TABLE students        LIKE course_registration_db.students;
CREATE TABLE courses         LIKE course_registration_db.courses;
CREATE TABLE semesters       LIKE course_registration_db.semesters;
CREATE TABLE course_sections LIKE course_registration_db.course_sections;
CREATE TABLE enrollments     LIKE course_registration_db.enrollments;

INSERT INTO departments SELECT * FROM course_registration_db.departments;
INSERT INTO lecturers   SELECT * FROM course_registration_db.lecturers;
INSERT INTO courses     SELECT * FROM course_registration_db.courses;
INSERT INTO semesters   SELECT * FROM course_registration_db.semesters;

USE course_registration_perf;
SET SESSION cte_max_recursion_depth = 1000000;

SET @n_students = 2000;                -- Scale A
SET @sections_per_course_semester = 2; -- Scale A

TRUNCATE TABLE enrollments;
TRUNCATE TABLE course_sections;
TRUNCATE TABLE students;

INSERT INTO students (student_number, first_name, last_name, email, admission_date, department_id)
WITH RECURSIVE seq (n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < @n_students
)
SELECT CONCAT('P', LPAD(n, 7, '0')),
       CONCAT('First', n),
       CONCAT('Surname', n MOD 1000),
       CONCAT('p', n, '@perf.example.edu'),
       DATE_ADD('2022-09-01', INTERVAL (n MOD 4) YEAR),
       1 + (n MOD 4)
FROM seq;

INSERT INTO course_sections (course_id, semester_id, lecturer_id, section_number, classroom, capacity)
WITH RECURSIVE seq (n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < @sections_per_course_semester
)
SELECT c.course_id, sem.semester_id,
       1 + ((c.course_id + sem.semester_id + seq.n) MOD 6),
       seq.n, CONCAT('R', seq.n), 500
FROM courses AS c
CROSS JOIN semesters AS sem
CROSS JOIN seq;

SET @n_sections = (SELECT COUNT(*) FROM course_sections);

INSERT INTO enrollments (student_id, section_id, status, coursework_score, exam_score)
SELECT s.student_id,
       1 + ((s.student_id * 7 + k.k * 13) MOD @n_sections),
       CASE WHEN (s.student_id + k.k) MOD 20 = 0 THEN 'Dropped'
            WHEN (s.student_id + k.k) MOD 10 = 1 THEN 'Registered'
            ELSE 'Completed' END,
       CASE WHEN (s.student_id + k.k) MOD 20 = 0 OR (s.student_id + k.k) MOD 10 = 1 THEN NULL
            ELSE 10 + ((s.student_id * 31 + k.k * 17) MOD 61) * 0.5 END,
       CASE WHEN (s.student_id + k.k) MOD 20 = 0 OR (s.student_id + k.k) MOD 10 = 1 THEN NULL
            ELSE 15 + ((s.student_id * 37 + k.k * 11) MOD 91) * 0.5 END
FROM students AS s
CROSS JOIN (SELECT 0 AS k UNION ALL SELECT 1 UNION ALL SELECT 2
            UNION ALL SELECT 3 UNION ALL SELECT 4) AS k;

SELECT (SELECT COUNT(*) FROM students)        AS students,
       (SELECT COUNT(*) FROM course_sections) AS sections,
       (SELECT COUNT(*) FROM enrollments)     AS enrollments;

SELECT status, COUNT(*) AS n FROM enrollments GROUP BY status ORDER BY status;

SELECT MIN(coursework_score), MAX(coursework_score),
       MIN(exam_score), MAX(exam_score) FROM enrollments;

SELECT COUNT(*) AS main_db_enrollments
FROM course_registration_db.enrollments;

USE course_registration_perf;

SELECT table_name, index_name,
       GROUP_CONCAT(column_name ORDER BY seq_in_index) AS columns_indexed
FROM information_schema.statistics
WHERE table_schema = 'course_registration_perf'
  AND table_name IN ('students', 'enrollments')
GROUP BY table_name, index_name
ORDER BY table_name, index_name;

-- Q1: find students by last name (last_name has no index)
EXPLAIN
SELECT student_number, first_name, last_name
FROM students
WHERE last_name = 'Surname123';

-- Q2: control. Look up one student's enrollments by student number (indexed)
SELECT e.enrollment_id, e.status, e.coursework_score, e.exam_score
FROM enrollments AS e
JOIN students AS s ON s.student_id = e.student_id
WHERE s.student_number = 'P0001000';

-- Q3: filter on status and exam score (neither indexed)
SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

-- Q4: course performance, which must read all completed enrollments
SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

SET profiling = 1;

EXPLAIN
SELECT student_number, first_name, last_name
FROM students
WHERE last_name = 'Surname123';

SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT student_number, first_name, last_name
FROM students
WHERE last_name = 'Surname123';

SHOW PROFILES;

USE course_registration_perf;

SET profiling = 1;
SET profiling_history_size = 100;

SELECT student_number, first_name, last_name
FROM students
WHERE last_name = 'Surname123';

SHOW PROFILES;

SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT e.enrollment_id, e.status, e.coursework_score, e.exam_score
FROM enrollments AS e
JOIN students AS s ON s.student_id = e.student_id
WHERE s.student_number = 'P0001000';

SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

-- Q2 plan
EXPLAIN
SELECT e.enrollment_id, e.status, e.coursework_score, e.exam_score
FROM enrollments AS e
JOIN students AS s ON s.student_id = e.student_id
WHERE s.student_number = 'P0001000';

-- Q3 plan
EXPLAIN
SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

-- Q4 plan
EXPLAIN
SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

SHOW PROFILES;

ANALYZE TABLE departments, lecturers, students, courses,
              semesters, course_sections, enrollments;

              SET profiling_history_size = 0;
SET profiling_history_size = 100;

USE course_registration_perf;
SET SESSION cte_max_recursion_depth = 1000000;

SET @n_students = 20000;               -- Scale B
SET @sections_per_course_semester = 17; -- Scale B

TRUNCATE TABLE enrollments;
TRUNCATE TABLE course_sections;
TRUNCATE TABLE students;

INSERT INTO students (student_number, first_name, last_name, email, admission_date, department_id)
WITH RECURSIVE seq (n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < @n_students
)
SELECT CONCAT('P', LPAD(n, 7, '0')),
       CONCAT('First', n),
       CONCAT('Surname', n MOD 1000),
       CONCAT('p', n, '@perf.example.edu'),
       DATE_ADD('2022-09-01', INTERVAL (n MOD 4) YEAR),
       1 + (n MOD 4)
FROM seq;

INSERT INTO course_sections (course_id, semester_id, lecturer_id, section_number, classroom, capacity)
WITH RECURSIVE seq (n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < @sections_per_course_semester
)
SELECT c.course_id, sem.semester_id,
       1 + ((c.course_id + sem.semester_id + seq.n) MOD 6),
       seq.n, CONCAT('R', seq.n), 500
FROM courses AS c
CROSS JOIN semesters AS sem
CROSS JOIN seq;

SET @n_sections = (SELECT COUNT(*) FROM course_sections);

INSERT INTO enrollments (student_id, section_id, status, coursework_score, exam_score)
SELECT s.student_id,
       1 + ((s.student_id * 7 + k.k * 13) MOD @n_sections),
       CASE WHEN (s.student_id + k.k) MOD 20 = 0 THEN 'Dropped'
            WHEN (s.student_id + k.k) MOD 10 = 1 THEN 'Registered'
            ELSE 'Completed' END,
       CASE WHEN (s.student_id + k.k) MOD 20 = 0 OR (s.student_id + k.k) MOD 10 = 1 THEN NULL
            ELSE 10 + ((s.student_id * 31 + k.k * 17) MOD 61) * 0.5 END,
       CASE WHEN (s.student_id + k.k) MOD 20 = 0 OR (s.student_id + k.k) MOD 10 = 1 THEN NULL
            ELSE 15 + ((s.student_id * 37 + k.k * 11) MOD 91) * 0.5 END
FROM students AS s
CROSS JOIN (SELECT 0 AS k UNION ALL SELECT 1 UNION ALL SELECT 2
            UNION ALL SELECT 3 UNION ALL SELECT 4) AS k;

SELECT (SELECT COUNT(*) FROM students)        AS students,
       (SELECT COUNT(*) FROM course_sections) AS sections,
       (SELECT COUNT(*) FROM enrollments)     AS enrollments;

       SET profiling_history_size = 0;
SET profiling_history_size = 100;

-- ============ TIMING QUERIES (no EXPLAIN) ============

-- Q1
SELECT student_number, first_name, last_name
FROM students
WHERE last_name = 'Surname123';

SHOW PROFILES;

-- Q2
SELECT e.enrollment_id, e.status, e.coursework_score, e.exam_score
FROM enrollments AS e
JOIN students AS s ON s.student_id = e.student_id
WHERE s.student_number = 'P0001000';

SHOW PROFILES;

-- Q3
SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

SHOW PROFILES;

-- Q4
SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

SHOW PROFILES;

SET profiling_history_size = 0;
SET profiling_history_size = 100;

SHOW PROFILES

-- SESSION START (run this first, every time)
USE course_registration_perf;
SET profiling = 1;
SET profiling_history_size = 100;
SELECT DATABASE() AS db, @@profiling AS profiling_on;

SET profiling_history_size = 0;
SET profiling_history_size = 100;

-- ============ LOAD SCALE C ============
USE course_registration_perf;
SET SESSION cte_max_recursion_depth = 1000000;

SET @n_students = 100000;               -- Scale C
SET @sections_per_course_semester = 84; -- Scale C

TRUNCATE TABLE enrollments;
TRUNCATE TABLE course_sections;
TRUNCATE TABLE students;

INSERT INTO students (student_number, first_name, last_name, email, admission_date, department_id)
WITH RECURSIVE seq (n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < @n_students
)
SELECT CONCAT('P', LPAD(n, 7, '0')),
       CONCAT('First', n),
       CONCAT('Surname', n MOD 1000),
       CONCAT('p', n, '@perf.example.edu'),
       DATE_ADD('2022-09-01', INTERVAL (n MOD 4) YEAR),
       1 + (n MOD 4)
FROM seq;

INSERT INTO course_sections (course_id, semester_id, lecturer_id, section_number, classroom, capacity)
WITH RECURSIVE seq (n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < @sections_per_course_semester
)
SELECT c.course_id, sem.semester_id,
       1 + ((c.course_id + sem.semester_id + seq.n) MOD 6),
       seq.n, CONCAT('R', seq.n), 500
FROM courses AS c
CROSS JOIN semesters AS sem
CROSS JOIN seq;

SET @n_sections = (SELECT COUNT(*) FROM course_sections);

INSERT INTO enrollments (student_id, section_id, status, coursework_score, exam_score)
SELECT s.student_id,
       1 + ((s.student_id * 7 + k.k * 13) MOD @n_sections),
       CASE WHEN (s.student_id + k.k) MOD 20 = 0 THEN 'Dropped'
            WHEN (s.student_id + k.k) MOD 10 = 1 THEN 'Registered'
            ELSE 'Completed' END,
       CASE WHEN (s.student_id + k.k) MOD 20 = 0 OR (s.student_id + k.k) MOD 10 = 1 THEN NULL
            ELSE 10 + ((s.student_id * 31 + k.k * 17) MOD 61) * 0.5 END,
       CASE WHEN (s.student_id + k.k) MOD 20 = 0 OR (s.student_id + k.k) MOD 10 = 1 THEN NULL
            ELSE 15 + ((s.student_id * 37 + k.k * 11) MOD 91) * 0.5 END
FROM students AS s
CROSS JOIN (SELECT 0 AS k UNION ALL SELECT 1 UNION ALL SELECT 2
            UNION ALL SELECT 3 UNION ALL SELECT 4) AS k;

SELECT (SELECT COUNT(*) FROM students)        AS students,
       (SELECT COUNT(*) FROM course_sections) AS sections,
       (SELECT COUNT(*) FROM enrollments)     AS enrollments;SELECT (SELECT COUNT(*) FROM students)        AS students,
       (SELECT COUNT(*) FROM course_sections) AS sections,
       (SELECT COUNT(*) FROM enrollments)     AS enrollments;

       ANALYZE TABLE departments, lecturers, students, courses,
              semesters, course_sections, enrollments;

SELECT (SELECT COUNT(*) FROM students)        AS students,
       (SELECT COUNT(*) FROM course_sections) AS sections,
       (SELECT COUNT(*) FROM enrollments)     AS enrollments;

       -- ============ EXPLAIN QUERIES, SCALE C (plan only) ============

-- Q1 plan
EXPLAIN
SELECT student_number, first_name, last_name
FROM students
WHERE last_name = 'Surname123';

-- Q2 plan
EXPLAIN
SELECT e.enrollment_id, e.status, e.coursework_score, e.exam_score
FROM enrollments AS e
JOIN students AS s ON s.student_id = e.student_id
WHERE s.student_number = 'P0001000';

-- Q3 plan
EXPLAIN
SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

-- Q4 plan
EXPLAIN
SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

-- ============ TIMING, SCALE C (plain queries) ============

-- Q1 timing
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT student_number, first_name, last_name
FROM students
WHERE last_name = 'Surname123';

SHOW PROFILES;

-- Q2 timing
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT e.enrollment_id, e.status, e.coursework_score, e.exam_score
FROM enrollments AS e
JOIN students AS s ON s.student_id = e.student_id
WHERE s.student_number = 'P0001000';

SHOW PROFILES;

-- Q3 timing
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

SHOW PROFILES;

-- Q4 timing
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

SHOW PROFILES;

-- ============ ADD INDEXES (Scale C) ============
USE course_registration_perf;

CREATE INDEX idx_students_last_name
    ON students (last_name);

CREATE INDEX idx_enrollments_status_exam
    ON enrollments (status, exam_score);

ANALYZE TABLE students, enrollments;

SELECT table_name, index_name,
       GROUP_CONCAT(column_name ORDER BY seq_in_index) AS columns_indexed
FROM information_schema.statistics
WHERE table_schema = 'course_registration_perf'
  AND table_name IN ('students', 'enrollments')
GROUP BY table_name, index_name
ORDER BY table_name, index_name;

-- ============ EXPLAIN QUERIES, AFTER INDEXES (plan only) ============

-- Q1 plan (after)
EXPLAIN
SELECT student_number, first_name, last_name
FROM students
WHERE last_name = 'Surname123';

-- Q2 plan (after)
EXPLAIN
SELECT e.enrollment_id, e.status, e.coursework_score, e.exam_score
FROM enrollments AS e
JOIN students AS s ON s.student_id = e.student_id
WHERE s.student_number = 'P0001000';

-- Q3 plan (after)
EXPLAIN
SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

-- Q4 plan (after)
EXPLAIN
SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

-- ============ TIMING, AFTER INDEXES (plain queries) ============

-- Q1 timing (after)
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT student_number, first_name, last_name
FROM students
WHERE last_name = 'Surname123';

SHOW PROFILES;

-- Q2 timing (after)
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT e.enrollment_id, e.status, e.coursework_score, e.exam_score
FROM enrollments AS e
JOIN students AS s ON s.student_id = e.student_id
WHERE s.student_number = 'P0001000';

SHOW PROFILES;

-- Q3 timing (after)
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

SHOW PROFILES;

-- Q4 timing (after)
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

SHOW PROFILES;

-- ============ REPLACE THE INDEX (Scale C) ============
DROP INDEX idx_enrollments_status_exam ON enrollments;

CREATE INDEX idx_enrollments_status_exam_cover
    ON enrollments (status, exam_score, section_id, coursework_score);

ANALYZE TABLE enrollments;

-- ============ EXPLAIN, AFTER INDEX REPLACEMENT ============

-- Q3 plan (cover index)
EXPLAIN
SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

-- Q4 plan (cover index)
EXPLAIN
SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

-- Q4 forced: plan only
EXPLAIN
SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e FORCE INDEX (idx_enrollments_status_exam_cover)
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

-- ============ TIMING, AFTER INDEX REPLACEMENT ============

-- Q3 timing (cover index)
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

SHOW PROFILES;

-- Q4 timing (optimizer's own plan)
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

SHOW PROFILES;

-- Q4 forced timing (covering index forced)
SET profiling_history_size = 0;
SET profiling_history_size = 100;

SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total
FROM enrollments AS e FORCE INDEX (idx_enrollments_status_exam_cover)
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
ORDER BY c.course_code;

SHOW PROFILES;

SELECT table_name,
       ROUND(data_length  / 1024 / 1024, 1) AS data_mb,
       ROUND(index_length / 1024 / 1024, 1) AS index_mb
FROM information_schema.tables
WHERE table_schema = 'course_registration_perf'
  AND table_name IN ('students', 'enrollments')
ORDER BY table_name;

EXPLAIN ANALYZE
SELECT COUNT(*) AS high_exam_count
FROM enrollments
WHERE status = 'Completed' AND exam_score >= 58;

SELECT table_name, index_name,
       GROUP_CONCAT(column_name ORDER BY seq_in_index) AS columns_indexed
FROM information_schema.statistics
WHERE table_schema = 'course_registration_perf'
  AND table_name IN ('students', 'enrollments')
GROUP BY table_name, index_name
ORDER BY table_name, index_name;

SELECT table_name, index_name,
       ROUND(stat_value * @@innodb_page_size / 1024 / 1024, 1) AS size_mb
FROM mysql.innodb_index_stats
WHERE database_name = 'course_registration_perf'
  AND table_name IN ('students', 'enrollments')
  AND stat_name = 'size'
ORDER BY table_name, index_name;
