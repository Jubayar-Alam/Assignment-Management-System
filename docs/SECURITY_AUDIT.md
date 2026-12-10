# Security audit and engineering status

**Scope:** ASP.NET Core API, React/Vite frontend, EF Core data model, dependency manifests, CI pipeline, Docker Compose runtime and repository attribution.  
**Status:** Source-level engineering review plus automated CI checks. This is not a penetration test, formal security assessment or production certification.

## Executive summary

The application has meaningful application-level controls: JWT validation, BCrypt password hashing, role and resource-level authorization, bounded request DTOs, relational uniqueness/check constraints, login rate limiting, submission status history, audit events, optional integrations and automated dependency/code scanning.

The repository is maintained under the authenticated GitHub account `Jubayar-Alam`. At the start of this review, the two commits on `main` were both attributed by GitHub to `Jubayar-Alam`. The engineering changes in this review are also committed under that account.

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

### 1. Repository authorship and contributor attribution

The inspected pre-change default branch had two commits. Both were attributed to the GitHub login `Jubayar-Alam`. A commit-author search for the reported third-party contributor returned no commits. The inspected pull-request head commits were authored by `Jubayar-Alam` or `dependabot[bot]`; no third-party individual author was found. The source-code search on the default branch also returned no matching attribution.

This evidence does not support rewriting the current default-branch history to remove a Joy-authored commit: no such commit was found in the inspected history. Rewriting history without an offending commit SHA would be destructive and would not reliably remove a cached GitHub contributor display or old pull-request metadata.

If GitHub's contributor page still displays Joy, verify the exact contributor link and the commit(s) GitHub associates with that entry. If the entry is stale after a history change, allow GitHub's contributor statistics to recalculate. Do not rewrite unrelated valid commits or delete Dependabot records to manipulate attribution.

### 2. Historical credentials

A previous development artifact was reported to contain a database password and JWT signing key. Removing a file from the current tree does not invalidate copies in old commits, clones, caches or forks.

Required actions:

1. Rotate the database password and JWT signing key if either was real or reused.
2. Replace the JWT key to invalidate tokens signed with an exposed key.
3. Review deployed secrets and logs for reuse.
4. Keep secrets out of Git. The committed `.env.example` contains local-only sample values; replace them in your ignored local `.env` file and never use them in production.

### 3. Dependency and CI status

The earlier high-severity Vite dependency finding was addressed by upgrading the frontend dependency. The backend .NET 10 dependencies were updated and the NuGet audit was made part of CI.

The previous main-branch CI run passed the backend tests, backend dependency audit, frontend lint/build, npm high-severity audit and CodeQL. The new engineering pull request at commit `0c59c0a44a7202f73879bd5e1b54f5b5d6cf6a21` also passed all of those checks and CodeQL. The backend test run reported 34 passing tests and no failures. Its container job successfully built both images, started the full stack against PostgreSQL, checked readiness and Swagger, signed in as the seeded administrator, and created a class through the authenticated API.

### 4. Database and runtime verification

The xUnit suite uses EF Core InMemory for fast application-level tests. InMemory is not PostgreSQL and does not prove provider-specific SQL translation, migration compatibility, transaction semantics, locking or concurrent-write behavior.

The Docker Compose verification is intended to cover a real PostgreSQL startup, EF migrations, readiness, seeded admin login and an authenticated class-management request. A broader PostgreSQL integration suite and concurrency tests remain recommended.

### 5. Operational controls still needed

- Use TLS and restrict PostgreSQL network access in deployed environments.
- Store secrets in a managed secret store and rotate them periodically.
- Back up the database and test restore procedures.
- Use centralized rate limiting for multiple API instances; the current limiter is process-local.
- Add durable notification delivery (transactional outbox/queue) if email or webhook delivery becomes business-critical.
- Consider short-lived access tokens in Secure, HttpOnly cookies with an explicit CSRF design; the current browser client uses session storage.
- Add monitoring, alerting, retention rules and an incident-response procedure.
- Add browser end-to-end tests for Admin, Teacher and Student workflows.

## Verification boundaries

Passing CI establishes that the configured checks pass for a specific commit. It does not establish that a deployed environment is secure, that every PostgreSQL concurrency scenario is covered, or that the application has no exploitable vulnerabilities.

Do not describe this report as a penetration test or certification.
