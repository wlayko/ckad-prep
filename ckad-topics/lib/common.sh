#!/usr/bin/env bash
# shellcheck disable=SC2034
# =============================================================================
# lib/common.sh — helpers shared by every question's setup / validate / cleanup
#
# Every question script starts with:
#     source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
#
# After sourcing you get:
#   $Q       question id (= the question's folder name, e.g. secret-1)
#   $QDATA   per-question data folder on this machine (/opt/ckad/<id>)
# =============================================================================

CKAD_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CKAD_ROOT="$(cd "$CKAD_LIB_DIR/.." && pwd)"
CKAD_DATA="${CKAD_DATA:-/opt/ckad}"
PROBE_IMAGE="${PROBE_IMAGE:-busybox:1.36}"

_ckad_caller="${BASH_SOURCE[1]:-$0}"
Q="$(basename "$(cd "$(dirname "$_ckad_caller")" && pwd)")"
QDATA="$CKAD_DATA/$Q"

# ---------------------------------------------------------------- output -----
if { [ -t 1 ] || [ -n "${CKAD_COLOR:-}" ]; } && [ -z "${NO_COLOR:-}" ]; then
  C_RED=$'\033[31m'; C_GRN=$'\033[32m'; C_YLW=$'\033[33m'; C_BLU=$'\033[36m'
  C_BLD=$'\033[1m';  C_DIM=$'\033[2m';  C_RST=$'\033[0m'
else
  C_RED=""; C_GRN=""; C_YLW=""; C_BLU=""; C_BLD=""; C_DIM=""; C_RST=""
fi

info() { printf '%s[i]%s %s\n' "$C_BLU" "$C_RST" "$*"; }
ok()   { printf '%s[✓]%s %s\n' "$C_GRN" "$C_RST" "$*"; }
warn() { printf '%s[!]%s %s\n' "$C_YLW" "$C_RST" "$*" >&2; }
die()  { printf '%s[x]%s %s\n' "$C_RED" "$C_RST" "$*" >&2; exit 1; }

# ---------------------------------------------------------------- setup ------
setup_begin()   { printf '%s==> Setting up %s%s\n' "$C_BLD" "$Q" "$C_RST"; }
setup_done()    { ok "Environment for $Q is ready."; }
cleanup_begin() { printf '%s==> Cleaning up %s%s\n' "$C_BLD" "$Q" "$C_RST"; }
cleanup_done()  { ok "$Q removed from the cluster."; }

# create /opt/ckad/<id> (uses sudo only if needed)
make_qdata() {
  if ! mkdir -p "$QDATA" 2>/dev/null; then
    sudo mkdir -p "$QDATA" && sudo chown -R "$(id -u):$(id -g)" "$CKAD_DATA"
  fi
}
remove_qdata() { rm -rf "$QDATA" 2>/dev/null || sudo rm -rf "$QDATA"; }

# ensure_ns ns [ns...] — create namespaces (waits if an old copy is still terminating)
ensure_ns() {
  local ns i
  for ns in "$@"; do
    for i in $(seq 1 90); do
      [ "$(kubectl get ns "$ns" -o jsonpath='{.status.phase}' 2>/dev/null)" = "Terminating" ] || break
      [ "$i" = 1 ] && info "waiting for old namespace $ns to finish terminating…"
      sleep 2
    done
    kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
    kubectl label namespace "$ns" ckad-prep=true --overwrite >/dev/null
  done
}

# delete_ns ns [ns...] — delete namespaces and wait for them to disappear
delete_ns() {
  local ns
  for ns in "$@"; do
    kubectl delete namespace "$ns" --ignore-not-found --wait=true --timeout=180s >/dev/null 2>&1 \
      || warn "namespace $ns is still terminating (that is fine, it will go away)"
  done
}

kapply() { kubectl apply -f - >/dev/null; }

# delete_pvs_of_ns ns — delete PersistentVolumes that were bound to claims in <ns>
delete_pvs_of_ns() {
  local pv
  for pv in $(kubectl get pv -o jsonpath="{range .items[?(@.spec.claimRef.namespace==\"$1\")]}{.metadata.name}{\" \"}{end}" 2>/dev/null); do
    kubectl delete pv "$pv" --wait=false >/dev/null 2>&1
  done
}

