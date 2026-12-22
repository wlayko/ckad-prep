#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
usage() { echo "Usage: ./ckad.sh list | {show|start|validate|cleanup} NUMBER_OR_ID"; }
case "${1:-list}" in
  help|-h|--help) usage; exit 0 ;;
  list)
    for file in questions/*/question.md; do sed -n '1s/^# //p' "$file"; done
    exit 0 ;;
  show) action=question.md ;;
  start) action=setup.sh ;;
  validate|cleanup) action=$1.sh ;;
  *) usage >&2; exit 2 ;;
esac
id=${2:-}
if [[ "$id" =~ ^[0-9]{1,2}$ ]]; then
  printf -v number '%02d' "$((10#$id))"
  matches=(questions/"$number"-*)
  dir=${matches[0]}
elif [[ "$id" =~ ^[0-9]{2}-[a-z-]+$ ]]; then
  dir="questions/$id"
else usage >&2; exit 2
fi
[[ -f "$dir/question.md" ]] || { echo "Unknown exercise: $id" >&2; exit 2; }
case "$action" in
  question.md) cat "$dir/question.md" ;;
  setup.sh) bash "$dir/setup.sh"; cat "$dir/question.md" ;;
  *) exec bash "$dir/$action" ;;
esac
