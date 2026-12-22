# Solution — cron-2

```bash
kubectl -n cron-2 create cronjob report-gen --image=busybox:1.36 --schedule="0 2 * * *" \
  --dry-run=client -o yaml -- sh -c "echo generating report; sleep 5" > cj.yaml
```

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: report-gen
  namespace: cron-2
spec:
  schedule: "0 2 * * *"                 # minute hour day-of-month month day-of-week
  jobTemplate:
    spec:
      completions: 6
      parallelism: 3
      backoffLimit: 2
      activeDeadlineSeconds: 120
      ttlSecondsAfterFinished: 300
      template:
        spec:
          restartPolicy: Never           # "never restart in place" → new Pod per retry
          containers:
          - name: report
            image: busybox:1.36
            command: ["sh", "-c", "echo generating report; sleep 5"]
```

Test it without waiting for 02:00:

```bash
kubectl -n cron-2 create job report-test --from=cronjob/report-gen
kubectl -n cron-2 get pods -w            # 3 at a time, 6 in total
kubectl -n cron-2 get job report-test    # COMPLETIONS 6/6
kubectl -n cron-2 delete job report-test
```

**Gotchas**
- `activeDeadlineSeconds` also exists on the Pod spec – here the task means the **Job** (`jobTemplate.spec`).
- With `restartPolicy: OnFailure` the kubelet restarts the container in the same Pod; with `Never` the Job controller creates a new Pod.
- Placing a field at the wrong level → `kubectl apply` fails with `unknown field "spec.jobTemplate.spec.template.spec.completions"`.
