# Student Course Registration and Academic Records Database (MySQL)

Course project for **Database Fundamentals & Systems**, Nanjing University of Information Science and Technology (NUIST). Tutor: Ling Tan (谈玲).

**Authors**

| Name | Student ID |
|---|---|
| Agu Tamakloe Jerry | 202453083006 |
| Allotey Jessica Emmanuella Akushika | 202453083008 |

The project designs and implements a relational database for course registration and academic records: requirements analysis, conceptual (ER) design, logical design and normalization, physical design, and a MySQL implementation with constraints, views, a transactional stored procedure, role-based security, backup, and a performance study with indexes. The full write-up is in the course report.

## Repository contents

```
.
├── README.md
├── sql/
│   ├── 01_create_database.sql            Schema, sample data, views, stored procedure
│   ├── 02_performance.sql                Performance experiment (separate database)
│   ├── 03_security.sql                   Roles, grants, demo accounts, register_me
│   ├── 04_student_security_testing.sql   Access tests, run as the student account
│   ├── 05_lecturer_security_testing.sql  Access tests, run as the lecturer account
│   ├── 06_registrar_security_testing.sql Access tests, run as the registry account
│   ├── testing.sql                       Integrity and procedure tests
│   └── queries.sql                       Demonstration queries (joins, aggregates, subqueries)
├── database/
│   └── course_registration_db.sql        Full dump (tables, data, views, procedures)
└── docs/                                 ER diagram, performance charts, Workbench screenshots
```

## Requirements

* MySQL **8.0** (the scripts use CHECK constraints, roles, `VALUES ROW(...)` table constructors and `FOR UPDATE OF`, so MySQL 5.7 and MariaDB are not supported).
* An administrative account such as `root`.
* MySQL Workbench or the `mysql` command-line client.

## Quick start: import the finished database

```bash
mysql -u root -p < database/course_registration_db.sql
```

This creates `course_registration_db` with all tables, data, views and procedures. Users and roles are not part of a dump; create them with `sql/03_security.sql`.

## Build from the scripts

Run the scripts in this order, as an administrative account:

| Step | Script | What it does |
|---|---|---|
| 1 | `sql/01_create_database.sql` | Drops and recreates `course_registration_db`, then creates 7 tables, 3 views and the procedure `register_student`, and loads the sample data (76 enrollments). |
| 2 | `sql/03_security.sql` | Creates the roles `registry_staff`, `lecturer_role`, `student_role`, the view `v_my_transcript`, the procedure `register_me` and three demo accounts. |
| 3 | `sql/queries.sql` | Optional. Read-only demonstration queries and two self-cleaning demos. |
| 4 | `sql/testing.sql` | Optional. Deliberately failing statements that prove each constraint works; run one statement at a time. |
| 5 | `sql/02_performance.sql` | Optional. Creates a separate database `course_registration_perf` and measures query times at three data sizes. Run block by block, as explained in the file header. |

> **Warning:** `01_create_database.sql` starts with `DROP DATABASE IF EXISTS course_registration_db`. Do not run it on a database whose data you want to keep.

## Security tests

After `03_security.sql`, open a **separate connection** for each account and run the matching script:

| Script | Account | Password (demo only) |
|---|---|---|
| `04_student_security_testing.sql` | `S2025021` | `Stu#2026_ChangeMe3` |
| `05_lecturer_security_testing.sql` | `lecturer_liwei` | `Lec#2026_ChangeMe2` |
| `06_registrar_security_testing.sql` | `registrar1` | `Reg#2026_ChangeMe1` |

The expected result of every statement is written in the comment above it (for example Error 1142 for a denied SELECT, Error 1143 for a denied column update). The passwords are placeholders for the course demo and must never be reused anywhere real.

## Design summary

* **Tables:** `departments`, `lecturers`, `students`, `courses`, `semesters`, `course_sections`, `enrollments` (third normal form).
* **Integrity:** primary keys, unique keys, foreign keys with `ON DELETE RESTRICT`, and CHECK constraints (credits 1 to 6, coursework 0 to 40, exam 0 to 60, valid status, semester dates, positive capacity).
* **Views:** `v_student_transcript`, `v_student_summary`, `v_section_summary` (plus `v_my_transcript` from the security script).
* **Procedure:** `register_student` runs in a transaction, locks the section row, checks capacity and rolls back on any error.
* **Security:** least-privilege roles, column-level `UPDATE` for lecturers, students limited to their own rows, password expiry and failed-login lockout.

## Backup

```bash
mysqldump --routines --single-transaction -u root -p course_registration_db > course_registration_db.sql
```
