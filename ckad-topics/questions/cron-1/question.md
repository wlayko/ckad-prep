# cron-1 — Create a CronJob (schedule, history limits, restartPolicy)

**Namespace:** `cron-1`

## Task

Create a CronJob named `log-cleaner` in namespace `cron-1`:

- runs **every 15 minutes**
- container name `cleaner`, image `busybox:1.36`, command: `/bin/sh -c "echo cleaning logs; date"`
- keeps the **last 5 successful** and the **last 2 failed** Jobs
- Pods are restarted only **on failure**