# web_pod ns name "k=v,k2=v2" port "text"  -> busybox Pod serving <text> over HTTP on <port>
web_pod() {
  kubectl -n "$1" run "$2" --image=busybox:1.36 --labels="$3" --port="$4" --command -- \
    sh -c "mkdir -p /www && echo '$5' > /www/index.html && httpd -f -p $4 -h /www" >/dev/null
}
# version_yaml ns name replicas version "k: v, k2: v2"
#   -> prints a Deployment manifest whose pods answer "version: <version> host: <pod>" on port 8080
version_yaml() {
  cat <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $2
  namespace: $1
spec:
  replicas: $3
  selector:
    matchLabels: {$5}
  template:
    metadata:
      labels: {$5}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        env:
        - name: VERSION
          value: "$4"
        command:
        - sh
        - -c
        - 'mkdir -p /www && echo "version: \$VERSION host: \$HOSTNAME" > /www/index.html && httpd -f -p 8080 -h /www'
        ports:
        - containerPort: 8080
EOF
}
# sample_versions ns url [n] -> one "version: …" line per request, from a temporary pod
sample_versions() {
  run_probe "$1" "" sh -c "for i in \$(seq 1 ${3:-30}); do wget -qO- -T 2 $2; done" | grep -o 'version: [^ ]*'
}

# sleep_pod ns name "k=v"  -> busybox Pod that just sleeps (a client with wget/nslookup)
sleep_pod() {
  kubectl -n "$1" run "$2" --image=busybox:1.36 --labels="$3" --command -- sleep 86400 >/dev/null
}

wait_deploy() {
  kubectl -n "$1" rollout status "deploy/$2" --timeout="${3:-180s}" >/dev/null 2>&1 \
    || warn "deployment $1/$2 is not ready yet (slow image pull?) – continuing"
}
wait_pod() {
  kubectl -n "$1" wait --for=condition=Ready "pod/$2" --timeout="${3:-180s}" >/dev/null 2>&1 \
    || warn "pod $1/$2 is not ready yet – continuing"
}

# container engine (podman preferred, docker accepted)
cengine() {
  if command -v podman >/dev/null 2>&1; then echo podman
  elif command -v docker >/dev/null 2>&1; then echo docker
  fi
}
ensure_cengine() {
  [ -n "$(cengine)" ] && return 0
  warn "Neither podman nor docker found – installing podman…"
  bash "$CKAD_ROOT/tools/install-podman.sh" || die "Could not install podman. Install podman (or docker) and re-run."
}

# rancher local-path provisioner (used by the dynamic-provisioning questions)
ensure_local_path() {
  if kubectl get deploy -A 2>/dev/null | grep -q local-path-provisioner; then return 0; fi
  bash "$CKAD_ROOT/tools/install-local-path.sh" || die "Could not install the local-path provisioner."
}

# ------------------------------------------------------------- validation ----
PASS=0; FAIL=0

validate_begin() { printf '%s==> Validating %s%s\n' "$C_BLD" "$Q" "$C_RST"; }
section()        { printf '%s -- %s%s\n' "$C_DIM" "$*" "$C_RST"; }
pass() { PASS=$((PASS+1)); printf '  %sPASS%s  %s\n' "$C_GRN" "$C_RST" "$*"; }
fail() { FAIL=$((FAIL+1)); printf '  %sFAIL%s  %s\n' "$C_RED" "$C_RST" "$*"; }
skip() { printf '  %sSKIP%s  %s\n' "$C_YLW" "$C_RST" "$*"; }

# check "description" command...      -> PASS if the command succeeds
check()     { local d="$1"; shift; if "$@" >/dev/null 2>&1; then pass "$d"; else fail "$d"; fi; }
# check_not "description" command...  -> PASS if the command fails
check_not() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then fail "$d"; else pass "$d"; fi; }

