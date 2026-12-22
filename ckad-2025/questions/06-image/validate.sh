#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

engine=$(cat "$WORK/engine") || die "Run setup first."
[[ "$engine" == docker || "$engine" == podman ]] || die "Invalid engine in exercise state."
image_id() { "$engine" image inspect "$1" | jq -er '.[0] | .Id // .ID'; }
local_id=$(image_id myapp:v1) || local_id=
registry_id=$(image_id registry.local/myapp:v1) || registry_id=
check "myapp:v1 exists" test -n "$local_id"
check "Registry tag matches myapp:v1" test "${registry_id:-missing}" = "$local_id"
runs_app() {
  local output expected
  expected=$(cat "$WORK/app/release.txt") && output=$("$engine" run --rm --network none myapp:v1) && [[ "$output" == "$expected" ]]
}
if [[ -n "$local_id" ]]; then check "Built image runs the supplied application" runs_app
else check "Built image runs the supplied application" false; fi
check "Archive contains the tagged image and its layers" python3 "$(dirname "$0")/archive.py" "$WORK/myapp.tar" "$registry_id"
score
