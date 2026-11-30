# Requirements

Serve an HTML order form, validate quantity, calculate a total, expose a health endpoint, and run behind the existing Apache service. Build and verify in GitHub Actions. Bind Kestrel only to loopback and run without root privileges. Preserve the default Apache site. Database storage, authentication, automated SSH deployment, and public HTTPS are outside this initial demonstration.

The inventory extension adds persistent SQLite storage, HTML CRUD pages, server validation, antiforgery protection, and an update procedure that preserves records. Authentication and sensitive data remain outside this public demonstration.

Pushes to `main` must automatically deploy only after CRUD tests pass. Deployments preserve SQLite and keys, retain one rollback release and one database backup, serialize execution, restrict SSH credentials to the deployment command, verify the pinned host key, and check Apache health.
