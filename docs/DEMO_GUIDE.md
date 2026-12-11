# Project demo guide

This guide demonstrates the complete Admin → Teacher → Student workflow using the local Docker Compose environment.

## Before the demo

1. Follow the [quick-start instructions](../README.md#quick-start-recommended).
2. Start from a fresh local database if you need the seeded example records.
3. Use the generated account passwords printed by the startup script or stored in your local, Git-ignored `.env` file.
4. Open the frontend at `http://localhost:8080` and Swagger at `http://localhost:8080/swagger`.

The seeder creates demo accounts only when the database has no users. It does not reset an existing database.

## Three-minute walkthrough

| Time | Step | What to demonstrate |
|---|---|---|
| 0:00–0:20 | Architecture | Introduce React, ASP.NET Core, EF Core, and PostgreSQL. Explain that authorization is enforced by the API. |
| 0:20–0:45 | Admin | Show users, Class 10-A, Mathematics, and the teacher allocation. |
| 0:45–1:15 | Teacher | Open the seeded Algebra Practice assignment. Optionally create a draft and publish it. |
| 1:15–1:40 | Student | Sign in as the seeded student and submit an answer to the published assignment. |
| 1:40–2:05 | Grading | Return to the teacher account, review the submission, and grade it with feedback. |
| 2:05–2:25 | Reporting | Show the role-scoped dashboard and an Admin-only audit-event query in Swagger. |
| 2:25–2:40 | Export | Call `GET /api/integrations/assignments/export?format=xml` and inspect the XML response. |
| 2:40–3:00 | Quality | Show the CI workflow and explain the documented testing and production boundaries. |

## What the workflow demonstrates

- Admins manage academic records and assign teachers to class/subject combinations.
- Teachers can manage work only within their allocations.
- Students can see published work for their own class and access only their own submissions.
- Submission status changes record the actor and UTC timestamp.
- The API applies authorization before returning role-scoped data.
- Optional email and webhook integrations are disabled by default and are not required for the demo.

## Thirty-second project summary

This is a full-stack assignment and submission management platform built with React, ASP.NET Core, Entity Framework Core, and PostgreSQL. It supports Admin, Teacher, and Student workflows, with server-side role and resource authorization, submission history, audit events, reporting, and JSON/XML export. Docker Compose provides a repeatable local environment, and GitHub Actions runs build, test, dependency-audit, and application smoke checks.

## Demo limitations to state accurately

The automated backend suite uses EF Core InMemory for fast application-level tests. CI also exercises selected workflows against a real PostgreSQL service. The project does not claim a full browser-based end-to-end suite, distributed rate limiting, durable notification delivery, production operations, or a penetration test.