# expect "description" actual expected
expect() {
  if [ "$2" = "$3" ]; then pass "$1"
  else fail "$1 ${C_DIM}(expected: '$3', got: '${2:-<empty>}')${C_RST}"; fi
}
# expect_match "description" actual extended-regex
expect_match() {
  if printf '%s' "$2" | grep -Eq -- "$3"; then pass "$1"
  else fail "$1 ${C_DIM}(got: '${2:-<empty>}')${C_RST}"; fi
}
# expect_no_match "description" actual extended-regex
expect_no_match() {
  if printf '%s' "$2" | grep -Eq -- "$3"; then fail "$1 ${C_DIM}(got: '$2')${C_RST}"
  else pass "$1"; fi
}
# expect_has "description" "space separated list" item
expect_has() {
  case " $(echo $2) " in
    *" $3 "*) pass "$1" ;;
    *) fail "$1 ${C_DIM}(missing '$3' in: '${2:-<empty>}')${C_RST}" ;;
  esac
}
# expect_set "description" "a b c" "c b a"   (order/duplicates ignored)
_sorted() { printf '%s\n' $* | sed '/^$/d' | sort -u | tr '\n' ' ' | sed 's/ $//'; }
expect_set() { expect "$1" "$(_sorted "$2")" "$(_sorted "$3")"; }
# expect_ge "description" actual minimum
expect_ge() {
  if [ "${2:-0}" -ge "$3" ] 2>/dev/null; then pass "$1"
  else fail "$1 ${C_DIM}(expected >= $3, got: '${2:-0}')${C_RST}"; fi
}

# jp ns kind/name jsonpath   |   jpc kind/name jsonpath (cluster scoped)
jp()  { kubectl -n "$1" get "$2" -o jsonpath="$3" 2>/dev/null; }
jpc() { kubectl get "$1" -o jsonpath="$2" 2>/dev/null; }
exists()  { kubectl -n "$1" get "$2" >/dev/null 2>&1; }
cexists() { kubectl get "$1" >/dev/null 2>&1; }

# secret_val ns secret key  -> decoded value (key may contain dots)
secret_val() {
  local k="${3//./\\.}"
  kubectl -n "$1" get secret "$2" -o jsonpath="{.data.$k}" 2>/dev/null | base64 -d 2>/dev/null
}

# file_text path -> content without CR and trailing blank lines
file_text() { [ -f "$1" ] && tr -d '\r' < "$1" | sed -e 's/[[:space:]]*$//'; }

# quantities -> millicores / bytes, so "0.5" == "500m" and "1Gi" == "1024Mi"
cpu_m() {
  awk -v q="$1" 'BEGIN{ if (q=="") exit;
    if (q ~ /m$/) { sub(/m$/,"",q); printf "%d", q } else printf "%d", q*1000 }'
}
mem_b() {
  awk -v q="$1" 'BEGIN{ if (q=="") exit; n=q; u="";
    if (match(q,/[A-Za-z]+$/)) { u=substr(q,RSTART); n=substr(q,1,RSTART-1) }
    f["Ki"]=1024; f["Mi"]=1048576; f["Gi"]=1073741824; f["Ti"]=1099511627776;
    f["k"]=1000; f["K"]=1000; f["M"]=1000000; f["G"]=1000000000; f["T"]=1000000000000; f["m"]=0.001; f[""]=1;
    printf "%.0f", n*f[u] }'
}
expect_cpu() { if [ -n "$2" ] && [ "$(cpu_m "$2")" = "$(cpu_m "$3")" ]; then pass "$1"; else fail "$1 ${C_DIM}(expected: $3, got: '${2:-<empty>}')${C_RST}"; fi; }
expect_mem() { if [ -n "$2" ] && [ "$(mem_b "$2")" = "$(mem_b "$3")" ]; then pass "$1"; else fail "$1 ${C_DIM}(expected: $3, got: '${2:-<empty>}')${C_RST}"; fi; }

# deploy_ready ns name -> all replicas updated + available, no leftovers
deploy_ready() {
  kubectl -n "$1" rollout status "deploy/$2" --timeout="${WAIT:-30s}" >/dev/null 2>&1
  local spec avail upd tot
  spec=$(jp "$1" "deploy/$2" '{.spec.replicas}')
  avail=$(jp "$1" "deploy/$2" '{.status.availableReplicas}')
  upd=$(jp "$1" "deploy/$2" '{.status.updatedReplicas}')
  tot=$(jp "$1" "deploy/$2" '{.status.replicas}')
  [ -n "$spec" ] && [ "${avail:-0}" = "$spec" ] && [ "${upd:-0}" = "$spec" ] && [ "${tot:-0}" = "$spec" ]
}
# pod_ready ns pod
pod_ready() { kubectl -n "$1" wait --for=condition=Ready "pod/$2" --timeout="${WAIT:-30s}" >/dev/null 2>&1; }

# first pod name for a label selector
pod_of() { kubectl -n "$1" get pods -l "$2" --field-selector=status.phase=Running -o jsonpath='{.items[0].metadata.name}' 2>/dev/null; }

