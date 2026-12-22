#!/usr/bin/env bash
# Packs this repo into ONE self-extracting script: dist/ckad-prep-install.sh
# Use it when you do not want to use git on the playground:
#   - upload dist/ckad-prep-install.sh somewhere (e.g. a secret GitHub gist) and on the playground run
#       curl -sL <raw-url> | bash
#   - or open it, copy everything and paste it into the playground terminal.
# It extracts to ~/ckad-prep and contains every practice set (ckad-topics/, ckad-2025/, ...).
# Rebuild it after every change: it is a snapshot, not a link.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$ROOT/dist"
OUT="$ROOT/dist/ckad-prep-install.sh"
{
  echo '#!/usr/bin/env bash'
  echo 'set -e; mkdir -p ~/ckad-prep'
  echo "base64 -d <<'__CKAD_BUNDLE__' | tar -xz -C ~/ckad-prep"
  COPYFILE_DISABLE=1 tar --no-xattrs -C "$ROOT" --exclude=./dist --exclude=.git --exclude=.DS_Store \
    --exclude='./*/work' -czf - . | openssl base64
  echo '__CKAD_BUNDLE__'
  echo 'cd ~/ckad-prep && chmod +x ckad.sh tools/*.sh */ckad.sh */tools/*.sh */questions/*/*.sh 2>/dev/null || true'
  echo 'echo "Extracted to ~/ckad-prep  ->  cd ~/ckad-prep && ./ckad.sh preflight"'
} > "$OUT"
chmod +x "$OUT"
echo "Created $OUT ($(wc -c < "$OUT" | tr -d ' ') bytes)"
