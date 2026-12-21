#!/usr/bin/env bash
# SELinux context, firewalld port, and SSH key login.
set -euo pipefail
WEB=/srv/lab-web; RULE="$WEB(/.*)?"; PORT=8080/tcp
STATE=/var/tmp/lab-port-added; KEY=/root/.ssh/lab_key

up() {
  echo "--- SELinux: $(getenforce)"
  mkdir -p "$WEB"; echo "lab" > "$WEB/index.html"
  semanage fcontext -a -t httpd_sys_content_t "$RULE" 2>/dev/null ||
    semanage fcontext -m -t httpd_sys_content_t "$RULE"
  restorecon -Rv "$WEB"; ls -Zd "$WEB"

  echo "--- firewalld"
  if ! firewall-cmd --quiet --query-port="$PORT"; then
    firewall-cmd --permanent --add-port="$PORT"
    firewall-cmd --reload
    touch "$STATE"
  fi
  firewall-cmd --list-ports

  echo "--- SSH"
  id labuser1 &>/dev/null || { echo "Run './lab.sh users' first"; return 1; }
  sshd -t && systemctl is-active sshd
  mkdir -p /root/.ssh
  [ -f "$KEY" ] || ssh-keygen -q -t ed25519 -N '' -f "$KEY"
  H=$(getent passwd labuser1 | cut -d: -f6)
  install -d -m 700 -o labuser1 -g labuser1 "$H/.ssh"
  install -m 600 -o labuser1 -g labuser1 "$KEY.pub" "$H/.ssh/authorized_keys"
  restorecon -R "$H/.ssh"
  ssh -i "$KEY" -o BatchMode=yes -o StrictHostKeyChecking=no \
      -o UserKnownHostsFile=/dev/null labuser1@localhost id
}

down() {
  semanage fcontext -d "$RULE" 2>/dev/null || true
  rm -rf "$WEB"
  if [ -f "$STATE" ]; then
    firewall-cmd --permanent --remove-port="$PORT"
    firewall-cmd --reload
    rm -f "$STATE"
  fi
  rm -f "$KEY" "$KEY.pub"
}
"${1:-up}"
