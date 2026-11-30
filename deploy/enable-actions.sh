#!/usr/bin/env bash
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run with sudo bash $0"; exit 1; }
cd /home/tychen/toy-web-actions-setup
test -s deploy-key.pub
test -x /opt/toy-web/ToyWeb
test -s /var/lib/toy-web/inventory.db
id toydeploy >/dev/null 2>&1 || useradd --system --create-home --home-dir /var/lib/toydeploy --shell /bin/bash toydeploy
# Root owns the account home and SSH authorization so the deployment key cannot change them.
chown root:root /var/lib/toydeploy
chmod 755 /var/lib/toydeploy
install -d -o root -g root -m 755 /var/lib/toydeploy/.ssh
install -d -o root -g root -m 755 /usr/local/lib/toy-web-deploy
install -o root -g root -m 755 server-deploy.sh /usr/local/sbin/deploy-toy-web
install -o root -g root -m 644 validate_archive.py /usr/local/lib/toy-web-deploy/validate_archive.py
printf 'restrict,command="sudo -n /usr/local/sbin/deploy-toy-web" %s\n' "$(cat deploy-key.pub)" > /var/lib/toydeploy/.ssh/authorized_keys
chmod 644 /var/lib/toydeploy/.ssh/authorized_keys
printf 'toydeploy ALL=(root) NOPASSWD: /usr/local/sbin/deploy-toy-web ""\n' > /etc/sudoers.d/toy-web-deploy
chmod 440 /etc/sudoers.d/toy-web-deploy
visudo -cf /etc/sudoers.d/toy-web-deploy
# AllowUsers is cumulative across sshd configuration files. Preserve existing rules.
printf 'AllowUsers toydeploy\n' > /etc/ssh/sshd_config.d/70-toy-web-deploy.conf
chmod 644 /etc/ssh/sshd_config.d/70-toy-web-deploy.conf
sshd -t
sshd -T | grep '^allowusers '
systemctl reload ssh
echo 'Restricted GitHub Actions deployment is enabled.'
