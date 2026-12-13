# web-react-python-compliance

## Description
A secured api/frontend for the AQL platform.
Features
- unit tests
- profile tests

---

## Endpoints
These endpoint can also be reached with 
```bash
curl -ikL localhost
```
while services are running.

### /api/manifest/list
Displays all possible test files.

### /api/manifest/{filename}
Runs all tests in the test file.

### /api/manifest/github/{filename}
Runs all tests in the test file. Render as html from md file.

### /api/manifest/html/{filename}
Runs all tests in the test file. Render as html.

### /api/manifest/markdown/{filename}
Runs all tests in the test file. Render as html from md file.

### /api/manifest/pdf/{filename}
Runs all tests in the test file. Render as html from pdf file

### /api/manifest/cache/{filename}
Runs all tests in the test file. Cache test results.

### /api/manifest/failfast/{filename}
Runs all tests in the test file. Stop testing if ANY error.

### /api/manifest/failfast/query/{filename}
Runs all tests in the test file. Stop testing if query fails.

### /api/manifest/profile/{filename}
Runs all tests in the test file. Order DESC by duration

### /api/manifest/retry/{times}/{filename}
Runs all tests in the test file. Retry failed tests.

### /api/suite/list
Displays all possible suite files.

### /api/suite/{filename}
Runs all tests in the test files.

### /api/suite/github/{filename}
Runs all tests in the test file. Render as html from md file.

### /api/suite/html/{filename}
Runs all tests in the test file. Render as html.

### /api/suite/markdown/{filename}
Runs all tests in the test file. Render as html from md file.

### /api/suite/pdf/{filename}
Runs all tests in the test file. Render as html from pdf file

### /api/suite/cache/{filename}
Runs all tests in the test file. Cache test results.

### /api/suite/failfast/{filename}
Runs all tests in the test file. Stop testing if ANY error.

### /api/suite/failfast/query/{filename}
Runs all tests in the test file. Stop testing if query fails.

### /api/suite/profile/{filename}
Runs all tests in the test file. Order DESC by duration

### /api/suite/retry/{times}/{filename}
Runs all tests in the test file. Retry failed tests.

### /api/tag/list
Displays all possible test tags.

### /api/tag/{tag}
Runs all tests across test files with test tag.

### /api/tag/github/{tag}
Runs all tests across test files with test tag. Render as html from md file.

### /api/tag/html/{tag}
Runs all tests across test files with test tag. Render as html.

### /api/tag/markdown/{tag}
Runs all tests across test files with test tag. Render as html from md file.

### /api/tag/pdf/{tag}
Runs all tests across test files with test tag. Render as html from pdf file

### /api/tag/cache/{tag}
Runs all tests across test files with test tag. Cache test results.

### /api/tag/failfast/{tag}
Runs all tests across test files with test tag. Stop testing if ANY error.

### /api/tag/failfast/query/{tag}
Runs all tests across test files with test tag. Stop testing if query fails.

### /api/tag/profile/{tag}
Runs all tests across test files with test tag. Order DESC by duration

### /api/tag/retry/{times}/{tag}
Runs all tests across test files with test tag. Retry failed tests.

### /api/index
Render README from Compliance CLI.

---

## To run

### Start services

Compatiable with `bash`, `powershell`, or `zsh`.

```bash
bash ./install.sh -prod
```

```text
./install.ps1 -prod
```

```zsh
zsh ./install.sh -prod
```

### Stop services

```bash
bash ./install.sh -t
```

```text
./install.ps1 -t
```

```zsh
zsh ./install.sh -t
```

