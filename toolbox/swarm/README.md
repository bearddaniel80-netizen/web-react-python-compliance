# docker-compose-swarm

[Back to main](../../README.md)

## Description
Docker Swarm is Docker's built-in container orchestration mode, which turns a group of Docker hosts into a single cluster managed with the regular Docker CLI. You define services (often with Compose-style stack files) and Swarm handles scaling, load balancing, rolling updates, service discovery, and rescheduling containers if a node fails, with encrypted node communication and secrets management included. Teams choose it for its simplicity and minimal setup compared to Kubernetes, making it a good fit for small to mid-sized deployments, though it has a smaller ecosystem and fewer advanced features.
---

## How to run

Compatiable with `bash` or `zsh`.

```bash
bash ./install.sh -swarm
```

```zsh
zsh ./install.sh -swarm
```