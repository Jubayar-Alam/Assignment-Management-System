# Security audit and hardening report

**Scope:** ASP.NET Core API, React/Vite client, data model, dependency manifests, tests, and repository hygiene.  
**Status:** Engineering review of the current default-branch source; not a penetration test or production certification.

## Executive summary

The application includes meaningful application-level controls: JWT validation, BCrypt password hashing, role and object-level authorization, bounded request DTOs, relational uniqueness/check constraints, login rate limiting, status history, audit events, optional integrations, and automated dependency/code scanning.

The repository is not represented as vulnerability-free. The CI pipeline previously reported a high-severity Vite advisory. The dependency update is being applied separately and must pass a fresh CI run before it is considered resolved.

## Controls present in the current source

| Area | Current implementation |
|---|---|
| Authentication | JWT signature, issuer, audience and expiry validation; per-user token-version check |
| Passwords | BCrypt hashing and verification; dummy hash verification for unknown login identities |
| Authorization | Admin/Teacher/Student roles plus teacher allocation and student class/ownership checks |
| Input and data rules | DTO validation, bounded pagination/text fields, unique indexes and database check constraints |
| Login abuse | Per-IP in-process fixed-window limiter |
| Auditability | Application audit events and submission status history |
| Integrations | SMTP and outgoing webhooks disabled by default; webhook HMAC-SHA256 signature |
| Browser/API | Explicit CORS origins, HTTPS redirection outside tests, security response headers |
| Automation | GitHub Actions CI, CodeQL and Dependabot |

## Findings and required actions

### 1. Credential exposure in historical development artifacts

A previous development artifact contained a database password and JWT signing key. Removing the file from the current tree does not invalidate copies in historical commits, clones, caches or forks.

Required actions:

1. Rotate the database password and JWT signing key if either was ever real or reused.
2. Revoke tokens signed with an exposed JWT key by replacing the key.
3. Review deployed secrets and logs for reuse.
4. Keep real secrets in a managed secret store, never in Git, `.env.example`, appsettings files or workflow YAML.

### 2. Git history and account attribution

The current `main` branch is a single root commit authored and committed by `Jubayar-Alam`. That establishes the attribution shown by the current default-branch commit history.

There are still closed Dependabot pull requests and old Dependabot branches in the repository. Deleting a branch does not erase the pull-request record or guarantee that GitHub's contributor and activity views update immediately. Do not force-push or delete references solely to manipulate the contributor display. Preserve provenance and only perform history cleanup when there is a legitimate secret-removal or repository-maintenance reason.

Repository: https://github.com/Jubayar-Alam/Assignment-Management-System

### 3. Dependency and CI status

The CI workflow runs backend tests, a NuGet vulnerability check, frontend lint/build, and an npm high-severity audit. A successful test/build does not mean the dependency audit passed. Treat the latest workflow result as authoritative and fix or explicitly document each advisory before release.

### 4. Database verification

The automated API tests use EF Core InMemory. They are not a substitute for tests against PostgreSQL. Before production, add disposable PostgreSQL integration tests for migrations, unique/check constraints, SQL translation, transactions and concurrent writes.

### 5. Operational controls still needed

- Use TLS and restrict PostgreSQL network access.
- Store secrets in a managed secret store and rotate them periodically.
- Back up the database and test restore procedures.
- Use centralized rate limiting for multiple API instances; the current limiter is process-local.
- Add durable notification delivery (transactional outbox/queue) if email or webhook delivery becomes business-critical.
- Consider short-lived access tokens in Secure, HttpOnly cookies with an explicit CSRF design; the current browser client uses session storage.
- Add monitoring, alerting, retention rules and an incident-response procedure.
- Add browser end-to-end tests for Admin, Teacher and Student workflows.

## Verification boundaries

The current CI can establish that the configured build, test, lint, dependency-audit and CodeQL jobs pass for a specific commit. It does not establish that the deployed environment is secure, that real PostgreSQL behavior is fully covered, or that the application has no exploitable vulnerabilities.

Never advertise this report as a certification or penetration-test result.
