# Architecture

Browser requests reach Apache at `/csharp-demo/`. Apache forwards them to Kestrel on `127.0.0.1:5080`. A systemd service runs the application under a dedicated unprivileged account. GitHub Actions compiles and smoke-tests a self-contained Linux x64 build; an operator transfers the package using SSH. This keeps compiler and SDK memory off the VM and keeps VM credentials out of Actions.

`GET /` returns an HTML form and accepts an optional integer `quantity` from 1 to 1000. A valid quantity returns the total at $12.50 per kit; invalid input returns a validation message. `GET /health` returns HTTP 200 with JSON status `ok`. No state is persisted.
