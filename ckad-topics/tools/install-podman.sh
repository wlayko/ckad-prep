#!/usr/bin/env bash
# Installs podman on the playground node (Ubuntu/Debian via apt, RHEL-likes via dnf/yum).
set -euo pipefail
if command -v podman >/dev/null 2>&1; then echo "podman already installed: $(podman --version)"; exit 0; fi
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
if command -v apt-get >/dev/null 2>&1; then
  $SUDO apt-get update -qq
  DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -qq podman >/dev/null
elif command -v dnf >/dev/null 2>&1; then
  $SUDO dnf install -y -q podman
elif command -v yum >/dev/null 2>&1; then
  $SUDO yum install -y -q podman
else
  echo "No supported package manager found – install podman manually." >&2; exit 1
fi
# allow short image names like "busybox:1.36" to resolve to Docker Hub
CONF=/etc/containers/registries.conf
if [ -f "$CONF" ] && ! grep -Eq '^[[:space:]]*unqualified-search-registries' "$CONF"; then
  echo 'unqualified-search-registries = ["docker.io"]' | $SUDO tee -a "$CONF" >/dev/null
elif [ ! -f "$CONF" ]; then
  $SUDO mkdir -p /etc/containers
  echo 'unqualified-search-registries = ["docker.io"]' | $SUDO tee "$CONF" >/dev/null
fi
echo "Installed: $(podman --version)"
