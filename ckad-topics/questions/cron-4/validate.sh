#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=cron-4; CJ=cronjob/metrics-push
J='{.spec.jobTemplate.spec'
check  "fixed file applies cleanly (server dry-run)"   kubectl apply --dry-run=server -f "$QDATA/cronjob.yaml"
check  "CronJob metrics-push exists"                  exists $NS $CJ
expect_match "schedule = every 10 minutes"            "$(jp $NS $CJ '{.spec.schedule}')" '^(\*/10|0,10,20,30,40,50|0-59/10) \* \* \* \*$'
expect "successfulJobsHistoryLimit = 2 (CronJob spec)" "$(jp $NS $CJ '{.spec.successfulJobsHistoryLimit}')" "2"
expect "backoffLimit = 3 (jobTemplate.spec)"          "$(jp $NS $CJ "$J.backoffLimit}")" "3"
expect "completions = 3 (jobTemplate.spec)"           "$(jp $NS $CJ "$J.completions}")" "3"
expect "restartPolicy = Never (pod template)"         "$(jp $NS $CJ "$J.template.spec.restartPolicy}")" "Never"
expect "container pusher / busybox:1.36"              "$(jp $NS $CJ "$J.template.spec.containers[0].name}/$J.template.spec.containers[0].image}")" "pusher/busybox:1.36"
summary
