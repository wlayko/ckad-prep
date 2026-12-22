# 09-cronjob — Schedule a five-minute backup

**Namespace:** `ckad25-09`

Create an active CronJob named `backup`. Run it every five minutes using
`busybox:1.36` and Pod restart policy `OnFailure`. Each execution must print
the line `backup done` and finish successfully. Validation runs a temporary
Job from your template, so you can grade immediately.
