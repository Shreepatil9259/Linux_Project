# Linux & Container Virtual Lab: Handbook

A command-line lab that practises core RHEL administration and Podman tasks.

## Requirements
- A **disposable** RHEL 9 VM (Rocky Linux or AlmaLinux 9 should also work)
- A normal user with `sudo`, and SELinux and firewalld enabled
- Internet access to pull the base image

```bash
sudo dnf install -y lvm2 xfsprogs podman firewalld openssh-server openssh-clients policycoreutils-python-utils
sudo systemctl enable --now firewalld sshd
```

## Usage
```bash
bash lab.sh            # interactive menu
bash lab.sh lvm        # one module
bash lab.sh all        # everything
bash lab.sh status     # current state
bash lab.sh cleanup    # remove lab resources
```
Run it as your normal user, not with `sudo`. It asks for sudo where needed, and Podman stays rootless.

## Modules
| Module | What it does | Verify with |
|---|---|---|
| `lvm` | PV, VG, LV and XFS on a loop device, then online extend | `sudo lvs`, `df -h /mnt/lab-lvm` |
| `swap` | Creates and enables a 256 MB swap file | `swapon --show` |
| `users` | Two users, a group, a setgid shared directory | `ls -ld /srv/lab-share` |
| `security` | SELinux context, firewalld port 8080, SSH key login (run `users` first) | `ls -Zd /srv/lab-web`, `sudo firewall-cmd --list-ports` |
| `podman` | Builds an image, then runs it with a network, volume and port | `podman ps`, `curl localhost:8080` |

## Key concepts
- **LVM:** disks become physical volumes, which pool into a volume group, which is carved into logical volumes. `lvextend -r` grows the file system too.
- **XFS:** can be grown but not shrunk.
- **setgid (the 2 in 2770):** new files inherit the directory's group.
- **SELinux:** access depends on labels as well as permissions. `semanage` saves the rule and `restorecon` applies it.
- **firewalld:** `--permanent` rules take effect after `--reload`.
- **Volumes:** data in `/data` survives container replacement. Run the `podman` module twice and `starts.log` gains a line.

## Troubleshooting
| Problem | Check |
|---|---|
| Port 8080 in use | `ss -tlnp \| grep 8080` |
| SELinux denial | `sudo ausearch -m avc -ts recent` |
| SSH login fails | `sudo journalctl -u sshd -n 30` |
| Container exits | `podman logs lab-web` |

## Safety
Use a test VM only. The scripts create and **delete** users `labuser1`/`labuser2`, group `labteam`, volume group `labvg` and the `/srv/lab-*` directories.
