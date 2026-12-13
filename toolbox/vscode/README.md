# vscode

[Back to main](../../README.md)

## Description
Visual Studio Code (VS Code) is a free, open-source-based code editor from Microsoft that runs on Windows, macOS, and Linux. It combines a lightweight editor with built-in debugging, Git integration, an integrated terminal, and IntelliSense code completion, and it supports nearly every language through a huge extension marketplace (Java, Python, C#, JavaScript, Docker, and more). Developers choose it for its balance of speed and power, its flexibility as either a simple editor or a near-full IDE, and its large community, plus features like Remote Development for working inside containers, SSH hosts, or WSL.
---

## How to run

Compatiable with `bash` or `zsh`.

```bash
bash ./install.sh -code
```

```zsh
zsh ./install.sh -code
```

[Dashboard](http://localhost:8080)

---

## Notes

- Persistence: vscode-data holds your installed extensions and settings, so they survive between runs. Create the volumes fresh, or fix ownership if they already exist as root-owned.
- Security: --auth none is only safe because the host port is bound to 127.0.0.1. Keep that prefix. If you ever expose it beyond your machine, drop --auth none and run with -e PASSWORD=yourpassword instead.
- Extensions: code-server uses the Open VSX registry, not Microsoft's Marketplace.