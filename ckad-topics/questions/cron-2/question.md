# cron-2 — Job-template fields: completions, parallelism, backoffLimit, deadlines, TTL

**Namespace:** `cron-2`

## Task

Create a CronJob named `report-gen` in namespace `cron-2` that runs **every day at 02:00**.
Container `report`, image `busybox:1.36`, command `sh -c "echo generating report; sleep 5"`.

Every Job created by the CronJob must:

- need **6** successfully completed Pods, running at most **3 Pods in parallel**
- be retried at most **2** times before it is marked failed
- be terminated if it runs longer than **120 seconds**
- be deleted automatically **300 seconds** after it finished
- never restart a failed container in place (failed Pods are replaced by new Pods)
