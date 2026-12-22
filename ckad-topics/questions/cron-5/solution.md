# Solution — cron-5

```bash
# 1. run the CronJob now
kubectl -n cron-5 create job etl-manual-run --from=cronjob/nightly-etl
kubectl -n cron-5 wait --for=condition=complete job/etl-manual-run --timeout=60s

# 2. logs of a Job (kubectl picks one of its pods)
kubectl -n cron-5 logs job/etl-manual-run > /opt/ckad/cron-5/etl.log
cat /opt/ckad/cron-5/etl.log
```

```bash
# 3. one-off Job – generate, then add the Job fields
kubectl -n cron-5 create job countdown --image=busybox:1.36 --dry-run=client -o yaml \
  -- sh -c 'for i in 3 2 1; do echo $i; done; echo liftoff' > job.yaml
```

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: countdown
  namespace: cron-5
spec:
  completions: 2
  parallelism: 1
  backoffLimit: 1
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: countdown
        image: busybox:1.36
        command: ["sh", "-c", "for i in 3 2 1; do echo $i; done; echo liftoff"]
```

```bash
kubectl apply -f job.yaml
kubectl -n cron-5 get job countdown -w        # COMPLETIONS 2/2
kubectl -n cron-5 logs job/countdown
```

> Job specs (except a few fields like `parallelism`/`suspend`) are immutable – to change completions you must delete and recreate the Job.
