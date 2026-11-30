# Toy C# web app

A small ASP.NET Core order calculator for testing a low-memory Ubuntu VM.

Run locally: `dotnet run --urls http://127.0.0.1:5080`.

GitHub Actions publishes a self-contained Linux x64 package and checks the health endpoint, order calculation, and invalid-input response. Download the `toy-web-linux-x64` artifact and copy its tarball to `/home/tychen/` on toy. Copy `deploy/setup.sh` there and run `sudo bash setup.sh` once. Open `/csharp-demo/` on the server. Apache proxies to the loopback-only application, which systemd runs as `toyweb`. No SDK is required on the VM.

This demonstration uses HTTP without accounts or sensitive data. Add a domain and HTTPS before collecting real user information. Publishing includes the runtime; rebuild and redeploy for runtime security updates.

## Inventory CRUD

Open `/csharp-demo/inventory` to list, add, edit, and delete inventory. Forms use Razor Pages antiforgery protection and server-side validation. EF Core uses SQLite, with parameterized queries. There is no authentication; this is a public synthetic-data demo.

For an existing installation, copy the Actions tarball and `deploy/update.sh` to `/home/tychen/`, then run `sudo bash update-toy-web.sh`. The updater preserves `/var/lib/toy-web/inventory.db`, keeps one previous application copy, and restores it if the new inventory page fails its health check.

Run the full published-app test with `python3 scripts/smoke_test.py ./publish/ToyWeb`. It checks create, read, update, delete, invalid input, missing antiforgery tokens, and persistence across a restart.

## Automatic deployment

Pushes to `main` and manual Actions runs build and test on GitHub, then deploy over SSH. Configure repository secrets `TOY_DEPLOY_KEY` (dedicated private key) and `TOY_KNOWN_HOSTS` (host key obtained through trusted SSH). A one-time server installation of `deploy/enable-actions.sh`, `server-deploy.sh`, `validate_archive.py`, and `deploy-key.pub` enables the restricted `toydeploy` account. Never commit the private key.

The forced SSH command accepts only an application archive. It cannot open an interactive shell or forward ports. The root-owned installer rejects archive traversal, links, devices, and persistent-data directories; it installs app files owned by root and runs the app as `toyweb`. It backs up SQLite via SQLite's backup API, keeps one previous deployment, and rolls back the app on failed startup or health checks. SQLite and data-protection keys remain in `/var/lib/toy-web`. Database schema migrations are not automated; design explicit migration and database rollback steps before changing the schema. Deployments are serialized.
