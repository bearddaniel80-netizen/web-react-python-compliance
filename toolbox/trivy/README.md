# trivy

[Back to main](../../README.md)

## Description
Trivy is an open-source security scanner from Aqua Security that finds vulnerabilities, misconfigurations, exposed secrets, and license issues across your software stack. It scans container images, filesystems, Git repositories, Kubernetes clusters, and infrastructure-as-code files (Terraform, Dockerfiles, Helm charts), and it can generate SBOMs (software bills of materials). It ships as a single binary with no database server to run, making it easy to drop into CI/CD pipelines like GitHub Actions or GitLab CI to fail builds on serious findings. Teams choose it for its speed, simple setup, broad coverage, and zero cost, making it a popular first step for container and supply-chain security.
---

## How to run

Compatiable with `bash` or `zsh`.

```bash
bash ./install.sh -trivy
```

```zsh
zsh ./install.sh -trivy
```