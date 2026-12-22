-- =====================================================================
-- 01_create_database.sql
-- Course Registration and Academic Records Database (MySQL 8.0)
-- Database Fundamentals & Systems, Nanjing University of Information Science & Technology (NUIST)
-- Group project: Agu Tamakloe Jerry (202453083006) and Allotey Jessica Emmanuella Akushika (202453083008)
-- Tutor: Ling Tan
--
-- PURPOSE   Builds the main database course_registration_db: 7 tables,
--           constraints, sample data (76 enrollments), 3 views and the
--           stored procedure register_student.
-- RUN ORDER Run this script FIRST, as an administrative account (e.g. root).
-- WARNING   The first statement drops course_registration_db if it already
--           exists, so the script can be re-run from a clean state.
-- AFTER     02_performance.sql, 03_security.sql, testing.sql and
--           queries.sql all depend on the objects created here.
-- =====================================================================

SELECT VERSION();

DROP DATABASE IF EXISTS course_registration_db;
CREATE DATABASE course_registration_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE course_registration_db;

-- ---------------------------------------------------------------------
-- Part 1. Tables
-- ---------------------------------------------------------------------

CREATE TABLE departments (
    department_id INT NOT NULL AUTO_INCREMENT,
    dept_code     VARCHAR(10)  NOT NULL,
    dept_name     VARCHAR(100) NOT NULL,
    PRIMARY KEY (department_id),
    CONSTRAINT uq_departments_code UNIQUE (dept_code),
    CONSTRAINT uq_departments_name UNIQUE (dept_name)
) ENGINE=InnoDB;

