# Assignment & Submission Management System

[![CI](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/ci.yml/badge.svg)](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/ci.yml)
[![CodeQL](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/codeql.yml/badge.svg)](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/codeql.yml)

A role-based academic assignment platform built with **ASP.NET Core 10, React 19, Entity Framework Core 10 and PostgreSQL**. Administrators manage academic structure and accounts, teachers manage assignments within their allocations, and students submit work and receive feedback.

**Project owner and maintainer:** Md. Jubayar Alam Rafi (`Jubayar-Alam`).

The project demonstrates practical full-stack engineering: JWT authentication, server-side role and resource authorization, relational constraints, audited submission workflows, database migrations, optional integrations, automated tests and a reproducible Docker Compose development environment.

## Features

### Admin
- Manage users, classes, subjects and teacher allocations.
- Review dashboard summaries and audit events.
- Manage supported system settings.
- Export assignment data as JSON or XML.

### Teacher
- Create, update, publish and manage assignments for allocated class/subject pairs.
- Review, grade, return or reject student submissions.
- View submission status history and dashboard metrics.

### Student
- View published assignments available to their class.
- Submit answers and revise returned work.
- View submission status, marks and teacher feedback.

### Workflow and security
- Explicit submission states: `UnderReview`, `Returned`, `Graded` and `Rejected`.
- Validated state transitions prevent grading rejected work or changing terminal states.
- Teacher actions are scoped to class/subject allocations.
- Student access is scoped to class membership and submission ownership.
- Status history and audit events record the actor, role and UTC timestamp.
- JWT bearer authentication, BCrypt password hashing, request validation and database constraints.
- Email and HMAC-signed outgoing webhooks are optional and disabled unless configured.

## Technology stack

| Layer | Technology |
|---|---|
| Frontend | React 19, Vite 8, JavaScript |
| Backend | ASP.NET Core 10 Web API, C# |
| Data access | Entity Framework Core 10 |
| Database | PostgreSQL, Npgsql |
| Authentication | JWT Bearer, BCrypt |
| API documentation | Swagger / OpenAPI |
| Logging and health | Serilog, liveness/readiness health checks |
| Tests | xUnit, WebApplicationFactory, EF Core InMemory |
| Quality and security | GitHub Actions, npm audit, NuGet audit, CodeQL, Dependabot |
| Local runtime | Docker Compose |

## Architecture

~~~text
Browser
  |
  v
Nginx (static React app + /api and /swagger reverse proxy)
  |
  v
ASP.NET Core Web API
  |-- Authentication and authorization
  |-- Assignment and submission workflows
  |-- Audit and notification services
  |
  v
Entity Framework Core
  |
  v
PostgreSQL
~~~

The backend is a modular monolith. The API owns authorization and business rules; the browser is not treated as a security boundary.

## Quick start — Docker Compose

This is the easiest way to run the complete application. You need **Docker Desktop** (or Docker Engine with the Compose v2 plugin); you do not need to install .NET, Node.js or PostgreSQL on your host.

1. Clone the repository:

   ```bash
   git clone https://github.com/Jubayar-Alam/Assignment-Management-System.git
   cd Assignment-Management-System
   ```

2. Create your local environment file:

   **PowerShell**
   ```powershell
   Copy-Item .env.example .env
   ```

   **macOS / Linux**
   ```bash
   cp .env.example .env
   ```

3. Open `.env` and replace the local sample values for `POSTGRES_PASSWORD`, `Jwt__Key` and the three `SeedData__*Password` settings. Use unique values; the sample values are for local development only.

4. Build and start the application:

   ```bash
   docker compose up --build --detach --wait
   ```

5. Open the application:

   - Frontend: http://localhost:8080
   - Swagger UI: http://localhost:8080/swagger
   - Readiness: http://localhost:8080/health/ready
   - Liveness: http://localhost:8080/health/live

The API waits for PostgreSQL, applies EF Core migrations on startup and creates demo users when the database is empty.

### Demo accounts

