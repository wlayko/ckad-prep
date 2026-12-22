#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=cron-3; CJ=cronjob/db-backup
expect "concurrencyPolicy = Forbid"        "$(jp $NS $CJ '{.spec.concurrencyPolicy}')" "Forbid"
expect "schedule = 30 1 * * 1"             "$(jp $NS $CJ '{.spec.schedule}' | sed 's/MON/1/I')" "30 1 * * 1"
expect "timeZone = Europe/Berlin"          "$(jp $NS $CJ '{.spec.timeZone}')" "Europe/Berlin"
expect "startingDeadlineSeconds = 60"      "$(jp $NS $CJ '{.spec.startingDeadlineSeconds}')" "60"
expect "suspend = true"                    "$(jp $NS $CJ '{.spec.suspend}')" "true"
expect "no Jobs left in namespace cron-3"  "$(kubectl -n $NS get jobs --no-headers 2>/dev/null | wc -l | tr -d ' ')" "0"
summary
