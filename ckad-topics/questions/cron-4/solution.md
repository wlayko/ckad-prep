# Solution — cron-4

Read the errors first – they name the bad paths:

```bash
kubectl apply -f /opt/ckad/cron-4/cronjob.yaml
# Error … unknown field "spec.backoffLimit", unknown field "spec.jobTemplate.successfulJobsHistoryLimit",
#         unknown field "spec.jobTemplate.spec.template.spec.completions"
```

Five bugs:

1. `schedule` has only 4 fields → `"*/10 * * * *"`
2. `backoffLimit` is a **Job** field → `spec.jobTemplate.spec.backoffLimit`
3. `successfulJobsHistoryLimit` is a **CronJob** field → `spec.successfulJobsHistoryLimit`
4. `completions` is a **Job** field → `spec.jobTemplate.spec.completions`
5. `restartPolicy: Always` is not allowed for Jobs → `Never`

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: metrics-push
  namespace: cron-4
spec:
  schedule: "*/10 * * * *"
  successfulJobsHistoryLimit: 2
  jobTemplate:
    spec:
      backoffLimit: 3
      completions: 3
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: pusher
            image: busybox:1.36
            command: ["sh", "-c", "echo pushing metrics"]
```

```bash
kubectl apply -f /opt/ckad/cron-4/cronjob.yaml
kubectl explain cronjob.spec.jobTemplate.spec | less     # what is allowed at this level
```
