#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

[[ -d "$WORK" ]] || exit 0
if [[ -f "$WORK/engine" ]]; then
  engine=$(cat "$WORK/engine")
  [[ "$engine" == docker || "$engine" == podman ]] || die "Invalid engine in exercise state."
  "$engine" info >/dev/null
  for tag in registry.local/myapp:v1 myapp:v1; do
    if "$engine" image inspect "$tag" >/dev/null 2>&1; then "$engine" image rm "$tag"; fi
  done
fi
rm -f "$WORK"/{engine,myapp.tar} "$WORK/app"/{release.txt,Dockerfile}
if [[ -d "$WORK/app" ]]; then rmdir "$WORK/app"; fi
rmdir "$WORK"
