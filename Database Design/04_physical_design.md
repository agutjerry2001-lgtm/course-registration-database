# 4. Physical design

*Database Fundamentals & Systems, NUIST. Project: Student Course Registration and Academic Records Database (MySQL 8.0). Authors: Agu Tamakloe Jerry and Allotey Jessica Emmanuella Akushika.*

Physical design turns the logical schema into choices that depend on the database system: the storage engine, the character set, the data types, and the keys and indexes.

## Design decisions

| Decision | Choice | Reason |
|---|---|---|
| Storage engine | InnoDB | Supports transactions, foreign keys and row-level locking, which the business rules and `register_student` require |
| Character set | utf8mb4 with utf8mb4_unicode_ci | Stores names in any language, including Chinese characters, and compares text without case sensitivity |
| Primary keys | INT AUTO_INCREMENT surrogate keys | Small and stable keys for joins; natural identifiers are kept as UNIQUE columns |
| Scores | DECIMAL(5,2) | Exact decimal values, so half marks such as 89.50 are stored without rounding error |
| Small numbers | TINYINT for credits and section number; SMALLINT for capacity | The smallest type that fits the permitted range |
| Dates | DATE | Admission date and semester boundaries need no time of day |
| Indexes | Those created by PRIMARY KEY, UNIQUE and FOREIGN KEY constraints; others only after measurement | Every extra index costs storage and slows writes |
| Names | Prefixes `uq_`, `chk_` and `fk_` for constraints, `v_` for views | Error messages identify the rule that was broken |
| Access | Roles, column privileges and restricted views | Least privilege (see `sql/03_security.sql`) |

## Indexing

InnoDB stores the rows of a table in primary key order, so a lookup by key is fast. Each UNIQUE constraint also creates an index, so the student number, course code and other natural keys are searchable without further work. The foreign key on `enrollments.section_id` has its own index, `fk_enrollments_section`, while the foreign key on `student_id` is served by the leftmost column of the unique index on (`student_id`, `section_id`).

No further indexes were added at design time. The performance study (`sql/02_performance.sql`, chart in `docs/performance_index_comparison_chart.png`) shows that extra indexes cost storage and do not help every query, so they were added only after measurement.

## Implementation

The physical design is implemented in `sql/01_create_database.sql` (tables, constraints, views, procedure), `sql/03_security.sql` (roles and privileges) and `sql/02_performance.sql` (indexes and measurements).

Previous: [3. Logical design](03_logical_design.md)
