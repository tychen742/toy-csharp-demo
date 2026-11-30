#!/usr/bin/env bash
# Root-owned forced SSH command. Takes one application tarball on standard input.
set -euo pipefail
umask 077
[[ $EUID -eq 0 && $# -eq 0 ]] || exit 1
exec 9>/run/lock/toy-web-deploy.lock
flock -n 9 || { echo "Another deployment is active."; exit 1; }
work=$(mktemp -d /opt/.toy-web-release.XXXXXX)
archive=$(mktemp /tmp/toy-web-upload.XXXXXX)
rollback=0
finish() {
  result=$?
  trap - EXIT
  if [[ $rollback -eq 1 ]]; then
    systemctl stop toy-web || true
    rm -rf -- /opt/toy-web
    mv /opt/toy-web-previous /opt/toy-web
    systemctl start toy-web || true
    echo 'Deployment failed; previous app restored. SQLite data retained.' >&2
  fi
  rm -rf -- "$work"
  rm -f -- "$archive"
  exit "$result"
}
trap finish EXIT
# Bound the upload and extracted size on this small VPS.
head -c 104857601 > "$archive"
[[ $(stat -c %s "$archive") -le 104857600 ]] || { echo 'Upload too large'; exit 1; }
python3 /usr/local/lib/toy-web-deploy/validate_archive.py "$archive" "$work"
chown -R root:root "$work"
find "$work" -type d -exec chmod 755 {} +
find "$work" -type f -exec chmod 644 {} +
chmod 755 "$work/ToyWeb"
install -d -o root -g root -m 700 /var/backups/toy-web
# Backup API includes any SQLite WAL contents and leaves the live database untouched.
python3 - <<'PYTHON'
import sqlite3
from pathlib import Path
source = Path('/var/lib/toy-web/inventory.db')
if source.exists():
    with sqlite3.connect(f'file:{source}?mode=ro', uri=True) as database:
        with sqlite3.connect('/var/backups/toy-web/inventory-before-deploy.db') as backup:
            database.backup(backup)
PYTHON
rm -rf -- /opt/toy-web-previous
systemctl stop toy-web
mv /opt/toy-web /opt/toy-web-previous
rollback=1
mv "$work" /opt/toy-web
systemctl start toy-web
for attempt in {1..30}; do
  if curl --max-time 3 -fsS http://127.0.0.1/csharp-demo/health >/dev/null &&
     curl --max-time 3 -fsS http://127.0.0.1/csharp-demo/inventory >/dev/null; then
    rollback=0
    echo 'Deployment healthy through Apache; persistent SQLite data preserved.'
    exit 0
  fi
  sleep 1
done
exit 1
