#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=cron-1; CJ=cronjob/log-cleaner
P='{.spec.jobTemplate.spec.template.spec'
check  "CronJob log-cleaner exists"                exists $NS $CJ
expect_match "schedule = every 15 minutes"         "$(jp $NS $CJ '{.spec.schedule}')" '^(\*/15|0,15,30,45|0-59/15) \* \* \* \*$'
expect "successfulJobsHistoryLimit = 5 (CronJob level)" "$(jp $NS $CJ '{.spec.successfulJobsHistoryLimit}')" "5"
expect "failedJobsHistoryLimit = 2 (CronJob level)"     "$(jp $NS $CJ '{.spec.failedJobsHistoryLimit}')" "2"
expect "restartPolicy = OnFailure (Pod template)"       "$(jp $NS $CJ "$P.restartPolicy}")" "OnFailure"
expect "container name = cleaner"                       "$(jp $NS $CJ "$P.containers[0].name}")" "cleaner"
expect "image = busybox:1.36"                           "$(jp $NS $CJ "$P.containers[0].image}")" "busybox:1.36"
expect_match "command runs 'echo cleaning logs; date'"  "$(jp $NS $CJ "$P.containers[0].command} $P.containers[0].args}")" 'echo cleaning logs; ?date'
summary
