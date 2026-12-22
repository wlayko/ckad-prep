# cron-5 — Jobs: trigger a CronJob now, read the logs, create a one-off Job

**Namespace:** `cron-5`

CronJob `nightly-etl` runs at 03:00 every night.

## Task

1. Without waiting for the schedule, create a Job named `etl-manual-run` **from the CronJob** `nightly-etl`
   and wait until it has completed.
2. Save the logs of that Job to `/opt/ckad/cron-5/etl.log`.
3. Create a one-off Job named `countdown` (image `busybox:1.36`) that runs
   `sh -c 'for i in 3 2 1; do echo $i; done; echo liftoff'`, needs **2** successful completions,
   runs **1** Pod at a time and is retried at most **1** time. Make sure it completes.
