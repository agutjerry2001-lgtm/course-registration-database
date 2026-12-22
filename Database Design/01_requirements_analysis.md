# 1. Requirements analysis

*Database Fundamentals & Systems, NUIST. Project: Student Course Registration and Academic Records Database (MySQL 8.0). Authors: Agu Tamakloe Jerry and Allotey Jessica Emmanuella Akushika.*

Requirements state what the system must do (functional requirements) and how well it must do it (non-functional requirements). Writing them first ensures that every table has a reason to exist.

## Scope

**In scope:** departments, lecturers, students, courses, semesters, course sections and enrollments.

**Out of scope:** course prerequisites, timetables and rooms, fee payment, detailed assessment components such as quizzes, and a front-end application.

## Functional requirements

| ID | The system shall... | Database objects |
|---|---|---|
| FR1 | Store student records: number, name, e-mail, admission date and one home department | `students` |
| FR2 | Store departments with a unique code and name | `departments` |
| FR3 | Store lecturers and the one department each belongs to | `lecturers` |
| FR4 | Store courses with a unique code, title, credits and the department that owns them | `courses` |
| FR5 | Store semesters with a name, start date and end date | `semesters` |
| FR6 | Create course sections: a course offered in a semester, taught by a lecturer, in a classroom, with a capacity | `course_sections` |
| FR7 | Register a student in a section with a status (Registered, Dropped, Completed) | `enrollments`, `register_student` |
| FR8 | Record coursework and examination scores and derive the final grade | `enrollments`, `v_student_transcript` |
| FR9 | Retrieve a student transcript, a section class list and grade statistics | three views and queries |

## Non-functional requirements

* **Integrity:** no duplicate registrations, no orphan records, scores within their ranges.
* **Consistency:** a registration and its capacity check succeed or fail together.
* **Performance:** common queries stay fast as data grows (tested in the performance study, `sql/02_performance.sql`).
* **Maintainability:** a clean third normal form schema with documented names.

## Business rules (these become constraints)

1. A student has exactly one home department, and a lecturer has exactly one department.
2. A section is unique for a given course, semester and section number.
3. A student can be registered in a given section only once.
4. Registrations may not exceed the capacity of the section.
5. A student may retake a course in a later semester, which is a new section and therefore a new enrollment row.

Next: [2. Conceptual design](02_conceptual_design.md)
