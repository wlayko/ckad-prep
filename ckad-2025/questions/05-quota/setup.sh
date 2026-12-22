#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"
NS=team1

existing=$(kubectl get ns "$NS" --ignore-not-found -o name)
[[ -z "$existing" ]] || die "team1 already exists. Use a fresh playground or clean up your previous attempt."
echo "Namespace team1 is available for the exercise."
