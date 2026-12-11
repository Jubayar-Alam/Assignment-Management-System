# Recruiter demo script

## Three-minute version

**0:00–0:20 — Problem and stack**  
“This is a role-based assignment workflow built with React, ASP.NET Core, EF Core and PostgreSQL. The API, not the UI, enforces every role and ownership boundary.”

**0:20–0:45 — Roles**  
On a fresh database, log in as Admin and show the pre-seeded users, Class 10-A, Mathematics subject and teacher allocation. Explain that allocations decide which class/subject pairs a teacher may manage.

**0:45–1:15 — Publish**  
Log in as the allocated Teacher. Open the seeded published assignment, “Algebra Practice - Demo”, then optionally create a draft and publish it. Mention that publication writes an audit event; email and signed webhooks are optional integrations.

**1:15–1:40 — Submit**  
Log in as the seeded Student in Class 10-A. Show that the published Algebra Practice assignment appears, submit an answer, and point out the deadline and terminal-state rules.

**1:40–2:05 — Grade**  
Return to Teacher, grade within the maximum, open the submission history endpoint, and show the Student result. Explain that every transition records the actor and UTC time, an unallocated teacher receives 403, and another student cannot access the submission.

**2:05–2:25 — Reporting and audit**  
In Swagger, call `GET /api/dashboard/summary` and `GET /api/audit-events?action=submission.graded`. Point out role-scoped aggregates and secret-free event descriptions.

**2:25–2:40 — Integration output**  
Call `GET /api/integrations/assignments/export?format=xml`. Show the XML content type and explain that JSON remains the normal format.

**2:40–3:00 — Quality boundary**  
Show the green CI workflow, automated test suite and Docker Compose PostgreSQL smoke test. Close with the honest limitations: the unit/API suite uses EF Core InMemory, and full production concurrency, backup/restore and browser end-to-end verification remain separate work.

## Thirty-second version

“This is a React and ASP.NET Core assignment platform with Admin, Teacher and Student workflows. PostgreSQL and EF Core store the data, while JWT claims plus database allocation and ownership checks enforce access in the API. The strongest backend pieces are the audited submission workflow, role-aware reporting, configurable email and outgoing webhook integrations, JSON/XML export, and regression tests for cross-user and cross-class access. The repository includes a Docker Compose quick start and automated checks; its remaining production risks are documented.”

## Before recording screenshots or video

On a fresh database, use the generated local demo passwords printed by the startup script. Capture the login/role view, the seeded Algebra Practice assignment, the Student submission screen, graded feedback, Swagger dashboard JSON, filtered audit events, XML export, and the green CI run. Pin the repository and its README on the GitHub profile.
