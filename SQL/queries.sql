-- =====================================================================
-- queries.sql
-- Course Registration and Academic Records Database (MySQL 8.0)
-- Database Fundamentals & Systems, Nanjing University of Information Science & Technology (NUIST)
-- Group project: Agu Tamakloe Jerry (202453083006) and Allotey Jessica Emmanuella Akushika (202453083008)
-- Tutor: Ling Tan
--
-- PURPOSE   Read-only demonstration queries (joins, aggregates, subqueries,
--           set operations) plus two self-cleaning demos: a DML demo and a
--           transaction ROLLBACK demo. Both demos leave the data unchanged.
-- RUN ORDER After 01_create_database.sql.
-- =====================================================================

USE course_registration_db;

-- ---------------------------------------------------------------------
-- A. Constraint inspection
-- ---------------------------------------------------------------------

SELECT table_name, constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'course_registration_db'
ORDER BY table_name, constraint_type;

SELECT table_name,
       SUM(constraint_type = 'PRIMARY KEY') AS pk,
       SUM(constraint_type = 'FOREIGN KEY') AS fk,
       SUM(constraint_type = 'UNIQUE')      AS uq,
       SUM(constraint_type = 'CHECK')       AS chk
FROM information_schema.table_constraints
WHERE table_schema = 'course_registration_db'
GROUP BY table_name
ORDER BY table_name;

-- ---------------------------------------------------------------------
-- B. Data checks and queries
-- ---------------------------------------------------------------------

 SELECT sem.name AS semester, e.status, COUNT(*) AS n
FROM enrollments AS e
JOIN course_sections AS cs  ON cs.section_id  = e.section_id
JOIN semesters       AS sem ON sem.semester_id = cs.semester_id
GROUP BY sem.name, sem.start_date, e.status
ORDER BY sem.start_date, e.status;

SELECT st.student_number, c.course_code,
       e.coursework_score AS cw, e.exam_score AS ex,
       e.coursework_score + e.exam_score AS total,
       CASE
         WHEN e.coursework_score IS NULL OR e.exam_score IS NULL THEN NULL
         WHEN e.coursework_score + e.exam_score >= 90 THEN 'A'
         WHEN e.coursework_score + e.exam_score >= 80 THEN 'B'
         WHEN e.coursework_score + e.exam_score >= 70 THEN 'C'
         WHEN e.coursework_score + e.exam_score >= 60 THEN 'D'
         WHEN e.coursework_score + e.exam_score >= 50 THEN 'E'
         ELSE 'F'
       END AS grade
FROM enrollments AS e
JOIN students        AS st ON st.student_id = e.student_id
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
  AND (st.student_number, c.course_code) IN
      (('S2025021','CS101'),('S2025024','CS101'),('S2025025','CS101'),
       ('S2025029','CS101'),('S2024014','CS101'),('S2025022','CS101'),
       ('S2025023','CS101'),('S2025026','CS101'),('S2025028','CS101'),
       ('S2025027','MA101'))
ORDER BY total DESC;

SELECT grade, COUNT(*) AS n
FROM (SELECT CASE WHEN total >= 90 THEN 'A' WHEN total >= 80 THEN 'B'
                  WHEN total >= 70 THEN 'C' WHEN total >= 60 THEN 'D'
                  WHEN total >= 50 THEN 'E' ELSE 'F' END AS grade
      FROM (SELECT coursework_score + exam_score AS total
            FROM enrollments
            WHERE coursework_score IS NOT NULL AND exam_score IS NOT NULL) AS t1) AS t2
GROUP BY grade ORDER BY grade;

SELECT s.student_number FROM students AS s
LEFT JOIN enrollments AS e ON e.student_id = s.student_id
WHERE e.enrollment_id IS NULL;

SELECT c.course_code FROM courses AS c
LEFT JOIN course_sections AS cs ON cs.course_id = c.course_id
WHERE cs.section_id IS NULL;

SELECT st.student_number,
       CONCAT(st.first_name, ' ', st.last_name) AS student,
       e.status,
       e.coursework_score AS cw,
       e.exam_score AS ex,
       e.coursework_score + e.exam_score AS total
FROM enrollments AS e
JOIN students        AS st  ON st.student_id  = e.student_id
JOIN course_sections AS cs  ON cs.section_id  = e.section_id
JOIN courses         AS c   ON c.course_id    = cs.course_id
JOIN semesters       AS sem ON sem.semester_id = cs.semester_id
WHERE c.course_code = 'CS101'
  AND cs.section_number = 1
  AND sem.name = '2025-2026 Autumn'
ORDER BY st.student_number;

SELECT sem.name AS semester, c.course_code, c.credits, e.status,
       e.coursework_score AS cw, e.exam_score AS ex,
       e.coursework_score + e.exam_score AS total
FROM enrollments AS e
JOIN students        AS st  ON st.student_id  = e.student_id
JOIN course_sections AS cs  ON cs.section_id  = e.section_id
JOIN courses         AS c   ON c.course_id    = cs.course_id
JOIN semesters       AS sem ON sem.semester_id = cs.semester_id
WHERE st.student_number = 'S2024014'
ORDER BY sem.start_date;

SELECT c.course_code,
       COUNT(*) AS completed,
       ROUND(AVG(e.coursework_score + e.exam_score), 1) AS avg_total,
       MIN(e.coursework_score + e.exam_score) AS lowest,
       MAX(e.coursework_score + e.exam_score) AS highest
