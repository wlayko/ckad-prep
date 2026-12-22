#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=cron-5
section "Manual run from the CronJob"
check  "Job etl-manual-run exists"                         exists $NS job/etl-manual-run
expect "created from the CronJob (instantiate: manual)"    "$(jp $NS job/etl-manual-run '{.metadata.annotations.cronjob\.kubernetes\.io/instantiate}')" "manual"
expect "etl-manual-run succeeded"                          "$(jp $NS job/etl-manual-run '{.status.succeeded}')" "1"
check  "etl.log contains the job output (ETL-RUN-OK)"      grep -q 'ETL-RUN-OK' "$QDATA/etl.log"
check  "etl.log contains rows=4211"                        grep -q 'rows=4211' "$QDATA/etl.log"
section "One-off Job"
expect "countdown completions = 2"                         "$(jp $NS job/countdown '{.spec.completions}')" "2"
expect "countdown parallelism = 1"                         "$(jp $NS job/countdown '{.spec.parallelism}')" "1"
expect "countdown backoffLimit = 1"                        "$(jp $NS job/countdown '{.spec.backoffLimit}')" "1"
kubectl -n $NS wait --for=condition=complete job/countdown --timeout=40s >/dev/null 2>&1
expect "countdown succeeded twice"                         "$(jp $NS job/countdown '{.status.succeeded}')" "2"
expect_match "countdown logs end with liftoff"             "$(kubectl -n $NS logs job/countdown 2>/dev/null)" 'liftoff'
summary
