# 2. Conceptual design: entity-relationship model

*Database Fundamentals & Systems, NUIST. Project: Student Course Registration and Academic Records Database (MySQL 8.0). Authors: Agu Tamakloe Jerry and Allotey Jessica Emmanuella Akushika.*

Following Chen (1976), the design starts from entities and relationships.

## Entities

There are seven entities: **departments, lecturers, students, courses, semesters, course sections and enrollments**.

## Relationships

* A department has many students, lecturers and courses.
* A course is offered as many sections; each section belongs to one semester and is taught by one lecturer.
* A student and a section are linked by an enrollment. One student takes many sections and one section has many students, so the relationship between students and sections is **many-to-many**. The enrollments table resolves it into two one-to-many relationships.

![Entity-relationship diagram of course_registration_db](../er_diagram.png)

*Figure: Entity-relationship diagram of `course_registration_db`.*

| Parent (one) | Child (many) | Type | Foreign key |
|---|---|---|---|
| departments | students | 1 : N | `students.department_id` |
| departments | lecturers | 1 : N | `lecturers.department_id` |
| departments | courses | 1 : N | `courses.department_id` |
| courses | course_sections | 1 : N | `course_sections.course_id` |
| semesters | course_sections | 1 : N | `course_sections.semester_id` |
| lecturers | course_sections | 1 : N | `course_sections.lecturer_id` |
| students | enrollments | 1 : N | `enrollments.student_id` |
| course_sections | enrollments | 1 : N | `enrollments.section_id` |

## Key design decision

`enrollments` links to `course_sections` and not to `courses`. A student takes a course in a specific semester with a specific lecturer. Linking to the course alone would lose that information and would make it impossible to record a retake properly. In the sample data, student S2024014 failed CS101 in 2025-2026 Autumn, repeated it in 2025-2026 Spring, and is registered for CS301 in 2026-2027 Autumn; each attempt is a separate row.

Previous: [1. Requirements analysis](01_requirements_analysis.md) | Next: [3. Logical design](03_logical_design.md)