### View frontend
[localhost](https://localhost)

### Health check
```bash
curl -ikL localhost/health
```

### Call API
```bash
curl -ikL localhost/api/data
```
---

## Toolbox

<div style="background: #6666; text-color: #0000">
<h2 style="text-align:center;">Docker / Kubernetes</h2>
<table style="width: 100%">
<tr>
<td><a href="toolbox/swarm/README.md">Docker Compose Swarm</a></td>
<td><a href="toolbox/kubernetes/README.md">Kubernetes</a></td>
<td><a href="toolbox/podman/README.md">Podman</a></td>
<td><a href="#">Production Run</a></td>
</tr>
</table>
</div>

<div style="background: #6666; text-color: #0000">
<h2 style="text-align:center;">Text Editors</h2>
<table style="width: 100%">
<tr>
<td><a href="toolbox/helix/README.md">Helix</a></td>
<td><a href="toolbox/sublime/README.md">Sublime Text</a></td>
<td><a href="toolbox/vim/README.md">Vim</a></td>
<td><a href="toolbox/vscode/README.md">VSCode</a></td>
</tr>
</table>
</div>

<div style="background: #6666; text-color: #0000">
<h2 style="text-align:center;">IDE</h2>
<table style="width: 100%">
<tr>
<td><a href="toolbox/eclipse/README.md">Eclipse</a></td>
</tr>
</table>
</div>

<div style="background: #6666; text-color: #0000">
<h2 style="text-align:center;">Security Scan</h2>
<table style="width: 100%">
<tr>
<td><a href="toolbox/trivy/README.md">Trivy</a></td>
</tr>
</table>
</div>

<div style="background: #6666; text-color: #0000">
<h2 style="text-align:center;">Test</h2>
<table style="width: 100%;">
<tr>
<td><a href="toolbox/playwright/README.md">Playwright</a></td>
<td><a href="toolbox/postman/README.md">Postman</a></td>
<td><a href="toolbox/prometheus/README.md">Prometheus</a></td>
<tr>
</table>
</div>

<div style="background: #6666; text-color: #0000">
<h2 style="text-align:center;">Log Analysis</h2>
<table style="width: 100%">
<tr>
<td><a href="toolbox/elk/README.md">ELK Stack</a></td>
<td><a href="toolbox/loki/README.md">Loki</a></td>
<td><a href="toolbox/splunk/README.md">Splunk</a></td>
</tr>
</table>
</div>

<div style="background: #6666; text-color: #0000">
<h2 style="text-align:center;">Virtual Test Machines</h2>
<p><i>These only work on Linux or Windows emmulating Linux</i></p>
<table style="width: 100%;">
<tr>
<td><a href="toolbox/macos/README.md">Mac Desktop</a></td>
<td><a href="toolbox/ubuntu/README.md">Ubuntu Desktop</a></td>
<td><a href="toolbox/ubuntu-server/README.md">Ubuntu Server</a></td>
<td><a href="toolbox/windows/README.md">Windows Desktop</a></td>
<td><a href="toolbox/windows-server/README.md">Windows Server</a></td>
</tr>
</table>
</div>


To view all availble options

```bash
bash ./install.sh -h
```

```text
./install.ps1 -h
```

```zsh
zsh ./install.sh -h
```
---

## Services

### Caddy
Reverse proxy with additional rate limit plugin. Manages self-signed ssl certificates.

### FastAPI
A python based api only gateway protected by docker secrets file. Being python based, can use `subprocess` function to make external calls to AQL platform applications.

### Frontend
A Python / React simple page that displays api data.

### BFF
A python BFF (backend for frontend) gateway protected by docker secrets file.

---

## Creating docker secrets
```bash
openssl rand -hex 32
```

---

## How docker secrets are shared
```text
             Docker secret
                  │
          ┌───────┴────────┐
          ▼                ▼
       Node.js           FastAPI
          │                │
          └── same key ────┘
```

---
## Network Flow

```text
                  PUBLIC
        ┌───────────┼───────────┐
        │           │           │
      Caddy      frontend     MinIO
        │                       │
        │                       │
        └───────────────────────┘

                  BACKEND
        ┌───────────┼───────────┐
        │           │           │
       Node      FastAPI       MinIO
```
---

## System Flow

```mermaid
flowchart TB
    %% Application Architecture
    node_0["Browser"]
    node_1["Frontend"]
    node_0 --> node_1
    node_2["Caddy"]
    node_1 --> node_2
    node_3["Node"]
    node_2 --> node_3
    node_4["FastAPI"]
    node_3 --> node_4
```

## Reference
This is a web implementation of a [CLI tool](https://github.com/bearddaniel80-netizen/compliance-public.git).