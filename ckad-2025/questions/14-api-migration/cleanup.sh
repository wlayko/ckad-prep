#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

delete_namespace
rm -f "$WORK/legacy.yaml"
if [[ -d "$WORK" ]]; then rmdir "$WORK"; fi
