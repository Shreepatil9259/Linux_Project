#!/usr/bin/env bash
# Users, group, and a shared directory with the setgid bit.
set -euo pipefail
G=labteam; DIR=/srv/lab-share

up() {
  getent group "$G" >/dev/null || groupadd "$G"
  for u in labuser1 labuser2; do
    id "$u" &>/dev/null || useradd -G "$G" "$u"
  done
  mkdir -p "$DIR"; chgrp "$G" "$DIR"; chmod 2770 "$DIR"
  runuser -u labuser1 -- touch "$DIR/from-labuser1.txt"
  ls -ld "$DIR"; ls -l "$DIR"
}

down() {
  for u in labuser1 labuser2; do
    if id "$u" &>/dev/null; then userdel -r "$u"; fi
  done
  if getent group "$G" >/dev/null; then groupdel "$G"; fi
  rm -rf "$DIR"
}
"${1:-up}"
