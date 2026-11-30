# Toy C# web app

A small ASP.NET Core order calculator for testing a low-memory Ubuntu VM.

Run locally: `dotnet run --urls http://127.0.0.1:5080`.

GitHub Actions publishes a self-contained Linux x64 package and checks the health endpoint, order calculation, and invalid-input response. Download the `toy-web-linux-x64` artifact and copy its tarball to `/home/tychen/` on toy. Copy `deploy/setup.sh` there and run `sudo bash setup.sh` once. Open `/csharp-demo/` on the server. Apache proxies to the loopback-only application, which systemd runs as `toyweb`. No SDK is required on the VM.

This demonstration uses HTTP without accounts or sensitive data. Add a domain and HTTPS before collecting real user information. Publishing includes the runtime; rebuild and redeploy for runtime security updates.
