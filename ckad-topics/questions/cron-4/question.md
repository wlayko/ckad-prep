# cron-4 — Fix a broken CronJob manifest (fields at the wrong level)

**Namespace:** `cron-4`

A colleague wrote `/opt/ckad/cron-4/cronjob.yaml`, but `kubectl apply` rejects it.

## Task

Fix the file **in place** and create the CronJob from it. The intended configuration is:

| Setting | Value |
|---|---|
| name | `metrics-push` (namespace `cron-4`) |
| schedule | every 10 minutes |
| keep successful Job history | 2 |
| Job retries before failure | 3 |
| completions per Job | 3 |
| Pod restart policy | `Never` |
| container | name `pusher`, image `busybox:1.36`, command `sh -c "echo pushing metrics"` |

Tip: `kubectl explain cronjob.spec.jobTemplate.spec`
