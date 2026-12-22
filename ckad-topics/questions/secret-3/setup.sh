#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns secret-3
make_qdata
cat > "$QDATA/credentials.json" <<'EOF'
{"client_id":"ckad-app","client_secret":"cs-41b8e0d7"}
EOF
cat > "$QDATA/ca.pem" <<'EOF'
-----BEGIN CERTIFICATE-----
MIIBszCCAVmgAwIBAgIUQ0tBRC1QUkFDVElDRS1DQS0wMDAxMAoGCCqGSM49BAMC
Q0tBRCBwcmFjdGljZSBDQSAtIG5vdCBhIHJlYWwgY2VydGlmaWNhdGU=
-----END CERTIFICATE-----
EOF
setup_done
