#!/usr/bin/env bash
set -euo pipefail
if [[ $EUID -ne 0 ]]; then echo "Run with sudo bash $0"; exit 1; fi
id toyweb >/dev/null 2>&1 || useradd --system --home-dir /opt/toy-web --shell /usr/sbin/nologin toyweb
install -d -o root -g root -m 755 /opt/toy-web
if [[ -e /opt/toy-web/ToyWeb ]]; then echo 'Existing installation found; refusing to overwrite.'; exit 1; fi
tar -xzf /home/tychen/toy-web-linux-x64.tar.gz -C /opt/toy-web
chown -R root:root /opt/toy-web
chmod 755 /opt/toy-web/ToyWeb
cat > /etc/systemd/system/toy-web.service <<'UNIT'
[Unit]
Description=Toy CSharp web demonstration
After=network.target
[Service]
WorkingDirectory=/opt/toy-web
ExecStart=/opt/toy-web/ToyWeb --urls http://127.0.0.1:5080
User=toyweb
Group=toyweb
Restart=on-failure
RestartSec=5
Environment=ASPNETCORE_ENVIRONMENT=Production
Environment=DOTNET_gcServer=0
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
[Install]
WantedBy=multi-user.target
UNIT
cat > /etc/apache2/conf-available/toy-web.conf <<'APACHE'
RedirectMatch 302 ^/csharp-demo$ /csharp-demo/
ProxyPass /csharp-demo/ http://127.0.0.1:5080/
ProxyPassReverse /csharp-demo/ http://127.0.0.1:5080/
APACHE
a2enmod proxy proxy_http
a2enconf toy-web
apache2ctl configtest
systemctl daemon-reload
systemctl enable --now toy-web
systemctl reload apache2
for attempt in {1..30}; do
  if curl -fsS http://127.0.0.1/csharp-demo/health; then exit 0; fi
  sleep 1
done
journalctl -u toy-web -n 30 --no-pager
exit 1
