# Architecture

Browser requests reach Apache at `/csharp-demo/`. Apache forwards them to Kestrel on `127.0.0.1:5080`. A systemd service runs the application under a dedicated unprivileged account. GitHub Actions compiles and smoke-tests a self-contained Linux x64 build; an operator transfers the package using SSH. This keeps compiler and SDK memory off the VM and keeps VM credentials out of Actions.

`GET /` returns an HTML form and accepts an optional integer `quantity` from 1 to 1000. A valid quantity returns the total at $12.50 per kit; invalid input returns a validation message. `GET /health` returns HTTP 200 with JSON status `ok`. No state is persisted.

Inventory uses Razor Pages for HTML rendering and POST handlers, data annotations for validation, and EF Core with SQLite for persistence. Form tag helpers generate antiforgery tokens. Records contain a name, stock quantity, and unit price. Inventory routes are `/inventory`, `/inventory/edit/{id?}`, and `/inventory/delete/{id}`.

Apache strips `/csharp-demo` when forwarding. The service sets PathBase so Razor links and redirects retain that prefix. StateDirectory grants write access to `/var/lib/toy-web` despite the read-only service filesystem. The SQLite database and data-protection keys live there, separate from deployment binaries.

Actions now deploys the tested artifact through a dedicated SSH account with a forced command and no forwarding. Host keys are pinned. A fixed sudo rule permits only the root-owned deployment helper without arguments. Archive extraction is bounded and validated; SQLite data is excluded from deployment files. Each deployment backs up SQLite, replaces binaries, checks Apache health and inventory, and restores previous binaries on failure. A root-owned SQLite backup is kept at `/var/backups/toy-web/inventory-before-deploy.db`.
