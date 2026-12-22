#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns init-4
MINOR=$(kubectl version -o json 2>/dev/null | grep -A8 serverVersion | grep '"minor"' | grep -Eo '[0-9]+' | head -1 || true)
[ -n "$MINOR" ] && [ "$MINOR" -lt 29 ] && warn "Server is 1.$MINOR – native sidecars need >= 1.29 (beta) / 1.33 (GA)."
setup_done
