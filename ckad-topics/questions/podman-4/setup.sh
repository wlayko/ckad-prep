#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_cengine
make_qdata
E=$(cengine)
mkdir -p "$QDATA/.src" "$QDATA/build"
cat > "$QDATA/.src/Containerfile" <<'EOF'
FROM docker.io/library/busybox:1.36
LABEL org.opencontainers.image.version="7.4.2" org.opencontainers.image.title="mystery-tool"
ENV TOOL_HOME=/opt/tool
CMD ["sh", "-c", "echo mystery-tool"]
EOF
$E build -q -t mystery-tool:7.4 -f "$QDATA/.src/Containerfile" "$QDATA/.src" >/dev/null
$E save -o "$QDATA/mystery.tar" mystery-tool:7.4 >/dev/null
$E rmi -f mystery-tool:7.4 mystery-tool:7.5 >/dev/null 2>&1 || true
rm -rf "$QDATA/.src"
cat > "$QDATA/build/Containerfile" <<'EOF'
ARG BASE_TAG=latest
FROM mystery-tool:${BASE_TAG}
ARG RELEASE=dev
LABEL org.opencontainers.image.version=${RELEASE}
ENV RELEASE=${RELEASE}
EOF
setup_done
