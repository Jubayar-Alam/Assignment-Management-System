# Assignment & Submission Management System

[![CI](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/ci.yml/badge.svg)](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/ci.yml)
[![CodeQL](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/codeql.yml/badge.svg)](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/codeql.yml)

A full-stack, role-based academic assignment platform built with **ASP.NET Core 10, React 19, Entity Framework Core 10 and PostgreSQL 17**.

Administrators manage the academic environment, teachers create and assess assignments within their allocations, and students submit work, revise returned submissions and receive grades and feedback.

**Maintainer:** [Md. Jubayar Alam Rafi](https://github.com/Jubayar-Alam)

> **Project status:** The repository includes a Docker Compose development environment, automated backend/frontend checks, a PostgreSQL-backed CI smoke test and CodeQL analysis. It is a portfolio and learning project—not a production security certification or a hosted public service.

---

## Contents

- [Highlights](#highlights)
- [Roles and permissions](#roles-and-permissions)
- [Submission workflow](#submission-workflow)
- [Technology stack](#technology-stack)
- [Architecture](#architecture)
- [Quick start](#quick-start-recommended)
- [Demo accounts and walkthrough](#demo-accounts-and-walkthrough)
- [Useful Docker commands](#useful-docker-commands)
- [API overview](#api-overview)
- [Security](#security)
- [Run locally without Docker](#run-locally-without-docker)
- [Build, test and quality checks](#build-test-and-quality-checks)
- [Configuration](#configuration)
- [Repository structure](#repository-structure)
- [Known limitations and production considerations](#known-limitations-and-production-considerations)
- [Project documentation](#project-documentation)
- [License](#license)

## Highlights

- Three role-specific experiences: **Admin, Teacher and Student**.
- JWT authentication with role-aware authorization enforced by the API.
- Academic management for users, classes, subjects and teacher allocations.
- Assignment creation, editing, publishing, filtering, sorting and pagination.
- Student submissions, resubmissions, grading, feedback and review outcomes.
- Explicit submission status history and audit events.
- Role-scoped dashboards and assignment exports in JSON or XML.
- Optional SMTP email notifications and HMAC-SHA256-signed outgoing webhooks.
- PostgreSQL persistence, Entity Framework Core migrations and health checks.
- Docker Compose setup for the complete frontend, API and database stack.
- Automated backend tests, frontend lint/build, dependency audits, Docker smoke tests and CodeQL analysis.

## Roles and permissions

Authorization is checked on the server. Hiding a button in the frontend is not treated as a security control.

| Capability | Admin | Teacher | Student |
|---|:---:|:---:|:---:|
| View dashboard summary | Yes | Allocated data | Own data |
| Manage users | Yes | — | — |
| Manage classes and subjects | Yes | View | View |
| Manage teacher allocations | Yes | — | — |
| Create and manage assignments | Yes | Allocated classes/subjects | — |
| View published class assignments | Yes | Allocated assignments | Own class |
| Submit and revise work | — | — | Own submissions |
| Review and grade submissions | Yes | Allocated assignments | — |
| View submission history | Yes | Allocated assignments | — |
| View audit events | Yes | — | — |
| Export assignments | Yes | Allocated assignments | Published assignments available to own class |

### Admin

- Create, update and delete user accounts.
- Assign roles and place students in classes.
- Manage classes, subjects and teacher allocations.
- Review platform-wide dashboard metrics and audit events.
- Update supported system settings and export assignment data.

### Teacher

- Work only with class/subject combinations assigned by an administrator.
- Create, edit, publish and delete assignments within those allocations.
- Review submissions, return work for revision, reject work or grade eligible submissions.
- View submission status history and teacher-scoped dashboard metrics.

### Student

- See published assignments available to their class.
- Submit answers and revise work after it has been returned.
- View personal submission status, marks and teacher feedback.
- Access only their own submission records.

## Submission workflow

A submission uses four explicit statuses:

| Status | Meaning |
|---|---|
| **UnderReview** | Submitted and awaiting teacher review. |
| **Returned** | Sent back to the student for revision. |
| **Graded** | Assessed with marks and feedback. |
| **Rejected** | Rejected by a teacher or administrator. |

The normal review path is:

~~~text
Student submits
      |
      v
  UnderReview
   /   |    \
  /    |     \
 v     v      v
Returned Graded Rejected
   |
   | Student revises and resubmits
   v
UnderReview
~~~

Only work in UnderReview can be graded, returned or rejected. Returned work can be revised and resubmitted. Graded and rejected submissions cannot be changed through the normal submission workflow. Marks cannot exceed the assignment's maximum marks.

Each status transition records the previous status, new status, acting user/role and UTC timestamp. The API also writes audit events for important operations.

## Technology stack

| Area | Technology |
|---|---|
| Frontend | React 19, JavaScript, Vite 8 |
| Backend | ASP.NET Core 10 Web API, C# |
| Data access | Entity Framework Core 10 |
| Database | PostgreSQL 17, Npgsql |
| Authentication | JWT Bearer authentication, BCrypt password hashing |
| API documentation | Swagger / OpenAPI |
| Logging | Serilog |
| Health checks | ASP.NET Core health checks |
| Backend tests | xUnit, WebApplicationFactory, EF Core InMemory |
| Frontend quality | Oxlint, Vite production build |
| Dependency checks | npm audit, NuGet vulnerability audit, Dependabot |
| Static security analysis | GitHub CodeQL |
| Local environment | Docker Compose, Nginx |

The repository pins the .NET SDK in global.json and uses the Node.js 24 runtime in CI.

## Architecture

The application is a modular monolith. The API owns business rules, authentication and authorization; the frontend is a client, not a trusted security boundary.

~~~mermaid
flowchart TD
    U[Browser / User] --> N[Nginx]
    N -->|React assets| F[React 19 + Vite build]
    N -->|/api and /swagger| A[ASP.NET Core 10 API]
    A --> AUTH[JWT Authentication and Authorization]
    A --> SVC[Assignment, Submission, Audit and Notification Services]
    AUTH --> SVC
    SVC --> EF[Entity Framework Core 10]
    EF --> DB[(PostgreSQL 17)]
    SVC -. optional .-> SMTP[SMTP Email]
    SVC -. optional signed events .-> WH[Webhook Receiver]
~~~

### Important design decisions

- The API checks roles, teacher allocations, student class membership and submission ownership against persisted data.
- Teachers cannot manage assignments outside their allocated class/subject pairs.
- Students cannot view drafts or another student's submissions.
- Passwords are stored as hashes rather than plaintext.
- JWTs include a token-version claim; changing a user's password or role revokes existing tokens.
- Database migrations are applied at startup in the Docker Compose development environment.
- Demo data is inserted only when the database has no users; the seeder does not reset an existing installation.

## Quick start (recommended)

Run the complete application locally with Docker Compose. This is the easiest way to try the project.

### Prerequisites

- **Windows:** Docker Desktop with Docker Compose v2.
- **macOS:** Docker Desktop with Docker Compose v2.
- **Linux:** Docker Engine and the Docker Compose v2 plugin.
- OpenSSL is needed by the macOS/Linux startup script when it has to generate new secrets.
- Git to clone the repository.

You do **not** need to install .NET, Node.js or PostgreSQL on your computer for the Docker setup.

### 1. Clone the repository

~~~bash
git clone https://github.com/Jubayar-Alam/Assignment-Management-System.git
cd Assignment-Management-System
~~~

### 2. Start the application

Start Docker Desktop / Docker Engine first, then run the matching script from the repository root.

**Windows PowerShell**

~~~powershell
powershell -ExecutionPolicy Bypass -File ./scripts/start.ps1
~~~

**macOS / Linux**

~~~bash
bash ./scripts/start.sh
~~~

The startup script:

1. Checks that Docker and Docker Compose v2 are available.
2. Creates .env from .env.example if it does not already exist.
3. Replaces known sample secrets with cryptographically random local values while preserving custom values.
4. Builds the API and frontend containers.
5. Starts PostgreSQL and waits for its health check.
6. Starts the API, applies EF Core migrations and seeds demo data on a fresh database.
7. Starts the frontend and waits for the services to become healthy.
8. Prints the local demo account passwords if it generated them.

Your .env file contains local secrets and is ignored by Git. Keep it private; never commit or share it.

### 3. Open the application

| Service | Local address |
|---|---|
| Frontend | [http://localhost:8080](http://localhost:8080) |
| Swagger UI | [http://localhost:8080/swagger](http://localhost:8080/swagger) |
| API liveness | [http://localhost:8080/health/live](http://localhost:8080/health/live) |
| API readiness (includes database) | [http://localhost:8080/health/ready](http://localhost:8080/health/ready) |

Swagger is enabled in the Docker Compose Development environment. It is not enabled by the API's normal non-development configuration.

## Demo accounts and walkthrough

On a **fresh database**, the seeder creates the following sample academic environment:

| Record | Seeded value |
|---|---|
| Admin email | admin@school.com |
| Teacher email | teacher@school.com |
| Student email | student@school.com |
| Class | Class 10, Section A |
| Subject | Mathematics (MATH-101) |
| Teacher allocation | Demo teacher → Mathematics → Class 10-A |
| Published assignment | Algebra Practice - Demo |
| Maximum marks | 20 |
| Due date | Seven days after seeding |

The passwords are **not fixed demo passwords**. The startup script generates random passwords from the template values, prints them in the terminal and stores them in your local .env file. If you already had custom values in .env, the script preserves them. Check that file if the script says existing credentials were preserved.

### Try the complete workflow

1. **Admin:** sign in and inspect the users, Class 10-A, Mathematics and teacher allocation.
2. **Teacher:** sign in and open the published Algebra Practice assignment.
3. **Student:** sign in and submit an answer to the assignment.
4. **Teacher:** return to the teacher account, review the submission and grade it.
5. **Student:** sign in again and verify the marks and feedback.
6. **Swagger:** inspect the API endpoints and try the dashboard, submission history and export endpoints.

For a timed presentation, use the [three-minute recruiter demo script](docs/DEMO_SCRIPT.md).

### Existing database versus fresh demo

The seeder runs only when the database contains no users. It does not overwrite existing users or academic records.

If you previously ran an older version and want to recreate the sample database, first understand that the following command permanently deletes the local PostgreSQL volume and all data stored in it:

~~~bash
docker compose down --volumes
~~~

Only run it if you are happy to lose that local database. Then run the startup script again.

## Useful Docker commands

Run these commands from the repository root.

~~~bash
# Show running containers and health
docker compose ps

# Follow API logs
docker compose logs --follow api

# Follow frontend logs
docker compose logs --follow frontend

# Follow database logs
docker compose logs --follow db

# Stop the stack but preserve the database volume
docker compose down

# Start the existing stack without rebuilding images
docker compose up --detach --wait

# Rebuild and start after code changes
docker compose up --build --detach --wait
~~~

To remove the database and all other Compose volumes, use docker compose down --volumes. This is destructive; it is not a normal stop command.

## API overview

The full request/response schemas, parameters and bearer-authentication controls are available in Swagger at /swagger while the API is running in Development mode.

| Method | Endpoint | Access / purpose |
|---|---|---|
| POST | /api/auth/login | Public login; returns a JWT and role. |
| GET | /api/users | Admin: list users. |
| POST | /api/users | Admin: create a user. |
| PUT | /api/users/{id} | Admin: update a user. |
| PUT | /api/users/{id}/reset-password | Admin: reset a password and revoke existing sessions. |
| DELETE | /api/users/{id} | Admin: delete a user. |
| GET, POST, PUT, DELETE | /api/classes | Authenticated read; Admin manages classes. |
| GET, POST, PUT, DELETE | /api/subjects | Authenticated read; Admin manages subjects. |
| GET, POST, DELETE | /api/allocations | Admin: manage teacher/class/subject allocations. |
| GET, POST, PUT, DELETE | /api/assignments | Authenticated, role-scoped assignment access and management. |
| GET | /api/assignments/{id}/submissions | Teacher/Admin: submissions for a manageable assignment. |
| POST | /api/submissions | Student: submit or revise work. |
| GET | /api/submissions/my | Student: own submissions and results. |
| GET | /api/submissions | Teacher/Admin: authorized submission list. |
| PUT | /api/submissions/{id}/grade | Teacher/Admin: grade eligible work. |
| PUT, PATCH | /api/submissions/{id}/status | Teacher/Admin: return or reject work under review. |
| GET | /api/submissions/{id}/history | Teacher/Admin: status history for a manageable submission. |
| GET | /api/dashboard/summary | Authenticated: role-specific dashboard metrics. |
| GET | /api/audit-events | Admin: filter and review audit events. |
| GET | /api/integrations/assignments/export?format=json | Authenticated, role-scoped JSON export. |
| GET | /api/integrations/assignments/export?format=xml | Authenticated, role-scoped XML export. |
| GET, POST | /api/settings | Authenticated read; Admin updates settings. |

The table is a quick orientation, not a replacement for Swagger. Query parameters, validation rules and response DTOs are documented in the API controllers/OpenAPI output.

## Security

The project includes application-level safeguards such as:

- JWT bearer validation for signature, issuer, audience and expiry.
- Token-version checks so password/role changes invalidate existing sessions.
- BCrypt password hashing and input validation.
- Role checks plus resource-level checks for teacher allocations, student class membership and submission ownership.
- Login rate limiting: five requests per minute per client IP in the current process.
- Audit records and submission status history with actor and UTC timestamp.
- Security response headers, HTTPS redirection and HSTS outside Development.
- Webhook configuration validation, HTTPS requirement outside Development/Testing, HMAC-SHA256 request signatures and a small retry policy.
- Dependency vulnerability checks through NuGet and npm audit, plus CodeQL analysis.

### Optional integrations

Email and outgoing webhooks are disabled by default.

To enable SMTP email, configure the Email__* values in the environment or secret store. To enable outgoing webhooks, configure Webhook__Enabled, Webhook__Url and a random Webhook__Secret of at least 32 bytes. The receiver can verify the X-Webhook-Signature header using HMAC-SHA256.

Notification delivery is best-effort. The current implementation does not use a durable outbox or guarantee delivery during process/database/network failures.

See [SECURITY.md](SECURITY.md) and [the security audit](docs/SECURITY_AUDIT.md) for reporting guidance and the documented security boundary.

## Run locally without Docker

Use this route if you want to work directly on the API and frontend.

### Requirements

- .NET SDK **10.0.302** (the repository's global.json allows later feature bands).
- Node.js **24** and npm.
- PostgreSQL **17** (or a compatible supported PostgreSQL release).

### 1. Configure PostgreSQL and API secrets

Create a PostgreSQL database named SchoolDb. From the repository root, configure local User Secrets:

~~~powershell
dotnet tool restore
dotnet restore AssignmentSubmissionManagementSystem.sln

dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Host=localhost;Port=5432;Database=SchoolDb;Username=postgres;Password=YOUR_POSTGRES_PASSWORD" --project BackendApi
dotnet user-secrets set "Jwt:Key" "REPLACE_WITH_A_RANDOM_SECRET_OF_AT_LEAST_32_BYTES" --project BackendApi
dotnet user-secrets set "Database:MigrateOnStartup" "true" --project BackendApi
dotnet user-secrets set "SeedData:Enabled" "true" --project BackendApi

dotnet user-secrets set "SeedData:AdminPassword" "YOUR_STRONG_ADMIN_PASSWORD" --project BackendApi
dotnet user-secrets set "SeedData:TeacherPassword" "YOUR_STRONG_TEACHER_PASSWORD" --project BackendApi
dotnet user-secrets set "SeedData:StudentPassword" "YOUR_STRONG_STUDENT_PASSWORD" --project BackendApi

dotnet dev-certs https --trust
dotnet run --project BackendApi --launch-profile https
~~~

Use separate, strong passwords of at least 12 characters for the three demo accounts. Do not use the placeholder JWT key or sample database password. ASP.NET Core does not load .env files automatically; use User Secrets or environment variables for direct .NET development.

The API's HTTPS development URL is https://localhost:5001; Swagger is available at https://localhost:5001/swagger.

### 2. Start the frontend

In a second terminal:

~~~bash
cd FrontendWeb
npm ci
npm run dev
~~~

Open the Vite URL printed in the terminal (normally http://localhost:5173). The Vite development server proxies /api and /health to the local API at https://localhost:5001.

If you change the API URL or frontend origin, update the Vite proxy and the API's Cors:AllowedOrigins configuration accordingly.

## Build, test and quality checks

Run the backend checks from the repository root:

~~~bash
dotnet restore AssignmentSubmissionManagementSystem.sln
dotnet build AssignmentSubmissionManagementSystem.sln --no-restore --configuration Release
dotnet test AssignmentSubmissionManagementSystem.sln --no-build --no-restore --configuration Release
dotnet list BackendApi/BackendApi.csproj package --vulnerable --include-transitive
~~~

Run frontend checks:

~~~bash
cd FrontendWeb
npm ci
npm run lint
npm run build
npm audit --audit-level=high
~~~

### Continuous integration

GitHub Actions runs on pushes to main and pull requests:

- **Backend job:** restore, Release build, xUnit test suite and NuGet vulnerability audit.
- **Frontend job:** locked npm install, Oxlint, production build and npm audit.
- **Container job:** validate the Bash and PowerShell startup scripts, validate Compose configuration, build all images, start PostgreSQL/API/frontend, check health and Swagger, sign in as the demo Admin, and exercise the Teacher → Student submit → Teacher grade → Student result workflow. It also checks a Student is denied access to the teacher/admin submissions list.
- **CodeQL:** analyzes the C# and JavaScript/TypeScript code on pushes, pull requests and a weekly schedule.

The backend unit/API tests use EF Core InMemory for fast application-level coverage. The Docker CI job adds a separate smoke test against the real PostgreSQL-backed Compose stack. These checks are useful regression protection, but do not replace browser automation, concurrency testing or a professional security assessment.

## Configuration

| Setting | Purpose |
|---|---|
| POSTGRES_PASSWORD | Local PostgreSQL password for Docker Compose. |
| Jwt__Key | JWT signing secret; at least 32 bytes of unpredictable data. |
| Jwt__Issuer, Jwt__Audience | JWT issuer and audience validation. |
| SeedData__AdminPassword | Password for the fresh-database demo Admin. |
| SeedData__TeacherPassword | Password for the fresh-database demo Teacher. |
| SeedData__StudentPassword | Password for the fresh-database demo Student. |
| Email__Enabled and Email__* | Optional SMTP notification configuration. |
| Webhook__Enabled and Webhook__* | Optional signed outgoing webhook configuration. |
| VITE_API_BASE_URL | Optional API URL for a separately hosted frontend. |

- **Docker Compose:** copy .env.example to .env; Compose reads it for variable substitution. The startup scripts do this automatically.
- **Direct .NET development:** use .NET User Secrets or environment variables. .env is not automatically loaded by ASP.NET Core.
- **Deployment:** use a managed secret store, TLS termination, restricted database networking, backups, monitoring and production-specific settings. Never deploy with the local demo credentials or the Development environment.

See [.env.example](.env.example) for the complete local template.

## Repository structure

~~~text
.
├── BackendApi/
│   ├── Controllers/             # REST API endpoints
│   ├── Data/                    # EF Core context, migrations and demo seeder
│   ├── Models/                  # Domain entities
│   ├── Security/                # Role and input security helpers
│   ├── Services/                # Access control, audit, email and webhook services
│   └── Dockerfile
├── BackendApi.Tests/            # xUnit tests
├── FrontendWeb/
│   ├── src/                     # React application
│   ├── Dockerfile
│   └── nginx.conf
├── docs/                        # Demo, interview, SQL and security documentation
├── scripts/                     # Windows and macOS/Linux startup scripts
├── .github/
│   ├── workflows/               # CI and CodeQL
│   └── dependabot.yml
├── compose.yaml                 # PostgreSQL + API + frontend
├── .env.example                 # Local environment template
├── global.json                  # .NET SDK selection
└── AssignmentSubmissionManagementSystem.sln
~~~

## Known limitations and production considerations

This repository is a portfolio project and should be evaluated with its documented boundaries in mind.

- The automated backend suite is not a comprehensive PostgreSQL concurrency or transaction test suite.
- The Docker CI workflow verifies key real-PostgreSQL paths, but the project does not currently include a full browser-based end-to-end suite.
- Login rate limiting is process-local; a multi-instance deployment needs a distributed rate-limiting strategy.
- Email and webhook notifications are best-effort; there is no durable outbox, dead-letter queue or guaranteed retry pipeline.
- Production observability, centralized log/metric collection, backup/restore drills, incident response and penetration testing are deployment responsibilities.
- A successful CI or CodeQL run is not a guarantee that the application has no security defects.

These limitations are documented deliberately rather than hidden. See [the portfolio review](docs/PORTFOLIO_REVIEW.md), [security audit](docs/SECURITY_AUDIT.md) and [recruiter demo script](docs/DEMO_SCRIPT.md).

## Project documentation

- [Recruiter demo script](docs/DEMO_SCRIPT.md)
- [Interview guide](docs/INTERVIEW_GUIDE.md)
- [Portfolio review](docs/PORTFOLIO_REVIEW.md)
- [Security audit](docs/SECURITY_AUDIT.md)
- [SQL interview guide](docs/SQL_INTERVIEW_GUIDE.md)
- [SQL practice script](docs/MSSQL_PRACTICE.sql)
- [Change explanations](docs/CHANGES_EXPLAINED.md)
- [Security policy](SECURITY.md)

## License

This repository does not currently include a project-level LICENSE file. This README does not grant permission to reuse, modify or redistribute the project code. Third-party frameworks, libraries and tools remain subject to their respective licenses.
