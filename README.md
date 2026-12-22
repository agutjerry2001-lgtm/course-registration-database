# docs

Design documents and evidence taken from the project.

* `er_diagram.png`: entity-relationship diagram of the seven tables
* `performance_scaling_chart.png`: mean execution time of queries Q1 to Q4 at 10,000, 100,000 and 500,000 enrollment rows
* `performance_index_comparison_chart.png`: Q3 and Q4 before and after the covering index

MySQL Workbench screenshots (in `screenshots/`):

| File | Shows |
|---|---|
| `01_mysql_version_and_create_database.png` | MySQL 8.0.46 and creation of `course_registration_db` |
| `02_tables_created.png` | The seven base tables after the CREATE TABLE statements |
| `03_dml_insert_total_77.png` | DML demo: one enrollment inserted, total 77 |
| `04_dml_delete_total_76.png` | DML demo: enrollment deleted, total back to 76 |
| `05_performance_database_check.png` | Performance database loaded; main database still holds 76 enrollments |
| `06_final_tables_and_views.png` | Final object list: 7 tables and 4 views |
| `07_student_security_tests.png` | Student account `S2025021`: own transcript only, `SELECT * FROM students` denied (Error 1142) |
| `08_lecturer_security_tests.png` | Lecturer account `lecturer_liwei`: score update allowed, status update denied (Error 1143) |
| `09_registrar_security_tests.png` | Registry account `registrar1`: `DROP TABLE students` denied (Error 1142) |
