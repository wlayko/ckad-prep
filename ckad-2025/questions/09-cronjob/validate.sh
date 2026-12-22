#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

check "Active five-minute schedule" spec cronjob/backup '
  .spec.schedule == "*/5 * * * *" and (.spec.suspend // false) == false'
check "Backup uses BusyBox and OnFailure" spec cronjob/backup '
  .spec.jobTemplate.spec.template.spec | .restartPolicy == "OnFailure" and any(.containers[]; .image == "busybox:1.36")'
run_backup() (
  set -o pipefail
  job="grade-backup-$RANDOM-$RANDOM"
  k create job "$job" --from=cronjob/backup || return 1
  trap 'k delete job "$job" --ignore-not-found --wait=false >&2' EXIT
  k wait --for=condition=complete "job/$job" --timeout=100s &&
    k logs "job/$job" --all-containers | grep -Fx 'backup done'
)
check "A Job from the template completes and logs backup done" run_backup
score
