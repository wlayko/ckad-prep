#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_cengine
make_qdata
E=$(cengine)
$E rm -f legacy-test >/dev/null 2>&1 || true
mkdir -p "$QDATA/.build"
cat > "$QDATA/.build/Containerfile" <<'EOF'
FROM docker.io/library/busybox:1.36
RUN mkdir -p /www && echo "legacy-app v3 says hello" > /www/index.html
EXPOSE 8080
CMD ["httpd", "-f", "-p", "8080", "-h", "/www"]
EOF
info "Building legacy-app:latest …"
$E build -q -t legacy-app:latest -f "$QDATA/.build/Containerfile" "$QDATA/.build" >/dev/null
rm -rf "$QDATA/.build"
setup_done
