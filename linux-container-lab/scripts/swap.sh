#!/usr/bin/env bash
# 256 MB swap file (not added to /etc/fstab, so it is gone after reboot).
set -euo pipefail
F=/var/lab-swapfile

up() {
  if swapon --show=NAME --noheadings | grep -qx "$F"; then echo "Swap already on"; return 0; fi
  dd if=/dev/zero of="$F" bs=1M count=256 status=none
  chmod 600 "$F"; mkswap "$F"; swapon "$F"
  swapon --show; free -h
}

down() {
  if swapon --show=NAME --noheadings | grep -qx "$F"; then swapoff "$F"; fi
  rm -f "$F"
}
"${1:-up}"
