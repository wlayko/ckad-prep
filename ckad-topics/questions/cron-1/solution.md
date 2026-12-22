# Solution — cron-1

```bash
kubectl -n cron-1 create cronjob log-cleaner --image=busybox:1.36 --schedule="*/15 * * * *" \
  --dry-run=client -o yaml -- /bin/sh -c "echo cleaning logs; date" > cj.yaml
```

Edit `cj.yaml`: history limits go on the **CronJob** spec, `restartPolicy` on the **Pod** template.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: log-cleaner
  namespace: cron-1
spec:
  schedule: "*/15 * * * *"            # CronJob level
  successfulJobsHistoryLimit: 5       # CronJob level
  failedJobsHistoryLimit: 2           # CronJob level
  jobTemplate:
    spec:                             # Job level (completions, parallelism, backoffLimit…)
      template:
        spec:                         # Pod level
          restartPolicy: OnFailure
          containers:
          - name: cleaner
            image: busybox:1.36
            command: ["/bin/sh", "-c", "echo cleaning logs; date"]
```

```bash
kubectl apply -f cj.yaml
kubectl -n cron-1 get cronjob log-cleaner
```

**Cheat sheet – which level?**

| Level | Path | Fields |
|---|---|---|
| CronJob | `spec` | `schedule`, `timeZone`, `concurrencyPolicy`, `suspend`, `startingDeadlineSeconds`, `successfulJobsHistoryLimit`, `failedJobsHistoryLimit` |
| Job | `spec.jobTemplate.spec` | `completions`, `parallelism`, `backoffLimit`, `activeDeadlineSeconds`, `ttlSecondsAfterFinished`, `completionMode` |
| Pod | `spec.jobTemplate.spec.template.spec` | `restartPolicy` (Never/OnFailure), `containers`, `volumes`, `serviceAccountName` |

`kubectl explain cronjob.spec`, `kubectl explain cronjob.spec.jobTemplate.spec --recursive | less`