CREATE TABLE lecturers (
    lecturer_id   INT NOT NULL AUTO_INCREMENT,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(100) NOT NULL,
    department_id INT NOT NULL,
    PRIMARY KEY (lecturer_id),
    CONSTRAINT uq_lecturers_email UNIQUE (email),
    CONSTRAINT fk_lecturers_department
        FOREIGN KEY (department_id) REFERENCES departments (department_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE students (
    student_id     INT NOT NULL AUTO_INCREMENT,
    student_number VARCHAR(20)  NOT NULL,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(100) NOT NULL,
    admission_date DATE         NOT NULL,
    department_id  INT          NOT NULL,
    PRIMARY KEY (student_id),
    CONSTRAINT uq_students_number UNIQUE (student_number),
    CONSTRAINT uq_students_email  UNIQUE (email),
    CONSTRAINT fk_students_department
        FOREIGN KEY (department_id) REFERENCES departments (department_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE courses (
    course_id     INT NOT NULL AUTO_INCREMENT,
    course_code   VARCHAR(15)  NOT NULL,
    title         VARCHAR(150) NOT NULL,
    credits       TINYINT      NOT NULL,
    department_id INT          NOT NULL,
    PRIMARY KEY (course_id),
    CONSTRAINT uq_courses_code UNIQUE (course_code),
    CONSTRAINT chk_courses_credits CHECK (credits BETWEEN 1 AND 6),
    CONSTRAINT fk_courses_department
        FOREIGN KEY (department_id) REFERENCES departments (department_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE semesters (
    semester_id INT NOT NULL AUTO_INCREMENT,
    name        VARCHAR(30) NOT NULL,
    start_date  DATE        NOT NULL,
    end_date    DATE        NOT NULL,
    PRIMARY KEY (semester_id),
    CONSTRAINT uq_semesters_name UNIQUE (name),
    CONSTRAINT chk_semesters_dates CHECK (end_date > start_date)
) ENGINE=InnoDB;

CREATE TABLE course_sections (
    section_id     INT NOT NULL AUTO_INCREMENT,
    course_id      INT NOT NULL,
    semester_id    INT NOT NULL,
    lecturer_id    INT NOT NULL,
    section_number TINYINT NOT NULL DEFAULT 1,
    classroom      VARCHAR(30),
    capacity       SMALLINT NOT NULL DEFAULT 40,
    PRIMARY KEY (section_id),
    CONSTRAINT uq_sections_course_semester_number
        UNIQUE (course_id, semester_id, section_number),
    CONSTRAINT chk_sections_capacity CHECK (capacity > 0),
    CONSTRAINT fk_sections_course
        FOREIGN KEY (course_id) REFERENCES courses (course_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_sections_semester
        FOREIGN KEY (semester_id) REFERENCES semesters (semester_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_sections_lecturer
        FOREIGN KEY (lecturer_id) REFERENCES lecturers (lecturer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE enrollments (
    enrollment_id    INT NOT NULL AUTO_INCREMENT,
    student_id       INT NOT NULL,
    section_id       INT NOT NULL,
    status           VARCHAR(12) NOT NULL DEFAULT 'Registered',
    coursework_score DECIMAL(5,2),
    exam_score       DECIMAL(5,2),
    PRIMARY KEY (enrollment_id),
    CONSTRAINT uq_enrollments_student_section UNIQUE (student_id, section_id),
    CONSTRAINT chk_enrollments_status
        CHECK (status IN ('Registered', 'Dropped', 'Completed')),
    CONSTRAINT chk_enrollments_coursework
        CHECK (coursework_score BETWEEN 0 AND 40),
    CONSTRAINT chk_enrollments_exam
        CHECK (exam_score BETWEEN 0 AND 60),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id) REFERENCES students (student_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_enrollments_section
        FOREIGN KEY (section_id) REFERENCES course_sections (section_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Part 2. Sample data (parents before children because of foreign keys)
-- ---------------------------------------------------------------------

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

INSERT INTO departments (dept_code, dept_name) VALUES
('CS',   'Computer Science'),
('SE',   'Software Engineering'),
('IS',   'Information Systems'),
('MATH', 'Mathematics');

INSERT INTO lecturers (full_name, email, department_id) VALUES
('Dr. Li Wei',     'li.wei@example.edu',     (SELECT department_id FROM departments WHERE dept_code = 'CS')),
('Dr. Esi Owusu',  'esi.owusu@example.edu',  (SELECT department_id FROM departments WHERE dept_code = 'CS')),
('Prof. Chen Yu',  'chen.yu@example.edu',    (SELECT department_id FROM departments WHERE dept_code = 'SE')),
('Dr. Kofi Mensah','kofi.mensah@example.edu',(SELECT department_id FROM departments WHERE dept_code = 'SE')),
('Dr. Zhang Min',  'zhang.min@example.edu',  (SELECT department_id FROM departments WHERE dept_code = 'IS')),
('Dr. Ama Asante', 'ama.asante@example.edu', (SELECT department_id FROM departments WHERE dept_code = 'MATH'));

INSERT INTO semesters (name, start_date, end_date) VALUES
('2025-2026 Autumn', '2025-09-01', '2026-01-15'),
('2025-2026 Spring', '2026-02-23', '2026-06-30'),
('2026-2027 Autumn', '2026-09-07', '2027-01-15');

INSERT INTO courses (course_code, title, credits, department_id) VALUES
('CS101',  'Introduction to Programming',        4, (SELECT department_id FROM departments WHERE dept_code = 'CS')),
('CS201',  'Data Structures and Algorithms',     4, (SELECT department_id FROM departments WHERE dept_code = 'CS')),
('CS301',  'Database Fundamentals and Systems',  3, (SELECT department_id FROM departments WHERE dept_code = 'CS')),
('CS310',  'Computer Networks',                  3, (SELECT department_id FROM departments WHERE dept_code = 'CS')),
('SE210',  'Software Engineering Principles',    3, (SELECT department_id FROM departments WHERE dept_code = 'SE')),
('SE320',  'Mobile Application Development',     3, (SELECT department_id FROM departments WHERE dept_code = 'SE')),
('IS220',  'Systems Analysis and Design',        3, (SELECT department_id FROM departments WHERE dept_code = 'IS')),
('IS330',  'Information Security',               2, (SELECT department_id FROM departments WHERE dept_code = 'IS')),
('MA101',  'Calculus I',                         4, (SELECT department_id FROM departments WHERE dept_code = 'MATH')),
('MA210',  'Discrete Mathematics',               3, (SELECT department_id FROM departments WHERE dept_code = 'MATH'));

INSERT INTO students (student_number, first_name, last_name, email, admission_date, department_id) VALUES
('S2023001','Kwame','Boateng','kwame.boateng@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2023002','Ama','Serwaa','ama.serwaa@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2023003','Yang','Liu','yang.liu@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2023004','Esi','Quaye','esi.quaye@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='SE')),
('S2023005','Yaw','Darko','yaw.darko@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='SE')),
('S2023006','Xiao','Chen','xiao.chen@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='IS')),
('S2023007','Efua','Mensah','efua.mensah@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2023008','Kojo','Annan','kojo.annan@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='MATH')),
('S2023009','Fang','Wang','fang.wang@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='SE')),
('S2023010','Abena','Osei','abena.osei@students.example.edu','2023-09-01',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2024011','Nana','Yeboah','nana.yeboah@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2024012','Lei','Zhao','lei.zhao@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2024013','Akosua','Frimpong','akosua.frimpong@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='SE')),
('S2024014','Kofi','Adjei','kofi.adjei@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2024015','Lin','Mei','lin.mei@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='IS')),
('S2024016','Yaa','Asantewaa','yaa.asantewaa@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='IS')),
('S2024017','Daniel','Tetteh','daniel.tetteh@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='SE')),
('S2024018','Hao','Sun','hao.sun@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2024019','Adwoa','Boakye','adwoa.boakye@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='MATH')),
('S2024020','Ibrahim','Musah','ibrahim.musah@students.example.edu','2024-09-02',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2025021','Qing','Zhou','qing.zhou@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2025022','Gifty','Ansah','gifty.ansah@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='SE')),
('S2025023','Samuel','Ofori','samuel.ofori@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='IS')),
('S2025024','Ting','Huang','ting.huang@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2025025','Kwesi','Appiah','kwesi.appiah@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2025026','Na','Li','na.li@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='SE')),
('S2025027','Naa','Lamiokor','naa.lamiokor@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='MATH')),
('S2025028','Emmanuel','Nti','emmanuel.nti@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='IS')),
('S2025029','Jing','Xu','jing.xu@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='CS')),
('S2025030','Rita','Danso','rita.danso@students.example.edu','2025-09-01',(SELECT department_id FROM departments WHERE dept_code='MATH'));

INSERT INTO course_sections (course_id, semester_id, lecturer_id, section_number, classroom, capacity) VALUES
-- 2025-2026 Autumn
((SELECT course_id FROM courses WHERE course_code='CS101'),(SELECT semester_id FROM semesters WHERE name='2025-2026 Autumn'),(SELECT lecturer_id FROM lecturers WHERE email='li.wei@example.edu'),1,'A101',40),
((SELECT course_id FROM courses WHERE course_code='CS101'),(SELECT semester_id FROM semesters WHERE name='2025-2026 Autumn'),(SELECT lecturer_id FROM lecturers WHERE email='esi.owusu@example.edu'),2,'A102',40),
((SELECT course_id FROM courses WHERE course_code='MA101'),(SELECT semester_id FROM semesters WHERE name='2025-2026 Autumn'),(SELECT lecturer_id FROM lecturers WHERE email='ama.asante@example.edu'),1,'B201',50),
((SELECT course_id FROM courses WHERE course_code='SE210'),(SELECT semester_id FROM semesters WHERE name='2025-2026 Autumn'),(SELECT lecturer_id FROM lecturers WHERE email='chen.yu@example.edu'),1,'C301',35),
-- 2025-2026 Spring
((SELECT course_id FROM courses WHERE course_code='CS201'),(SELECT semester_id FROM semesters WHERE name='2025-2026 Spring'),(SELECT lecturer_id FROM lecturers WHERE email='li.wei@example.edu'),1,'A101',40),
((SELECT course_id FROM courses WHERE course_code='CS310'),(SELECT semester_id FROM semesters WHERE name='2025-2026 Spring'),(SELECT lecturer_id FROM lecturers WHERE email='esi.owusu@example.edu'),1,'A205',30),
((SELECT course_id FROM courses WHERE course_code='IS220'),(SELECT semester_id FROM semesters WHERE name='2025-2026 Spring'),(SELECT lecturer_id FROM lecturers WHERE email='zhang.min@example.edu'),1,'B104',35),
((SELECT course_id FROM courses WHERE course_code='CS101'),(SELECT semester_id FROM semesters WHERE name='2025-2026 Spring'),(SELECT lecturer_id FROM lecturers WHERE email='esi.owusu@example.edu'),1,'A102',40),
((SELECT course_id FROM courses WHERE course_code='SE320'),(SELECT semester_id FROM semesters WHERE name='2025-2026 Spring'),(SELECT lecturer_id FROM lecturers WHERE email='kofi.mensah@example.edu'),1,'C302',30),
-- 2026-2027 Autumn (current)
((SELECT course_id FROM courses WHERE course_code='CS301'),(SELECT semester_id FROM semesters WHERE name='2026-2027 Autumn'),(SELECT lecturer_id FROM lecturers WHERE email='li.wei@example.edu'),1,'A101',40),
((SELECT course_id FROM courses WHERE course_code='CS301'),(SELECT semester_id FROM semesters WHERE name='2026-2027 Autumn'),(SELECT lecturer_id FROM lecturers WHERE email='esi.owusu@example.edu'),2,'A102',40),
((SELECT course_id FROM courses WHERE course_code='SE320'),(SELECT semester_id FROM semesters WHERE name='2026-2027 Autumn'),(SELECT lecturer_id FROM lecturers WHERE email='kofi.mensah@example.edu'),1,'C302',30),
((SELECT course_id FROM courses WHERE course_code='IS330'),(SELECT semester_id FROM semesters WHERE name='2026-2027 Autumn'),(SELECT lecturer_id FROM lecturers WHERE email='zhang.min@example.edu'),1,'B104',35),
((SELECT course_id FROM courses WHERE course_code='SE210'),(SELECT semester_id FROM semesters WHERE name='2026-2027 Autumn'),(SELECT lecturer_id FROM lecturers WHERE email='chen.yu@example.edu'),1,'C301',35);

INSERT INTO enrollments (student_id, section_id, status, coursework_score, exam_score)
SELECT st.student_id, cs.section_id, v.status, v.cw, v.ex
FROM (VALUES
  ROW('S2025021','CS101',1,'2025-2026 Autumn','Completed',35.00,55.00),
  ROW('S2025024','CS101',1,'2025-2026 Autumn','Completed',34.50,55.00),
  ROW('S2025025','CS101',1,'2025-2026 Autumn','Completed',32.00,48.00),
  ROW('S2025029','CS101',1,'2025-2026 Autumn','Completed',30.50,49.00),
  ROW('S2024014','CS101',1,'2025-2026 Autumn','Completed',15.00,25.00),
  ROW('S2025022','CS101',2,'2025-2026 Autumn','Completed',24.00,36.00),
  ROW('S2025023','CS101',2,'2025-2026 Autumn','Completed',22.50,37.00),
  ROW('S2025026','CS101',2,'2025-2026 Autumn','Completed',20.00,30.00),
  ROW('S2025028','CS101',2,'2025-2026 Autumn','Completed',19.50,30.00),
  ROW('S2024015','CS101',2,'2025-2026 Autumn','Completed',35.00,49.00),
  ROW('S2024016','CS101',2,'2025-2026 Autumn','Completed',18.00,40.50),
  ROW('S2025027','MA101',1,'2025-2026 Autumn','Completed',40.00,60.00),
  ROW('S2025021','MA101',1,'2025-2026 Autumn','Completed',33.50,46.00),
  ROW('S2025024','MA101',1,'2025-2026 Autumn','Completed',24.00,35.00),
  ROW('S2025022','MA101',1,'2025-2026 Autumn','Completed',31.50,31.00),
  ROW('S2024019','MA101',1,'2025-2026 Autumn','Completed',28.50,26.50),
  ROW('S2024011','MA101',1,'2025-2026 Autumn','Completed',30.00,30.00),
  ROW('S2024012','MA101',1,'2025-2026 Autumn','Dropped',NULL,NULL),
  ROW('S2025025','MA101',1,'2025-2026 Autumn','Completed',30.50,54.50),
  ROW('S2025029','MA101',1,'2025-2026 Autumn','Completed',38.50,52.50),
  ROW('S2024013','SE210',1,'2025-2026 Autumn','Completed',19.50,47.00),
  ROW('S2024017','SE210',1,'2025-2026 Autumn','Completed',26.50,29.50),
  ROW('S2023004','SE210',1,'2025-2026 Autumn','Completed',31.00,48.50),
  ROW('S2023005','SE210',1,'2025-2026 Autumn','Completed',40.00,39.50),
  ROW('S2023009','SE210',1,'2025-2026 Autumn','Completed',38.00,10.00),
  ROW('S2025026','SE210',1,'2025-2026 Autumn','Completed',27.50,41.50),
  ROW('S2024014','CS101',1,'2025-2026 Spring','Completed',28.00,42.00),
  ROW('S2024020','CS101',1,'2025-2026 Spring','Completed',26.00,51.50),
  ROW('S2024016','CS101',1,'2025-2026 Spring','Completed',28.50,51.50),
  ROW('S2024011','CS201',1,'2025-2026 Spring','Completed',36.50,32.00),
  ROW('S2024012','CS201',1,'2025-2026 Spring','Completed',29.00,41.00),
  ROW('S2024018','CS201',1,'2025-2026 Spring','Completed',28.50,33.50),
  ROW('S2024020','CS201',1,'2025-2026 Spring','Completed',24.50,46.50),
  ROW('S2023001','CS201',1,'2025-2026 Spring','Completed',24.00,36.50),
  ROW('S2023002','CS201',1,'2025-2026 Spring','Completed',35.50,49.00),
  ROW('S2023003','CS201',1,'2025-2026 Spring','Completed',30.00,30.00),
  ROW('S2023007','CS201',1,'2025-2026 Spring','Dropped',NULL,NULL),
  ROW('S2023001','CS310',1,'2025-2026 Spring','Completed',16.50,43.00),
  ROW('S2023002','CS310',1,'2025-2026 Spring','Completed',29.50,51.50),
  ROW('S2023003','CS310',1,'2025-2026 Spring','Completed',36.00,37.50),
  ROW('S2023007','CS310',1,'2025-2026 Spring','Completed',28.50,42.00),
  ROW('S2023010','CS310',1,'2025-2026 Spring','Completed',30.50,46.50),
  ROW('S2024011','CS310',1,'2025-2026 Spring','Completed',39.00,46.50),
  ROW('S2024012','CS310',1,'2025-2026 Spring','Completed',32.00,39.50),
  ROW('S2023006','IS220',1,'2025-2026 Spring','Completed',25.00,35.00),
  ROW('S2024015','IS220',1,'2025-2026 Spring','Completed',25.50,42.50),
  ROW('S2024016','IS220',1,'2025-2026 Spring','Completed',36.50,33.50),
  ROW('S2025023','IS220',1,'2025-2026 Spring','Completed',23.50,44.50),
  ROW('S2025028','IS220',1,'2025-2026 Spring','Completed',40.00,30.50),
  ROW('S2023004','SE320',1,'2025-2026 Spring','Completed',22.50,38.50),
  ROW('S2023005','SE320',1,'2025-2026 Spring','Completed',27.50,35.00),
  ROW('S2023009','SE320',1,'2025-2026 Spring','Completed',32.00,32.00),
  ROW('S2024013','SE320',1,'2025-2026 Spring','Completed',17.50,44.50),
  ROW('S2023001','CS301',1,'2026-2027 Autumn','Registered',28.50,NULL),
  ROW('S2023002','CS301',1,'2026-2027 Autumn','Registered',25.50,NULL),
  ROW('S2023003','CS301',1,'2026-2027 Autumn','Registered',23.00,NULL),
  ROW('S2023007','CS301',1,'2026-2027 Autumn','Registered',NULL,NULL),
  ROW('S2023010','CS301',1,'2026-2027 Autumn','Registered',23.00,NULL),
  ROW('S2024011','CS301',1,'2026-2027 Autumn','Registered',NULL,NULL),
  ROW('S2024012','CS301',2,'2026-2027 Autumn','Registered',NULL,NULL),
  ROW('S2024014','CS301',2,'2026-2027 Autumn','Registered',39.50,NULL),
  ROW('S2024018','CS301',2,'2026-2027 Autumn','Registered',32.50,NULL),
  ROW('S2024020','CS301',2,'2026-2027 Autumn','Dropped',NULL,NULL),
  ROW('S2025021','CS301',2,'2026-2027 Autumn','Registered',NULL,NULL),
  ROW('S2025024','CS301',2,'2026-2027 Autumn','Registered',NULL,NULL),
  ROW('S2024017','SE320',1,'2026-2027 Autumn','Registered',15.00,NULL),
  ROW('S2025022','SE320',1,'2026-2027 Autumn','Registered',NULL,NULL),
  ROW('S2025026','SE320',1,'2026-2027 Autumn','Registered',NULL,NULL),
  ROW('S2025023','SE320',1,'2026-2027 Autumn','Registered',34.50,NULL),
  ROW('S2024015','IS330',1,'2026-2027 Autumn','Registered',38.00,NULL),
  ROW('S2024016','IS330',1,'2026-2027 Autumn','Registered',29.00,NULL),
  ROW('S2025028','IS330',1,'2026-2027 Autumn','Registered',18.00,NULL),
  ROW('S2023006','IS330',1,'2026-2027 Autumn','Registered',31.00,NULL),
  ROW('S2025022','SE210',1,'2026-2027 Autumn','Registered',NULL,NULL),
  ROW('S2025026','SE210',1,'2026-2027 Autumn','Registered',NULL,NULL),
  ROW('S2025021','SE210',1,'2026-2027 Autumn','Registered',NULL,NULL)
) AS v (student_number, course_code, section_no, semester_name, status, cw, ex)
JOIN students        AS st  ON st.student_number = v.student_number
JOIN courses         AS c   ON c.course_code     = v.course_code
JOIN semesters       AS sem ON sem.name          = v.semester_name
JOIN course_sections AS cs  ON cs.course_id = c.course_id
                           AND cs.semester_id = sem.semester_id
                           AND cs.section_number = v.section_no;

-- ---------------------------------------------------------------------
-- Part 3. Views
-- ---------------------------------------------------------------------

CREATE OR REPLACE VIEW v_student_transcript AS
SELECT st.student_id,
       st.student_number,
       CONCAT(st.first_name, ' ', st.last_name) AS student_name,
       sem.name       AS semester,
       sem.start_date AS semester_start,
       c.course_code,
       c.title,
       c.credits,
       cs.section_number,
       l.full_name    AS lecturer,
       e.status,
       e.coursework_score,
       e.exam_score,
       e.coursework_score + e.exam_score AS total_score,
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
JOIN students        AS st  ON st.student_id   = e.student_id
JOIN course_sections AS cs  ON cs.section_id   = e.section_id
JOIN courses         AS c   ON c.course_id     = cs.course_id
JOIN semesters       AS sem ON sem.semester_id = cs.semester_id
JOIN lecturers       AS l   ON l.lecturer_id   = cs.lecturer_id;

CREATE OR REPLACE VIEW v_student_summary AS
SELECT st.student_number,
       CONCAT(st.first_name, ' ', st.last_name) AS student_name,
       d.dept_code,
       COUNT(CASE WHEN e.status = 'Completed' THEN 1 END) AS completed_courses,
       COALESCE(SUM(CASE WHEN e.status = 'Completed'
                          AND e.coursework_score + e.exam_score >= 50
                         THEN c.credits END), 0) AS credits_earned,
       ROUND(SUM(CASE WHEN e.status = 'Completed'
                      THEN (e.coursework_score + e.exam_score) * c.credits END)
             / NULLIF(SUM(CASE WHEN e.status = 'Completed' THEN c.credits END), 0), 2) AS weighted_avg
FROM students AS st
JOIN departments          AS d  ON d.department_id = st.department_id
LEFT JOIN enrollments     AS e  ON e.student_id    = st.student_id
LEFT JOIN course_sections AS cs ON cs.section_id   = e.section_id
LEFT JOIN courses         AS c  ON c.course_id     = cs.course_id
GROUP BY st.student_id, st.student_number, st.first_name, st.last_name, d.dept_code;

CREATE OR REPLACE VIEW v_section_summary AS
SELECT cs.section_id,
       sem.name AS semester,
       c.course_code,
       cs.section_number,
       l.full_name AS lecturer,
       cs.capacity,
       COUNT(CASE WHEN e.status IN ('Registered', 'Completed') THEN 1 END) AS enrolled,
       cs.capacity - COUNT(CASE WHEN e.status IN ('Registered', 'Completed') THEN 1 END) AS seats_left,
       ROUND(AVG(CASE WHEN e.status = 'Completed'
                      THEN e.coursework_score + e.exam_score END), 1) AS avg_total
FROM course_sections AS cs
JOIN courses   AS c   ON c.course_id    = cs.course_id
JOIN semesters AS sem ON sem.semester_id = cs.semester_id
JOIN lecturers AS l   ON l.lecturer_id   = cs.lecturer_id
LEFT JOIN enrollments AS e ON e.section_id = cs.section_id
GROUP BY cs.section_id, sem.name, sem.start_date, c.course_code,
         cs.section_number, l.full_name, cs.capacity;

-- ---------------------------------------------------------------------
-- Part 4. Stored procedure: register_student (transaction, capacity check)
-- ---------------------------------------------------------------------

DROP PROCEDURE IF EXISTS register_student;

DELIMITER $$

CREATE PROCEDURE register_student (
    IN p_student_number VARCHAR(20),
    IN p_course_code    VARCHAR(15),
    IN p_section_number TINYINT,
    IN p_semester_name  VARCHAR(30)
)
BEGIN
    DECLARE v_student_id INT DEFAULT NULL;
    DECLARE v_section_id INT DEFAULT NULL;
    DECLARE v_capacity   INT DEFAULT NULL;
    DECLARE v_enrolled   INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT student_id INTO v_student_id
    FROM students
    WHERE student_number = p_student_number;

    SELECT cs.section_id, cs.capacity INTO v_section_id, v_capacity
    FROM course_sections AS cs
    JOIN courses   AS c   ON c.course_id    = cs.course_id
    JOIN semesters AS sem ON sem.semester_id = cs.semester_id
    WHERE c.course_code = p_course_code
      AND cs.section_number = p_section_number
      AND sem.name = p_semester_name
    FOR UPDATE OF cs;

    IF v_student_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student not found';
    END IF;

    IF v_section_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Section not found';
    END IF;

    SELECT COUNT(*) INTO v_enrolled
    FROM enrollments
    WHERE section_id = v_section_id
      AND status IN ('Registered', 'Completed');

    IF v_enrolled >= v_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Section is full';
    END IF;

    INSERT INTO enrollments (student_id, section_id)
    VALUES (v_student_id, v_section_id);

    COMMIT;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Part 5. Quick verification (read-only). Expected: 7 tables, 3 views,
-- ---------------------------------------------------------------------

SHOW FULL TABLES;

SELECT 'departments' AS table_name, COUNT(*) AS row_count FROM departments
UNION ALL SELECT 'lecturers',       COUNT(*) FROM lecturers
UNION ALL SELECT 'semesters',       COUNT(*) FROM semesters
UNION ALL SELECT 'courses',         COUNT(*) FROM courses
UNION ALL SELECT 'students',        COUNT(*) FROM students
UNION ALL SELECT 'course_sections', COUNT(*) FROM course_sections
UNION ALL SELECT 'enrollments',     COUNT(*) FROM enrollments;
