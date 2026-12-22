# secctx-5 — Troubleshoot: hardened Deployment does not start

**Namespace:** `secctx-5`

The security team hardened Deployment `reporter`, and now its Pods do not run.

## Task

Fix Deployment `reporter` so that all replicas run, **without removing** any existing security setting
(`runAsNonRoot: true` and `readOnlyRootFilesystem: true` must stay):

- the container must run as user ID **`1000`**
- the application writes its report to `/tmp/report.txt` – provide a writable `/tmp` using an `emptyDir` volume named `tmp`
