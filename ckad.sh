#!/usr/bin/env bash
# Repository launcher. Every top-level folder that has its own ckad.sh is a
# self-contained practice set (today: ckad-topics/ and ckad-2025/).
#   ./ckad.sh <set> <command> ...   run a command in that set
#   ./ckad.sh <command> ...         same as ./ckad.sh ckad-topics <command> ...
set -eu

root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
default=ckad-topics

sets() {
  local f
  for f in "$root"/*/ckad.sh; do [[ -f "$f" ]] && basename "$(dirname "$f")"; done
}

pack=${1:-}
pack=${pack%/}                       # allow tab-completed "ckad-2025/"
[[ "$pack" == questions ]] && pack=$default   # old name of the topic set
if [[ "$pack" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ && -f "$root/$pack/ckad.sh" ]]; then
  shift
  [[ $# == 0 ]] && set -- list
  exec bash "$root/$pack/ckad.sh" "$@"
fi

case "${1:-help}" in
  help|-h|--help)
    echo "Practice sets in this repository:"
    for s in $(sets); do
      printf '  %-12s %3s exercises   ./ckad.sh %s list\n' "$s" \
        "$(find "$root/$s/questions" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')" "$s"
    done
    echo
    echo "Use ./ckad.sh <set> help for the commands of a set."
    echo "Commands without a set go to $default. Its help follows."
    echo
    ;;
esac
exec bash "$root/$default/ckad.sh" "$@"
