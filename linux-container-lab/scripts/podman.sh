#!/usr/bin/env bash
# Rootless Podman: build, network, volume, port mapping.
set -euo pipefail
cd "$(dirname "$0")/../podman"
IMG=localhost/lab-web:1.0; NAME=lab-web; NET=labnet; VOL=labvol

up() {
  podman build -t "$IMG" -f Containerfile .
  podman network exists "$NET" || podman network create "$NET"
  podman volume exists "$VOL"  || podman volume create "$VOL"
  podman run -d --replace --name "$NAME" --network "$NET" \
    -p 8080:8080 -v "$VOL:/data:U" "$IMG"
  podman exec "$NAME" sh -c 'date >> /data/starts.log; cat /data/starts.log'
  curl --retry 5 --retry-delay 1 --retry-all-errors -fsS http://localhost:8080
  podman ps
}

down() {
  podman rm -f --ignore "$NAME"
  if podman network exists "$NET"; then podman network rm "$NET"; fi
  if podman volume exists "$VOL"; then podman volume rm "$VOL"; fi
  if podman image exists "$IMG"; then podman rmi "$IMG"; fi
}
"${1:-up}"
