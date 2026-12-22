#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=cron-2; CJ=cronjob/report-gen
J='{.spec.jobTemplate.spec'
check  "CronJob report-gen exists"                 exists $NS $CJ
expect "schedule = 0 2 * * *"                      "$(jp $NS $CJ '{.spec.schedule}')" "0 2 * * *"
expect "completions = 6 (Job level)"               "$(jp $NS $CJ "$J.completions}")" "6"
expect "parallelism = 3 (Job level)"               "$(jp $NS $CJ "$J.parallelism}")" "3"
expect "backoffLimit = 2 (Job level)"              "$(jp $NS $CJ "$J.backoffLimit}")" "2"
expect "activeDeadlineSeconds = 120 (Job level)"   "$(jp $NS $CJ "$J.activeDeadlineSeconds}")" "120"
expect "ttlSecondsAfterFinished = 300 (Job level)" "$(jp $NS $CJ "$J.ttlSecondsAfterFinished}")" "300"
expect "restartPolicy = Never (Pod level)"         "$(jp $NS $CJ "$J.template.spec.restartPolicy}")" "Never"
expect "container name = report"                   "$(jp $NS $CJ "$J.template.spec.containers[0].name}")" "report"
expect_match "command echoes 'generating report'"  "$(jp $NS $CJ "$J.template.spec.containers[0].command} $J.template.spec.containers[0].args}")" 'generating report'
summary