FROM enrollments AS e
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
GROUP BY c.course_code
HAVING COUNT(*) >= 5
ORDER BY avg_total DESC;

SELECT l.full_name,
       COUNT(DISTINCT cs.section_id) AS sections,
       COUNT(e.enrollment_id)        AS active_enrollments
FROM lecturers AS l
LEFT JOIN course_sections AS cs ON cs.lecturer_id = l.lecturer_id
LEFT JOIN enrollments     AS e  ON e.section_id = cs.section_id
                               AND e.status <> 'Dropped'
GROUP BY l.lecturer_id, l.full_name
ORDER BY active_enrollments DESC, l.full_name;

SELECT ROUND(AVG(coursework_score + exam_score), 2) AS overall_avg
FROM enrollments
WHERE status = 'Completed';

SELECT st.student_number, c.course_code,
       e.coursework_score + e.exam_score AS total
FROM enrollments AS e
JOIN students        AS st ON st.student_id = e.student_id
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
  AND e.coursework_score + e.exam_score >
      (SELECT AVG(coursework_score + exam_score)
       FROM enrollments
       WHERE status = 'Completed')
ORDER BY total DESC, st.student_number
LIMIT 8;

SELECT st.student_number, CONCAT(st.first_name, ' ', st.last_name) AS student
FROM students AS st
WHERE st.student_id IN
      (SELECT student_id
       FROM enrollments
       WHERE coursework_score + exam_score < 50)
ORDER BY st.student_number;

SELECT s.student_number
FROM students AS s
WHERE NOT EXISTS (SELECT 1 FROM enrollments AS e WHERE e.student_id = s.student_id)
ORDER BY s.student_number;

SELECT c.course_code, st.student_number,
       e.coursework_score + e.exam_score AS total
FROM enrollments AS e
JOIN students        AS st ON st.student_id = e.student_id
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE e.status = 'Completed'
  AND e.coursework_score + e.exam_score =
      (SELECT MAX(e2.coursework_score + e2.exam_score)
       FROM enrollments AS e2
       JOIN course_sections AS cs2 ON cs2.section_id = e2.section_id
       WHERE cs2.course_id = cs.course_id
         AND e2.status = 'Completed')
ORDER BY c.course_code;

-- ---------------------------------------------------------------------
-- C. DML demo (INSERT, UPDATE, DELETE on one student, then clean up)
-- ---------------------------------------------------------------------

INSERT INTO enrollments (student_id, section_id)
VALUES ((SELECT student_id FROM students WHERE student_number = 'S2025030'),
        (SELECT cs.section_id
         FROM course_sections AS cs
         JOIN courses   AS c   ON c.course_id    = cs.course_id
         JOIN semesters AS sem ON sem.semester_id = cs.semester_id
         WHERE c.course_code = 'IS330' AND cs.section_number = 1
           AND sem.name = '2026-2027 Autumn'));
SELECT COUNT(*) AS total_now FROM enrollments;

UPDATE enrollments
SET coursework_score = 30.00
WHERE student_id = (SELECT student_id FROM students WHERE student_number = 'S2025030')
  AND section_id = (SELECT cs.section_id
                    FROM course_sections AS cs
                    JOIN courses   AS c   ON c.course_id    = cs.course_id
                    JOIN semesters AS sem ON sem.semester_id = cs.semester_id
                    WHERE c.course_code = 'IS330' AND cs.section_number = 1
                      AND sem.name = '2026-2027 Autumn');

SELECT st.student_number, c.course_code, e.status, e.coursework_score, e.exam_score
FROM enrollments AS e
JOIN students        AS st ON st.student_id = e.student_id
JOIN course_sections AS cs ON cs.section_id = e.section_id
JOIN courses         AS c  ON c.course_id   = cs.course_id
WHERE st.student_number = 'S2025030';

DELETE FROM enrollments
WHERE student_id = (SELECT student_id FROM students WHERE student_number = 'S2025030');
SELECT COUNT(*) AS total_after_delete FROM enrollments;

-- ---------------------------------------------------------------------
-- D. Query the views
-- ---------------------------------------------------------------------

SHOW FULL TABLES WHERE Table_type = 'VIEW';

SELECT semester, course_code, section_number, status,
       coursework_score AS cw, exam_score AS ex, total_score, grade
FROM v_student_transcript
WHERE student_number = 'S2024014'
ORDER BY semester_start;

SELECT grade, COUNT(*) AS n
FROM v_student_transcript
WHERE grade IS NOT NULL
GROUP BY grade ORDER BY grade;

SELECT COUNT(*) AS rows_in_view, SUM(grade IS NULL) AS no_grade_yet
FROM v_student_transcript;

SELECT * FROM v_student_summary ORDER BY weighted_avg DESC, student_number LIMIT 5;
SELECT * FROM v_student_summary WHERE student_number = 'S2024014';
SELECT * FROM v_student_summary WHERE completed_courses = 0 ORDER BY student_number;
SELECT COUNT(*) AS students_in_view FROM v_student_summary;

SELECT semester, course_code, section_number, lecturer,
       capacity, enrolled, seats_left, avg_total
FROM v_section_summary
ORDER BY section_id;

-- ---------------------------------------------------------------------
-- E. Transaction demo (ROLLBACK leaves the table unchanged)
-- ---------------------------------------------------------------------

START TRANSACTION;

INSERT INTO enrollments (student_id, section_id)
VALUES ((SELECT student_id FROM students WHERE student_number = 'S2025030'), 1);

SELECT COUNT(*) AS inside_transaction FROM enrollments;

ROLLBACK;
