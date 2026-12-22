# Solution — cron-3

```bash
kubectl -n cron-3 edit cronjob db-backup
```

```yaml
spec:
  schedule: "30 1 * * 1"            # minute=30 hour=1 any day-of-month any month Monday(1)
  timeZone: "Europe/Berlin"
  concurrencyPolicy: Forbid         # Allow (default) | Forbid (skip new run) | Replace (kill old, start new)
  startingDeadlineSeconds: 60
  suspend: true
  jobTemplate:
    ...
```

Or with patches:

```bash
kubectl -n cron-3 patch cronjob db-backup --type=merge -p \
  '{"spec":{"schedule":"30 1 * * 1","timeZone":"Europe/Berlin","concurrencyPolicy":"Forbid","startingDeadlineSeconds":60,"suspend":true}}'

# delete the Jobs it already created (their Pods are deleted with them)
kubectl -n cron-3 get jobs
kubectl -n cron-3 delete jobs --all
```

**Notes**
- `suspend: true` does not stop Jobs that are already running – that is why you delete them.
- Do not put `CRON_TZ=` / `TZ=` inside `schedule`; use the `timeZone` field (GA since v1.27).
- Cron fields: `minute hour day-of-month month day-of-week` – `crontab.guru` logic, Sunday = 0.
