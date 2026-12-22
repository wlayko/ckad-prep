#!/usr/bin/env bash
# =============================================================================
# ckad.sh — CKAD topic-set runner (deploy / validate / clean up practice tasks)
# Self-contained: everything it uses lives in this folder (questions/, lib/, tools/).
# Run ./ckad.sh help for usage.
# =============================================================================
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
QROOT="$ROOT/questions"
STATE="${CKAD_STATE:-$HOME/.ckad-prep}"
mkdir -p "$STATE" && touch "$STATE/active"

# shellcheck source=lib/common.sh
source "$ROOT/lib/common.sh"
[ -t 1 ] && export CKAD_COLOR=1

TOPIC_ORDER="secret cron rbac podman ingress svc nodeport netpol canary rollout secctx res storage init"

topic_name() {
  case "$1" in
    secret)   echo "Secrets" ;;
    cron)     echo "CronJobs & Jobs" ;;
    rbac)     echo "ServiceAccount / Role / RoleBinding" ;;
    podman)   echo "Container images (Podman / Docker)" ;;
    ingress)  echo "Ingress" ;;
    svc)      echo "Services & Endpoints" ;;
    nodeport) echo "NodePort Services" ;;
    netpol)   echo "NetworkPolicy" ;;
    canary)   echo "Canary deployments" ;;
    rollout)  echo "Deployment update & rollback" ;;
    secctx)   echo "SecurityContext" ;;
    res)      echo "Requests, limits, LimitRange & ResourceQuota" ;;
    storage)  echo "PV / PVC / StorageClass / volumes" ;;
    init)     echo "InitContainers" ;;
    *)        echo "$1" ;;
  esac
}

# ------------------------------------------------------------------ helpers --
all_ids() { # [topic]
  local t d
  for t in ${1:-$TOPIC_ORDER}; do
    for d in "$QROOT/$t"-*; do
      [ -d "$d" ] && basename "$d"
    done | sort -t- -k2 -n
  done
}
title_of() { head -1 "$QROOT/$1/question.md" | sed -E -e 's/^# *//' -e "s/^$1 +(—|-) +//"; }
topic_of() { echo "${1%-*}"; }

resolve() { # id | number -> id
  local x="${1:-}" ids n
  [ -n "$x" ] || die "Missing question id. Try: ./ckad.sh list"
  if [ -d "$QROOT/$x" ]; then echo "$x"; return; fi
  if [[ "$x" =~ ^[0-9]+$ ]]; then
    ids=$(all_ids); n=$(echo "$ids" | sed -n "${x}p")
    [ -n "$n" ] && { echo "$n"; return; }
  fi
  die "Unknown question '$x'. Try: ./ckad.sh list"
}

is_active()  { grep -qx "$1" "$STATE/active"; }
add_active() { is_active "$1" || echo "$1" >> "$STATE/active"; }
del_active() { grep -vx "$1" "$STATE/active" > "$STATE/active.tmp"; mv "$STATE/active.tmp" "$STATE/active"; }

shuffle() {
  if command -v shuf >/dev/null 2>&1; then shuf
  else awk -v seed="$RANDOM$RANDOM" 'BEGIN{srand(seed)} {print rand()"\t"$0}' | sort -n | cut -f2-; fi
}

