#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

engine=
for candidate in docker podman; do
  if command -v "$candidate" >/dev/null && "$candidate" info >/dev/null 2>&1; then engine=$candidate; break; fi
done
[[ -n "$engine" ]] || die "Install/start Podman or Docker on this node, then rerun setup (see README)."
for tag in myapp:v1 registry.local/myapp:v1; do
  if "$engine" image inspect "$tag" >/dev/null 2>&1; then die "Image tag $tag already exists. Use a fresh playground or clean up the previous exercise."; fi
done
mkdir -p "$LAB/work"
mkdir "$WORK" || die "Work directory already exists: $WORK"
echo "$engine" > "$WORK/engine"
mkdir "$WORK/app"
printf 'practice-build-%s-%s\n' "$RANDOM" "$RANDOM" > "$WORK/app/release.txt"
cat > "$WORK/app/Dockerfile" <<'DOCKERFILE'
FROM docker.io/library/busybox:1.36
COPY release.txt /release.txt
CMD ["cat", "/release.txt"]
DOCKERFILE
echo "Engine: $engine. Context: $WORK/app"
