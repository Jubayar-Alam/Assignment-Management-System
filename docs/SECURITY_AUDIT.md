# Security audit and engineering status

**Scope:** ASP.NET Core API, React frontend, EF Core data model, dependency manifests, CI pipeline, and Docker Compose runtime.  
**Status:** Source-level engineering review plus automated CI checks. This is not a penetration test, formal security assessment, or production certification.

## Executive summary

The application includes several useful security controls: JWT validation, BCrypt password hashing, role and resource-level authorization, bounded request DTOs, relational uniqueness/check constraints, login rate limiting, submission status history, audit events, optional integrations, and automated dependency/code scanning.

A passing automated scan means that the configured scanners did not report a finding for the checked commit. It does not prove that the application has no vulnerabilities or that a production deployment is secure.

## Controls present in the source

| Area | Implementation |
|---|---|
| Authentication | JWT signature, issuer, audience and expiry validation; per-user token-version check |
| Passwords | BCrypt hashing and verification; dummy hash verification for unknown login identities |
| Authorization | Admin/Teacher/Student roles plus teacher allocation and student class/ownership checks |
| Input and data rules | DTO validation, bounded pagination/text fields, unique indexes and database check constraints |
| Login abuse | Per-IP in-process fixed-window limiter |
| Auditability | Application audit events and submission status history |
| Integrations | SMTP and outgoing webhooks disabled by default; webhook HMAC-SHA256 signature |
| Browser/API | Explicit CORS origins, HTTPS redirection, security response headers |
| Automation | GitHub Actions CI, CodeQL and Dependabot |
| Local runtime | Docker Compose, PostgreSQL health dependency, startup migrations and seeded local demo users |

## Findings and actions

### 1. Secret and configuration review

The current public `main` tree has an empty database connection string and empty JWT key in `BackendApi/appsettings.json`. The committed `.env.example` uses explicitly labelled local-only/template values rather than production credentials. The initial commit and the reachable `main` history reviewed for this report also contain template configuration, not a usable live connection string or signing key. No usable credential was identified in this scoped review.

This review cannot establish whether a real secret was ever present in a local-only file, an unreviewed ref, a fork, an external copy, or a deleted artifact outside the inspected history. If any real database password or JWT signing key was ever committed, shared, or reused, treat it as compromised and rotate it.

Required actions:

1. Keep real credentials in ignored local files, .NET User Secrets, or a managed secret store—not in tracked configuration.
2. Rotate any real database password that may have been exposed, and update the deployment secret.
3. Replace any real JWT signing key that may have been exposed; this invalidates tokens signed with that key.
4. Review deployed secrets and logs for reuse. The committed `.env.example` is a template only; the startup scripts generate random local values in the ignored `.env` file.

### 2. Dependency and CI verification

The frontend dependency set is checked with `npm audit --audit-level=high`; the backend dependency set is checked with NuGet audit. CodeQL analyzes the C# and JavaScript/TypeScript code. Dependabot is configured to propose dependency updates.

The CI pipeline also builds the backend, runs the xUnit suite, lints and builds the frontend, validates the Compose configuration, builds both container images, and starts the full application against PostgreSQL. The container smoke tests check frontend availability, database readiness, Swagger, seeded administrator login, and an authenticated class-creation request.

Record the latest successful workflow run and commit here after CI completes. Do not describe a scan as a guarantee of zero vulnerabilities.

### 3. Database and runtime verification

The xUnit suite uses EF Core InMemory for fast application-level tests. InMemory is not PostgreSQL and does not prove provider-specific SQL translation, migration compatibility, transaction semantics, locking, or concurrent-write behavior.

The Docker Compose smoke test exercises the application against a real PostgreSQL service, including startup migrations and authenticated API behavior. A broader PostgreSQL integration suite and concurrency tests remain recommended.

### 4. Operational controls still needed

- Use TLS and restrict PostgreSQL network access in deployed environments.
- Store secrets in a managed secret store and rotate them periodically.
- Back up the database and test restore procedures.
- Use centralized rate limiting for multiple API instances; the current limiter is process-local.
- Add durable notification delivery (transactional outbox/queue) if email or webhook delivery becomes business-critical.
- Consider short-lived access tokens in Secure, HttpOnly cookies with an explicit CSRF design; the current browser client uses session storage.
- Add monitoring, alerting, retention rules, and an incident-response procedure.
- Add browser end-to-end tests for Admin, Teacher, and Student workflows.

## Verification boundaries

Passing CI establishes that the configured checks passed for a specific commit. It does not establish that a deployed environment is secure, that every PostgreSQL concurrency scenario is covered, or that the application has no exploitable vulnerabilities.

Do not describe this report as a penetration test or certification.
