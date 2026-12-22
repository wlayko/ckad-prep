# cron-3 — CronJob-level controls: concurrencyPolicy, startingDeadlineSeconds, suspend, timeZone

**Namespace:** `cron-3`

The CronJob `db-backup` runs every minute and its Jobs overlap.

## Task

Modify the **existing** CronJob `db-backup`:

1. A new Job must **never start while the previous one is still running**.
2. Change the schedule to **01:30 every Monday**, interpreted in the time zone `Europe/Berlin`.
3. If a run cannot start within **60 seconds** of its scheduled time, skip that run.
4. **Suspend** the CronJob (no new runs until it is un-suspended).
5. Delete all Jobs that `db-backup` has created so far.