banner() { printf '\n%s%s%s\n' "$C_BLD" "$1" "$C_RST"; printf '%s\n' "$(printf '%*s' "${#1}" '' | tr ' ' '=')"; }

print_question() {
  local id=$1
  echo
  cat "$QROOT/$id/question.md"
  echo
}

next_steps() {
  printf '%sWhen you are done:%s ./ckad.sh validate %s   |  stuck? ./ckad.sh solution %s  |  ./ckad.sh cleanup %s\n' \
    "$C_DIM" "$C_RST" "$1" "$1" "$1"
}

need_cluster() {
  kubectl get --raw=/readyz >/dev/null 2>&1 || kubectl get nodes >/dev/null 2>&1 \
    || die "kubectl cannot reach a cluster. Run this on the KodeKloud playground terminal."
}

# ----------------------------------------------------------------- commands --
cmd_list() {
  local t id i=0 all; all=$(all_ids)
  for t in ${1:-$TOPIC_ORDER}; do
    printf '\n%s%s%s\n' "$C_BLD" "$(topic_name "$t")" "$C_RST"
    for id in $(all_ids "$t"); do
      i=$(echo "$all" | grep -nx "$id" | cut -d: -f1)
      local mark=" "; is_active "$id" && mark="${C_GRN}*${C_RST}"
      printf '  %s %3d  %-12s %s\n' "$mark" "$i" "$id" "$(title_of "$id")"
    done
  done
  printf '\n%s* = currently deployed.  Start one with: ./ckad.sh start <id|number>%s\n' "$C_DIM" "$C_RST"
}

cmd_topics() {
  local t
  for t in $TOPIC_ORDER; do printf '  %-9s %-46s %s questions\n' "$t" "$(topic_name "$t")" "$(all_ids "$t" | wc -l | tr -d ' ')"; done
}

cmd_start() {
  local id; id=$(resolve "${1:-}") || exit 1
  need_cluster
  if is_active "$id"; then info "$id is already deployed – resetting it first"; bash "$QROOT/$id/cleanup.sh" >/dev/null 2>&1; fi
  bash "$QROOT/$id/setup.sh" || die "Setup of $id failed (see output above)."
  add_active "$id"
  print_question "$id"
  next_steps "$id"
}

cmd_show()     { local id; id=$(resolve "${1:-}") || exit 1; print_question "$id"; next_steps "$id"; }
cmd_solution() { local id; id=$(resolve "${1:-}") || exit 1; echo; cat "$QROOT/$id/solution.md"; echo; }

cmd_validate() {
  local id; id=$(resolve "${1:-}") || exit 1
  need_cluster
  bash "$QROOT/$id/validate.sh"
}

cmd_cleanup() {
  local id; id=$(resolve "${1:-}") || exit 1
  need_cluster
  bash "$QROOT/$id/cleanup.sh"
  del_active "$id"
}

cmd_reset() { local id; id=$(resolve "${1:-}") || exit 1; cmd_cleanup "$id"; cmd_start "$id"; }

cmd_random() {
  local id
  id=$(all_ids "${1:-}" | shuffle | head -1)
  [ -n "$id" ] || die "No questions for topic '${1:-}'"
  cmd_start "$id"
}

cmd_status() {
  if [ ! -s "$STATE/active" ]; then info "No questions deployed."; else
    banner "Deployed questions"
    local id; while read -r id; do [ -n "$id" ] && printf '  %-12s %s\n' "$id" "$(title_of "$id")"; done < "$STATE/active"
  fi
  if [ -f "$STATE/exam" ]; then
    local start dur now left
    read -r start dur < "$STATE/exam"; now=$(date +%s); left=$(( start + dur*60 - now ))
    if [ "$left" -gt 0 ]; then info "Mock exam: $(( left/60 ))m $(( left%60 ))s remaining (of ${dur}m)."
    else warn "Mock exam time is over ($(( -left/60 ))m past). Run ./ckad.sh grade"; fi
  fi
}

cmd_grade() {
  [ -s "$STATE/active" ] || die "No deployed questions to grade."
  need_cluster
  local id out rc solved=0 total=0 cp=0 ct=0 results=""
  while read -r id; do
    [ -n "$id" ] || continue
    total=$((total+1))
    out=$(bash "$QROOT/$id/validate.sh" 2>&1); rc=$?
    echo "$out"; echo
    local score; score=$(echo "$out" | grep -Eo '[0-9]+/[0-9]+ checks' | tail -1 | cut -d' ' -f1); score=${score:-0/0}
    cp=$(( cp + ${score%/*} )); ct=$(( ct + ${score#*/} ))
    if [ $rc -eq 0 ]; then solved=$((solved+1)); results+="  ${C_GRN}✔${C_RST} $id  $score"$'\n'
    else results+="  ${C_RED}✘${C_RST} $id  $score"$'\n'; fi
  done < "$STATE/active"
  banner "Score card"
  printf '%s' "$results"
  echo
  printf '%sSolved %d/%d questions — %d/%d checks (%d%%)%s\n' "$C_BLD" "$solved" "$total" "$cp" "$ct" $(( ct>0 ? cp*100/ct : 0 )) "$C_RST"
  [ -f "$STATE/exam" ] && cmd_status | tail -1
}

cmd_cleanup_all() {
  need_cluster
  local id
  while read -r id; do [ -n "$id" ] && bash "$QROOT/$id/cleanup.sh"; done < "$STATE/active"
  : > "$STATE/active"; rm -f "$STATE/exam" "$STATE/exam.md"
}

cmd_exam() {
  local count=${1:-10} minutes=${2:-0} picks t id
  [[ "$count" =~ ^[0-9]+$ ]] || die "Usage: ./ckad.sh exam [count] [minutes]"
  [ "$minutes" = 0 ] && minutes=$(( count * 8 ))
  need_cluster
  if [ -s "$STATE/active" ]; then info "Cleaning up previously deployed questions first…"; cmd_cleanup_all; fi
  # one question per topic first (random order), then fill up with any remaining questions
  picks=$( { for t in $TOPIC_ORDER; do all_ids "$t" | shuffle | head -1; done | shuffle; all_ids | shuffle; } | awk '!seen[$0]++' | head -n "$count")
  banner "Mock exam: $count questions, ${minutes} minutes"
  for id in $picks; do bash "$QROOT/$id/setup.sh" || warn "setup of $id failed"; add_active "$id"; done
  {
    local n=0
    echo "# CKAD mock exam — $count questions, $minutes minutes"
    echo
    echo "Validate a single task with ./ckad.sh validate <id>; grade everything with ./ckad.sh grade."
    for id in $picks; do n=$((n+1)); echo; echo "---"; echo; echo "## Task $n"; echo; cat "$QROOT/$id/question.md"; done
  } > "$STATE/exam.md"
  echo "$(date +%s) $minutes" > "$STATE/exam"
  cat "$STATE/exam.md"
  echo
  ok "Exam started. Tasks saved to $STATE/exam.md   (./ckad.sh status shows remaining time)"
}

cmd_preflight() {
  banner "Preflight checks"
  local v
  if command -v kubectl >/dev/null; then ok "kubectl found"; else die "kubectl not found"; fi
  if kubectl get nodes >/dev/null 2>&1; then ok "cluster reachable: $(kubectl get nodes --no-headers | wc -l | tr -d ' ') node(s)"; else die "cluster not reachable"; fi
  v=$(kubectl version 2>/dev/null | grep -i server | grep -Eo 'v[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1)
  info "server version: ${v:-unknown}  (init-4 native sidecars need >= v1.29)"
  kubectl get nodes --no-headers | awk '{printf "     %-20s %s\n", $1, $2}'
  if netpol_enforced; then ok "CNI enforces NetworkPolicy (deny tests will be graded)"
  else warn "CNI does not seem to enforce NetworkPolicy – netpol 'deny' checks will be skipped"; fi
  if kubectl get ingressclass --no-headers 2>/dev/null | grep -q .; then ok "IngressClass present: $(kubectl get ingressclass --no-headers | awk '{print $1}' | xargs)"
  else warn "No ingress controller – Ingress tasks are graded on the spec only (optional: bash $ROOT/tools/install-ingress-nginx.sh)"; fi
  if kubectl get sc --no-headers 2>/dev/null | grep -q .; then ok "StorageClasses: $(kubectl get sc --no-headers | awk '{print $1}' | xargs)"
  else info "No StorageClass yet – storage-2/storage-5 install the local-path provisioner automatically"; fi
  if [ -n "$(cengine)" ]; then ok "container engine: $(cengine)"
  else warn "podman/docker not found – podman-* setups will try to install podman (bash $ROOT/tools/install-podman.sh)"; fi
  for v in curl openssl base64 tar timeout; do
    if command -v "$v" >/dev/null; then ok "$v found"; else warn "$v not found"; fi
  done
  if mkdir -p "$CKAD_DATA" 2>/dev/null && [ -w "$CKAD_DATA" ]; then ok "$CKAD_DATA is writable"; else warn "$CKAD_DATA not writable (scripts will try sudo)"; fi
  if curl -s -m 5 -o /dev/null https://registry-1.docker.io/v2/; then ok "internet / Docker Hub reachable"; else warn "Docker Hub not reachable – image pulls may fail"; fi
}

usage() {
  cat <<EOF
${C_BLD}CKAD practice runner${C_RST}

  ./ckad.sh list [topic]        list questions (number, id, title)
  ./ckad.sh topics              list topics
  ./ckad.sh start <id|nr>       deploy a question and print the task
  ./ckad.sh show <id|nr>        print the task again
  ./ckad.sh validate <id|nr>    check your solution
  ./ckad.sh solution <id|nr>    print the reference solution
  ./ckad.sh cleanup <id|nr>     remove everything the question created
  ./ckad.sh reset <id|nr>       cleanup + start
  ./ckad.sh random [topic]      deploy a random question
  ./ckad.sh exam [n] [minutes]  mock exam: deploy n random questions at once (default 10, 8 min each)
  ./ckad.sh status              deployed questions + remaining exam time
  ./ckad.sh grade               validate all deployed questions and show a score card
  ./ckad.sh cleanup-all         clean up every deployed question
  ./ckad.sh preflight           check the cluster / tools

Examples:  ./ckad.sh start netpol-2      ./ckad.sh random rbac      ./ckad.sh exam 12 100
EOF
}

case "${1:-help}" in
  list|ls)            cmd_list "${2:-}" ;;
  topics)             cmd_topics ;;
  start|setup|deploy) cmd_start "${2:-}" ;;
  show|question|task) cmd_show "${2:-}" ;;
  validate|check)     cmd_validate "${2:-}" ;;
  solution|solve)     cmd_solution "${2:-}" ;;
  cleanup|clean)      cmd_cleanup "${2:-}" ;;
  reset)              cmd_reset "${2:-}" ;;
  random)             cmd_random "${2:-}" ;;
  exam)               cmd_exam "${2:-10}" "${3:-0}" ;;
  status)             cmd_status ;;
  grade)              cmd_grade ;;
  cleanup-all)        cmd_cleanup_all ;;
  preflight)          cmd_preflight ;;
  help|-h|--help)     usage ;;
  *)                  usage; exit 1 ;;
esac
