#!/usr/bin/env bash
# OPTIONAL: installs the ingress-nginx controller (bare-metal / NodePort flavour) so that the
# Ingress questions can also be tested end-to-end with curl. Without it, Ingress questions are
# graded on the object spec only.
set -euo pipefail
VERSION="${INGRESS_NGINX_VERSION:-controller-v1.12.1}"
URL="https://raw.githubusercontent.com/kubernetes/ingress-nginx/${VERSION}/deploy/static/provider/baremetal/deploy.yaml"
echo "Installing ingress-nginx ${VERSION} …"
kubectl apply -f "$URL" >/dev/null
kubectl -n ingress-nginx rollout status deploy/ingress-nginx-controller --timeout=300s
kubectl -n ingress-nginx get svc ingress-nginx-controller
echo
echo "Test an Ingress with:  curl -H 'Host: <host>' http://\$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')/<path>"