# deploy_pod ns deployment -> a running pod of that Deployment (found via its selector)
deploy_pod() {
  local sel
  sel=$(kubectl -n "$1" get deploy "$2" -o go-template='{{range $k,$v := .spec.selector.matchLabels}}{{$k}}={{$v}},{{end}}' 2>/dev/null | sed 's/,$//')
  [ -n "$sel" ] && pod_of "$1" "$sel"
}

# kexec ns pod cmd...   |   kexec_c ns pod container cmd...
kexec()   { local ns=$1 p=$2; shift 2; timeout 20 kubectl -n "$ns" exec "$p" -- "$@" 2>/dev/null; }
kexec_c() { local ns=$1 p=$2 c=$3; shift 3; timeout 20 kubectl -n "$ns" exec "$p" -c "$c" -- "$@" 2>/dev/null; }

# can_reach ns pod url -> 0 if an HTTP GET from inside <pod> succeeds (pod needs wget)
can_reach() { timeout 12 kubectl -n "$1" exec "$2" -- wget -qO- -T 4 "$3" >/dev/null 2>&1; }

# run_probe ns "label=a,b=c" cmd... -> runs a throw-away busybox pod, prints its output
run_probe() {
  local ns=$1 labels=$2; shift 2
  local name="ckad-probe-$RANDOM$RANDOM" phase="" i
  kubectl -n "$ns" run "$name" --image="$PROBE_IMAGE" --restart=Never \
    --labels="ckad-probe=true${labels:+,$labels}" --command -- "$@" >/dev/null 2>&1 || return 1
  for i in $(seq 1 60); do
    phase=$(kubectl -n "$ns" get pod "$name" -o jsonpath='{.status.phase}' 2>/dev/null)
    case "$phase" in Succeeded|Failed) break ;; esac
    sleep 1
  done
  kubectl -n "$ns" logs "$name" 2>/dev/null
  kubectl -n "$ns" delete pod "$name" --now --wait=false >/dev/null 2>&1
  [ "$phase" = "Succeeded" ]
}
# http_probe ns url -> body (from a temporary pod inside the namespace)
http_probe() { run_probe "$1" "" wget -qO- -T 5 "$2"; }

# Services / EndpointSlices
ready_endpoints() {
  kubectl -n "$1" get endpointslices -l "kubernetes.io/service-name=$2" \
    -o jsonpath='{range .items[*].endpoints[*]}{.conditions.ready}{"\n"}{end}' 2>/dev/null | grep -c '^true$'
}
endpoint_ips() {
  kubectl -n "$1" get endpointslices -l "kubernetes.io/service-name=$2" \
    -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}' 2>/dev/null | sed '/^$/d' | sort -u
}
endpoint_pods() {
  kubectl -n "$1" get endpointslices -l "kubernetes.io/service-name=$2" \
    -o jsonpath='{range .items[*].endpoints[*]}{.targetRef.name}{"\n"}{end}' 2>/dev/null | sed '/^$/d' | sort -u
}
node_ip() {
  kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}' 2>/dev/null
}

# Does the CNI enforce NetworkPolicy? (flannel alone does not)
netpol_enforced() {
  kubectl get pods -A --no-headers 2>/dev/null | grep -Eq 'calico|cilium|weave|antrea|kube-router|canal'
}

# ingress controller test (only if ingress-nginx is installed)
ingress_curl() { # host path
  local ip
  ip=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
  [ -n "$ip" ] || return 2
  curl -s -m 5 -H "Host: $1" "http://$ip$2"
}
# ingress_e2e "description" host path regex — end-to-end check (SKIP when no controller is installed)
ingress_e2e() {
  local out rc
  out=$(ingress_curl "$2" "$3"); rc=$?
  if [ "$rc" -eq 2 ]; then skip "$1 (no ingress-nginx controller installed)"
  else expect_match "$1" "$out" "$4"; fi
}

summary() {
  local total=$((PASS+FAIL))
  echo
  if [ "$FAIL" -eq 0 ] && [ "$PASS" -gt 0 ]; then
    printf '%s%sRESULT %s: %d/%d checks passed — SOLVED ✔%s\n' "$C_GRN" "$C_BLD" "$Q" "$PASS" "$total" "$C_RST"
    exit 0
  fi
  printf '%s%sRESULT %s: %d/%d checks passed — %d failed%s\n' "$C_RED" "$C_BLD" "$Q" "$PASS" "$total" "$FAIL" "$C_RST"
  exit 1
}