The local Compose environment creates these accounts on a fresh database:

| Role | Email | Password |
|---|---|---|
| Admin | `admin@school.com` | `SeedData__AdminPassword` from `.env` |
| Teacher | `teacher@school.com` | `SeedData__TeacherPassword` from `.env` |
| Student | `student@school.com` | `SeedData__StudentPassword` from `.env` |

Change these local credentials before using the application. The seeder does not overwrite accounts in a database that already contains users.

### Useful Docker commands

```bash
# Follow application logs
docker compose logs --follow api

# Check service status
docker compose ps

# Stop services but keep database data
docker compose down

# Stop services and permanently delete the local database volume
docker compose down --volumes
```

## Run without Docker

For local development without the full Compose stack, install:

- .NET SDK **10.0.302 or later in the .NET 10 feature band** (see `global.json`; later feature bands are allowed for container builds)
- Node.js **24** and npm
- PostgreSQL **17** (or a compatible supported PostgreSQL release)

Create a PostgreSQL database named `SchoolDb`, then configure the API with .NET User Secrets. From the repository root:

```powershell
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
```

On first use, trust the local HTTPS development certificate when your operating system prompts you. The API listens on `https://localhost:5001` and `http://localhost:5000`; Swagger is available at `https://localhost:5001/swagger`.

In a second terminal:

```bash
cd FrontendWeb
npm ci
npm run dev
```

Open the Vite URL printed in the terminal (normally http://localhost:5173). The Vite development server proxies `/api` and `/health` requests to the API at `https://localhost:5001`.

## Build and test

Run from the repository root:

```bash
dotnet restore AssignmentSubmissionManagementSystem.sln
dotnet build AssignmentSubmissionManagementSystem.sln --configuration Release
dotnet test AssignmentSubmissionManagementSystem.sln --configuration Release

cd FrontendWeb
npm ci
npm run lint
npm run build
npm audit --audit-level=high
```

The API unit/integration-style tests use EF Core InMemory for fast application-level coverage. The GitHub Actions pipeline additionally starts the Docker Compose stack against real PostgreSQL, checks migrations and health, signs in as the seeded administrator, and exercises an authenticated API operation.

## Configuration

- Local .NET development: use **User Secrets** or environment variables. ASP.NET Core does not load `.env` files automatically.
- Docker Compose: copy `.env.example` to `.env`; Compose reads that file for local variable substitution.
- Deployment: use a managed secret store, TLS termination, restricted database networking, backups, monitoring and a production-specific configuration. Do not deploy with the sample development credentials or Development environment.

See [`.env.example`](.env.example), [`SECURITY.md`](SECURITY.md) and the [security audit](docs/SECURITY_AUDIT.md).

## Repository layout

~~~text
.
├── BackendApi/                 # ASP.NET Core API, domain, services and migrations
│   └── Dockerfile
├── BackendApi.Tests/           # xUnit test suite
├── FrontendWeb/                # React/Vite app, Nginx config and Dockerfile
├── docs/                       # Security, demo, interview and SQL documentation
├── .github/workflows/          # CI and CodeQL
├── compose.yaml                # Full local stack
├── .env.example                # Local configuration template
├── AssignmentSubmissionManagementSystem.sln
└── README.md
~~~

## Known limitations

This is a portfolio project, not a claim of production certification. The current automated test suite does not replace a comprehensive PostgreSQL concurrency/transaction test suite, browser end-to-end coverage, penetration testing, production observability, backup/restore drills or an operational incident process. Rate limiting is process-local; notification delivery is best-effort rather than backed by a durable outbox.

For a technical walkthrough, see [the demo script](docs/DEMO_SCRIPT.md), [the interview guide](docs/INTERVIEW_GUIDE.md) and [the security audit](docs/SECURITY_AUDIT.md).

## License and third-party software

This repository does not currently include a project-level `LICENSE` file. No open-source reuse or redistribution permission is granted for the project code by this README. Third-party frameworks, libraries and tools remain the property of their respective authors and are governed by their own licenses.
