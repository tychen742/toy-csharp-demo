#!/usr/bin/env bash
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run with sudo bash $0"; exit 1; }
archive=/home/tychen/toy-web-linux-x64.tar.gz
test -s "$archive"
test -x /opt/toy-web/ToyWeb
install -d -o toyweb -g toyweb -m 700 /var/lib/toy-web
install -d -o root -g root /etc/systemd/system/toy-web.service.d
cat > /etc/systemd/system/toy-web.service.d/data.conf <<'UNIT'
[Service]
Environment=DataPath=/var/lib/toy-web
Environment=PathBase=/csharp-demo
StateDirectory=toy-web
StateDirectoryMode=0700
ReadWritePaths=/var/lib/toy-web
UNIT
# Keep one application rollback copy; persistent SQLite data stays outside it.
rm -rf /opt/toy-web-previous
systemctl stop toy-web
cp -a /opt/toy-web /opt/toy-web-previous
if [[ -f /var/lib/toy-web/inventory.db ]]; then
  cp -a /var/lib/toy-web/inventory.db /var/lib/toy-web/inventory.db.before-update
fi
tar -xzf "$archive" -C /opt/toy-web
chown -R root:root /opt/toy-web
chmod 755 /opt/toy-web/ToyWeb
systemctl daemon-reload
systemctl start toy-web
for attempt in {1..30}; do
  if curl -fsS http://127.0.0.1/csharp-demo/inventory > /dev/null; then
    echo "CRUD app is healthy through Apache."
    exit 0
  fi
  sleep 1
done
systemctl stop toy-web
mv /opt/toy-web /opt/toy-web-failed
mv /opt/toy-web-previous /opt/toy-web
systemctl start toy-web
echo "Update failed; previous application restored. Database preserved."
exit 1
