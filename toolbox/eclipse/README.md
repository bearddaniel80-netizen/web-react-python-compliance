# eclipse

[Back to main](../../README.md)

## Description
Eclipse is a free, open-source integrated development environment (IDE) best known for Java development, though it supports many other languages (C/C++, Python, PHP, and more) through a large ecosystem of plugins. It bundles a code editor, debugger, build tools, and project management into one workspace, with strong refactoring, code completion, and Maven/Gradle integration. Developers choose it for its extensibility, its cost (free), and its long track record in enterprise Java projects, where it remains a dependable, highly customizable alternative to commercial IDEs.
---

## How to run

Compatiable with `bash` or `zsh`.

```bash
bash ./install.sh -eclipse
```

```zsh
zsh ./install.sh -eclipse
```

[Dashboard](http://localhost:6080/vnc.html)

## Trouble Shooting

Clipboard: the noVNC side panel has a clipboard box for copy/paste between your Mac and Eclipse.

Download URL: Eclipse packages are published as eclipse-java-<release>-R-linux-gtk-<arch>.tar.gz. Unlike Postman there's no stable "latest" URL, so I pinned the release with an ARG. Bump ECLIPSE_RELEASE when a new quarterly release comes out (format YYYY-MM), and check the release number exists at eclipse.org/downloads/packages before building.