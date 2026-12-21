#!/usr/bin/env bash
# LVM + XFS on a loop device, so no real disk is touched.
set -euo pipefail
IMG=/var/tmp/lab-disk.img; VG=labvg; LV=lablv; MNT=/mnt/lab-lvm

up() {
  if vgs "$VG" &>/dev/null; then echo "$VG already exists. Run cleanup first."; return 0; fi
  truncate -s 1G "$IMG"
  dev=$(losetup -f --show "$IMG")
  pvcreate "$dev"
  vgcreate "$VG" "$dev"
  lvcreate -y -L 500M -n "$LV" "$VG"
  mkfs.xfs "/dev/$VG/$LV"
  mkdir -p "$MNT"; mount "/dev/$VG/$LV" "$MNT"
  echo "--- before extend"; df -h "$MNT"
  lvextend -r -L +200M "/dev/$VG/$LV"
  echo "--- after extend";  df -h "$MNT"
}

down() {
  if mountpoint -q "$MNT"; then umount "$MNT"; fi
  if vgs "$VG" &>/dev/null; then vgremove -y "$VG"; fi
  for dev in $(losetup -j "$IMG" -O NAME -n); do
    pvremove -y "$dev" || true
    losetup -d "$dev"
  done
  rm -f "$IMG"; rmdir "$MNT" 2>/dev/null || true
}
"${1:-up}"
