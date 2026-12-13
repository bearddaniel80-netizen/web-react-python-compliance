# podman

[Back to main](../../README.md)

## Description
Podman is an open-source container engine from Red Hat for building, running, and managing containers and pods, using the same OCI image format as Docker. Unlike Docker, it is daemonless (each container runs as a child process rather than under a central background service) and supports rootless containers by default, which reduces the security risk of running as root. Its command line is largely Docker-compatible (you can often just alias docker to podman), and it can generate Kubernetes YAML from running pods. Teams choose it for better security, tighter Linux and systemd integration, and as a drop-in alternative to Docker, especially on Fedora and RHEL.
---

## How to run

Compatiable with `bash` or `zsh`.

```bash
bash ./install.sh -podman
```

```zsh
zsh ./install.sh -podman
```