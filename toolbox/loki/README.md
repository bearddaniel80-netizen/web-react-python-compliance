# loki

[Back to main](../../README.md)

## Description
Loki is an open-source log aggregation system from Grafana Labs, designed to be cost-effective and simple to operate. Unlike Elasticsearch, it indexes only a small set of labels (such as app, host, or namespace) rather than the full text of every log line, which keeps storage and resource costs low. It pairs naturally with Grafana for querying (using the LogQL language) and with Promtail or Grafana Alloy for shipping logs, and it follows the same label-based model as Prometheus. Teams choose it as a lighter-weight alternative to the ELK Stack, especially in Kubernetes environments.
---

## How to run

Compatiable with `bash` or `zsh`.

```bash
bash ./install.sh -loki
```

```zsh
zsh ./install.sh -loki
```

[Dashboard](http://localhost:3000)

---

## Login

Username:
```text
admin
```

Password:
```text
admin
```

---

## Sample Query

```text
{container_name="bff"}
{job="docker"} |= "ERROR"
{container_name=~"*bff*"} | json | level="ERROR"
```
