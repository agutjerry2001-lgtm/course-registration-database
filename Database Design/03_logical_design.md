# 3. Logical design and normalization

*Database Fundamentals & Systems, NUIST. Project: Student Course Registration and Academic Records Database (MySQL 8.0). Authors: Agu Tamakloe Jerry and Allotey Jessica Emmanuella Akushika.*

## Relational schema

PK marks a primary key and FK a foreign key.

```
departments     (department_id PK, dept_code, dept_name)
lecturers       (lecturer_id PK, full_name, email, department_id FK -> departments)
students        (student_id PK, student_number, first_name, last_name, email, admission_date,
                 department_id FK -> departments)
courses         (course_id PK, course_code, title, credits, department_id FK -> departments)
semesters       (semester_id PK, name, start_date, end_date)
course_sections (section_id PK, course_id FK -> courses, semester_id FK -> semesters,
                 lecturer_id FK -> lecturers, section_number, classroom, capacity)
enrollments     (enrollment_id PK, student_id FK -> students, section_id FK -> course_sections,
                 status, coursework_score, exam_score)
```

## Data dictionary

Every table has an integer surrogate primary key with `AUTO_INCREMENT`. Natural identifiers (department code, student number, course code, semester name, e-mail addresses) are protected by `UNIQUE` constraints, so they can be searched and cannot be duplicated.

| Table | Columns (data type) | Keys and integrity rules |
|---|---|---|
| `departments` | department_id (INT), dept_code (VARCHAR 10), dept_name (VARCHAR 100) | PK department_id; UNIQUE dept_code; UNIQUE dept_name |
| `lecturers` | lecturer_id (INT), full_name (VARCHAR 100), email (VARCHAR 100), department_id (INT) | PK lecturer_id; UNIQUE email; FK to departments |
| `students` | student_id (INT), student_number (VARCHAR 20), first_name, last_name (VARCHAR 50), email (VARCHAR 100), admission_date (DATE), department_id (INT) | PK student_id; UNIQUE student_number and email; FK to departments |
| `courses` | course_id (INT), course_code (VARCHAR 15), title (VARCHAR 150), credits (TINYINT), department_id (INT) | PK course_id; UNIQUE course_code; CHECK credits 1 to 6; FK to departments |
| `semesters` | semester_id (INT), name (VARCHAR 30), start_date, end_date (DATE) | PK semester_id; UNIQUE name; CHECK end_date later than start_date |
| `course_sections` | section_id (INT), course_id, semester_id, lecturer_id (INT), section_number (TINYINT, default 1), classroom (VARCHAR 30), capacity (SMALLINT, default 40) | PK section_id; UNIQUE (course, semester, section number); CHECK capacity above 0; three FKs |
| `enrollments` | enrollment_id (INT), student_id, section_id (INT), status (VARCHAR 12, default Registered), coursework_score, exam_score (DECIMAL 5,2) | PK enrollment_id; UNIQUE (student, section); CHECK status in the three values; CHECK coursework 0 to 40; CHECK exam 0 to 60; two FKs |

## Normalization

* **First normal form.** All columns hold atomic values, each table has a primary key, and there are no repeating groups; a student name, for example, is split into first and last name.
* **Second normal form.** Every non-key attribute depends on the whole key. In `enrollments` the status and the two scores depend on the pair (student, section), which is protected by a UNIQUE constraint, and in `course_sections` the classroom and capacity depend on the particular section.
* **Third normal form.** No non-key attribute depends on another non-key attribute. A course title and its credits are stored once in `courses` and not repeated in every section; a lecturer's department is stored in `lecturers`; semester dates are stored in `semesters`.

## The letter grade is derived, not stored

The letter grade is a function of the total score (coursework plus examination), not of the key, so storing it in `enrollments` would create a transitive dependency and break third normal form; it could also become inconsistent with the scores. The schema therefore stores only the two scores, and the view `v_student_transcript` derives the total and the grade.

Grade scale: A for 90 or more, B for 80, C for 70, D for 60, E for 50 and F below 50. The grade is NULL while a score is still missing.

## Referential actions

All foreign keys use `ON DELETE RESTRICT` and `ON UPDATE CASCADE`. A department, course, lecturer or student that is still referenced therefore cannot be deleted, which prevents orphan records, while a changed key value is propagated to the child rows.

Previous: [2. Conceptual design](02_conceptual_design.md) | Next: [4. Physical design](04_physical_design.md)
