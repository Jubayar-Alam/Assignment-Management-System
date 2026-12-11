# Security audit and engineering status

**Scope:** Current `main` branch source, configuration, dependency manifests, CI workflows, and Docker Compose setup.  
**Assessment type:** Source-level review plus automated CI checks. This is not a penetration test, formal security assessment, or production certification.

## Executive summary

The application implements JWT validation, BCrypt password hashing, role and resource-level authorization, bounded request validation, relational constraints, login rate limiting, audit events, submission status history, and optional integrations. The repository also runs dependency audits, CodeQL, automated tests, and a PostgreSQL-backed Docker smoke test.

A passing scan means only that the configured scanners did not report a finding for the checked commit. It does not prove that the application has no vulnerabilities or that a deployed environment is secure.

## Controls present in the source

| Area | Implementation |
|---|---|
| Authentication | JWT signature, issuer, audience, and expiry validation; per-user token-version check |
| Passwords | BCrypt hashing and verification; dummy hash verification for unknown login identities |
| Authorization | Admin/Teacher/Student roles plus teacher-allocation, student-class, and submission-ownership checks |
| Input and data rules | DTO validation, bounded pagination/text fields, unique indexes, and database check constraints |
| Login abuse | Per-IP in-process rate limiter |
| Auditability | Application audit events and submission status history |
| Integrations | SMTP and outgoing webhooks disabled by default; webhook HMAC-SHA256 signatures |
| Browser/API | Explicit CORS origins, HTTPS redirection, and security response headers |
| Automation | GitHub Actions CI, CodeQL, and Dependabot |
| Local runtime | Docker Compose, PostgreSQL health dependency, startup migrations, and generated local demo credentials |

## Repository and secret review

The current `main` tree and its reachable commit history were reviewed for tracked environment files, local configuration, private keys, database files, logs, and obvious credential material.

- `BackendApi/appsettings.json` contains empty database connection and JWT signing-key values.
- `.env.example` is a local template, not a production credential store.
- Local `.env` files, environment-specific appsettings files, secrets files, private keys, database files, and logs are covered by the repository ignore rules.
- No usable production database credential or JWT signing key was identified in the current `main` tree/history review.

This review cannot establish whether a real secret was ever present in a local-only file, an external copy, a fork, or an unreviewed historical reference. If any real credential was ever committed, shared, or reused, treat it as compromised and rotate it.

### Historical reference limitation

Some closed, unmerged pull requests retain older Git references that are not part of the current `main` branch. Those references include legacy commit metadata and a local development log that has since been removed from the current branch. Deleting a file from `main` does not erase its earlier commit or pull-request references, and it cannot remove external clones or forks.

The current branch's commit history and authorship have not been rewritten. Any coordinated history rewrite would change commit IDs and affect collaborators; it should not be used to falsify contributor attribution. If removal of a historical artifact is necessary, first assess the exact reference and use GitHub's documented sensitive-data removal process where applicable.

## Dependency and CI verification

The CI workflow:

- Restores and builds the .NET solution in Release configuration.
- Runs the xUnit suite.
- Audits NuGet dependencies, including transitive packages.
- Installs frontend dependencies from the lockfile, runs Oxlint, builds the production bundle, and runs npm audit.
- Validates startup scripts and Docker Compose configuration.
- Builds the containers and exercises the application against PostgreSQL, including health checks, login, and a representative Admin/Teacher/Student workflow.

CodeQL analyzes the C# and JavaScript/TypeScript code. Dependabot is configured to propose dependency updates.

For the latest commit-specific result, use the repository's [Actions page](https://github.com/Jubayar-Alam/Assignment-Management-System/actions). A successful workflow validates only the checks defined in that workflow.

## Database and runtime verification

The xUnit suite uses EF Core InMemory for fast application-level tests. InMemory is not PostgreSQL and does not prove provider-specific SQL translation, migration compatibility, transaction semantics, locking, or concurrent-write behavior.

The Docker Compose CI job exercises selected application paths against a real PostgreSQL service. A broader PostgreSQL integration suite, concurrency tests, and browser end-to-end tests remain recommended.

## Operational controls still needed before production

- Use TLS and restrict PostgreSQL network access.
- Store secrets in a managed secret store and rotate them when exposure is suspected.
- Back up the database and test restore procedures.
- Use distributed rate limiting for multi-instance deployments; the current limiter is process-local.
- Add a durable outbox/queue if email or webhook delivery becomes business-critical.
- Consider short-lived access tokens in Secure, HttpOnly cookies with an explicit CSRF design; the current browser client uses session storage.
- Add monitoring, alerting, retention rules, and an incident-response procedure.
- Run a deployment-specific security assessment and browser end-to-end tests.

## Verification boundaries

Passing CI establishes that the configured checks passed for a specific commit. It does not establish that every PostgreSQL concurrency scenario is covered, that a deployed environment is secure, or that the application has no exploitable vulnerabilities.

Do not describe this report as a penetration test or certification.
