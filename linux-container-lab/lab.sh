#!/usr/bin/env bash
# Menu and command entry point for the lab.
set -u
cd "$(dirname "$0")"

root() { sudo bash "scripts/$1" "${2:-up}"; }

run() {
  case "$1" in
    lvm)      root lvm.sh ;;
    swap)     root swap.sh ;;
    users)    root users.sh ;;
    security) root security.sh ;;
    podman)   bash scripts/podman.sh up ;;
    status)   bash scripts/status.sh ;;
    all)      for m in lvm swap users security podman; do run "$m" || return 1; done ;;
    cleanup)  bash scripts/podman.sh down
              for s in security users swap lvm; do root "$s.sh" down; done ;;
    *)        echo "Usage: $0 {lvm|swap|users|security|podman|all|status|cleanup}"; return 1 ;;
  esac
}

if [ $# -gt 0 ]; then run "$1"; exit; fi

PS3="Choose a number: "
select c in lvm swap users security podman all status cleanup quit; do
  [ "$c" = quit ] && break
  [ -n "$c" ] && run "$c"
done
