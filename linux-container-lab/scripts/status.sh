#!/usr/bin/env bash
echo "--- Logical volumes"; sudo lvs 2>/dev/null
echo "--- Swap";            swapon --show
echo "--- Lab users";       getent group labteam || echo none
echo "--- SELinux";         getenforce
echo "--- Open ports";      sudo firewall-cmd --list-ports
echo "--- Containers";      podman ps -a
