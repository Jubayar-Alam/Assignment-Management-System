# Assignment & Submission Management System

[![CI](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/ci.yml/badge.svg)](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/ci.yml)
[![CodeQL](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/codeql.yml/badge.svg)](https://github.com/Jubayar-Alam/Assignment-Management-System/actions/workflows/codeql.yml)

A role-based academic assignment platform built with ASP.NET Core 10, Entity Framework Core and PostgreSQL. Administrators manage academic structure and accounts, teachers work within assigned class/subject scopes, and students see and submit work for their own class.

The project focuses on backend engineering: explicit authorization, relational constraints, audit history, secure configuration, integration boundaries and automated tests.

## At a glance

| Area | Implementation |
|---|---|
| API | ASP.NET Core 10 Web API |
| Language | C# / .NET 10 |
| Persistence | EF Core 10, PostgreSQL, Npgsql |
| Authentication | JWT bearer tokens, BCrypt password hashing |
| Frontend | React 19, Vite 8 |
| Tests | xUnit, WebApplicationFactory, EF Core InMemory |
| API documentation | Swagger / OpenAPI |
| Observability | Serilog, liveness and readiness health checks |
| Automation | GitHub Actions, Dependabot, CodeQL |

## Product capabilities

### Admin
- Manage users, classes, subjects and teacher allocations.
- Configure supported system settings.
- Review dashboards, audit events and assignment data.
- Export assignments as JSON or XML.

### Teacher
- Create and manage assignments only for allocated class/subject pairs.
- Review, grade, return or reject submissions within that allocation.
- Inspect submission status history and relevant dashboard metrics.

### Student
- View published assignments available to their class.
- Submit and revise work while it is eligible for review.
- View their own submissions and grading outcomes.

### Workflow and accountability
- Submission states: `UnderReview`, `Returned`, `Graded` and `Rejected`.
- Status changes are recorded with actor, role and UTC timestamp.
- Application actions are recorded separately in audit events.
- Email and signed outgoing webhooks are optional integrations and disabled by default.

## Architecture

~~~text
React 19 / Vite
      |
      | HTTPS + JSON + JWT
      v
ASP.NET Core controllers
      |
      +---- Access-control service
      +---- Audit service
      +---- Notification / integration services
      |
      v
Entity Framework Core
      |
      v
PostgreSQL
~~~

The solution intentionally remains a modular monolith. It avoids introducing microservices, CQRS, a generic repository layer or a message broker without a concrete operational need.

## Repository layout

~~~text
.
├── BackendApi/             # API, controllers, domain models, services and migrations
├── BackendApi.Tests/       # Automated API and service tests
├── FrontendWeb/            # React application
├── docs/                   # Security, design, demo and interview documentation
├── .github/workflows/      # CI and CodeQL
├── .env.example            # Configuration reference; not auto-loaded by ASP.NET Core
├── AssignmentSubmissionManagementSystem.sln
├── global.json
└── README.md
~~~

## Run locally

### Prerequisites
- Git
- .NET SDK **10.0.302** (see `global.json`)
- Node.js **24**
- PostgreSQL

Create an empty PostgreSQL database named `SchoolDb`. Then clone the repository:

~~~bash
git clone https://github.com/Jubayar-Alam/Assignment-Management-System.git
cd Assignment-Management-System
dotnet tool restore
~~~

ASP.NET Core does not load `.env` files automatically. Use .NET User Secrets for local-only values.

### Configure the API

From the repository root:

~~~powershell
cd BackendApi
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Host=localhost;Port=5432;Database=SchoolDb;Username=postgres;Password=YOUR_POSTGRES_PASSWORD"
dotnet user-secrets set "Jwt:Key" "REPLACE_WITH_AT_LEAST_32_RANDOM_BYTES"
dotnet user-secrets set "SeedData:Enabled" "true"
dotnet user-secrets set "SeedData:AdminPassword" "LocalAdmin!ChangeMe2026"
dotnet user-secrets set "SeedData:TeacherPassword" "LocalTeacher!ChangeMe2026"
dotnet user-secrets set "SeedData:StudentPassword" "LocalStudent!ChangeMe2026"
dotnet ef database update
dotnet run --launch-profile https
~~~

Use a unique, randomly generated JWT key and strong, disposable demo passwords. Do not use sample values in a deployed environment. Demo seeding is opt-in and only runs when the Users table is empty.

The API launch profile uses the HTTPS port configured in `BackendApi/Properties/launchSettings.json`. Swagger is available in Development at `/swagger`; readiness and liveness probes are `/health/ready` and `/health/live`.

### Run the frontend

In a second terminal, from the repository root:

~~~bash
cd FrontendWeb
npm ci
npm run dev
~~~

Open the local Vite URL printed in the terminal (normally `http://localhost:5173`). The development server proxies `/api` requests to the API.

## Configuration reference

Use User Secrets locally and environment variables or a managed secret store in deployment. Nested configuration keys map to environment variables with double underscores, for example `Jwt__Key`.

| Setting | Required | Purpose |
|---|---:|---|
| `ConnectionStrings:DefaultConnection` | Yes outside tests | PostgreSQL connection |
| `Jwt:Key` | Yes | At least 32 bytes of unpredictable signing-key material |
| `Jwt:Issuer`, `Jwt:Audience` | Yes | Token validation |
| `Cors:AllowedOrigins:0` | Yes | Trusted browser origin; add indexed entries for additional origins |
| `Database:MigrateOnStartup` | No; default false | Opt-in EF migration at startup |
| `SeedData:Enabled` | No; default false | Opt-in local demo account creation |
| `Email:Enabled` | No; default false | Enables configured SMTP delivery |
| `Webhook:Enabled` | No; default false | Enables configured HMAC-signed outgoing events |

See [`.env.example`](.env.example) for the complete variable list. It contains placeholders only and is a reference, not a secret store.

## API overview

| Area | Routes |
|---|---|
| Authentication | `POST /api/auth/login` |
| Assignments | `GET/POST /api/assignments`, `PUT/DELETE /api/assignments/{id}` |
| Submissions | `GET/POST /api/submissions`, `GET /api/submissions/my`, grading, status and history routes |
| Administration | `/api/users`, `/api/classes`, `/api/subjects`, `/api/allocations`, `/api/settings` |
| Reporting | `/api/dashboard/summary`, `/api/audit-events` |
| Integration | `/api/integrations/assignments/export?format=json` or `xml` |
| Health | `/health/live`, `/health/ready` |

Swagger provides detailed request and response schemas. Authenticated routes use the HTTP Bearer JWT scheme.

## Verify the project

From the repository root:

~~~bash
dotnet restore AssignmentSubmissionManagementSystem.sln
dotnet build AssignmentSubmissionManagementSystem.sln --configuration Release
dotnet test AssignmentSubmissionManagementSystem.sln --configuration Release

cd FrontendWeb
npm ci
npm run lint
npm run build
npm audit --audit-level=high
~~~

The existing API test suite uses EF Core InMemory. It covers application behavior but does **not** prove PostgreSQL migrations, provider-specific SQL translation, transaction semantics or production query performance. A PostgreSQL-backed integration-test suite is a worthwhile next engineering step.

## Security and operational boundaries

- JWT signature, issuer, audience and expiry are validated; weak/missing signing-key configuration prevents startup.
- Passwords are BCrypt hashes; demo seeding is disabled by default.
- Teacher authorization is scoped to class/subject allocations; student access is scoped to class and ownership.
- Database constraints back up important uniqueness and value rules.
- SMTP and outgoing webhooks are opt-in. Webhooks use HMAC-SHA256 signatures.
- Rate limiting is in-process; multi-instance deployments need a shared gateway or distributed limiter.
- Notifications are best effort; there is no durable outbox/retry queue.
- Browser authentication currently uses session storage, not an HttpOnly cookie/CSRF architecture.
- Production deployment still needs TLS, secret management, backups, restricted database networking, monitoring and restore drills.

Read [`SECURITY.md`](SECURITY.md) and the [security audit](docs/SECURITY_AUDIT.md) before deploying. Any credential that entered Git history must be rotated; deleting a file or rewriting history does not replace rotation.

## Further documentation

- [Security audit and hardening report](docs/SECURITY_AUDIT.md)
- [Changes explained](docs/CHANGES_EXPLAINED.md)
- [Three-minute demo script](docs/DEMO_SCRIPT.md)
- [Interview guide](docs/INTERVIEW_GUIDE.md)
- [Portfolio review](docs/PORTFOLIO_REVIEW.md)
- [Resume notes](docs/RESUME_NOTES.md)
