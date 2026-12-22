# CKAD practice pack · 2025

Fourteen independent exercises for a disposable KodeKloud Kubernetes playground, in the order of [GuillermoW93's CKAD practice guide](https://github.com/GuillermoW93/CKAD-prep/blob/main/readme.md).

## Run on KodeKloud

Clone the [combined practice repository](../README.md) to `~/ckad-prep` and enter `~/ckad-prep/ckad-2025`. You can also stay at the repository root and use `./ckad.sh ckad-2025 <command>`.

To copy just this pack through the terminal, run the following from the parent directory on your laptop and paste its **output** into the playground terminal:

```bash
printf "base64 -d <<'CKAD_PACK' | tar -xz -C ~\n"
COPYFILE_DISABLE=1 tar --exclude=ckad-2025/work -czf - ckad-2025 | base64 | fold -w 76
printf "\nCKAD_PACK\n"
```

Use Bash, a configured `kubectl` with playground admin permissions, and `jq`. The nodes need access to Docker Hub and registry.k8s.io for the exercise images. Exercise 6 also needs Python 3 and a working Docker or Podman engine on the control-plane host. On an Ubuntu playground with containerd alone you can install the extra tools with `apt-get update && apt-get install -y jq python3 podman` as root.

From inside the `ckad-2025` folder (use `cd ~/ckad-2025` for the terminal-only copy):

```bash
kubectl config current-context
./ckad.sh list
./ckad.sh start 1
# Solve the printed question, using kubectl -n ckad25-01 for this exercise.
./ckad.sh validate 1
./ckad.sh cleanup 1
```

Use `./ckad.sh show 1` to reread a question. All commands accept the full folder ID too. Each exercise also works directly, for example `bash questions/01-secret/setup.sh`, `cat questions/01-secret/question.md`, `bash questions/01-secret/validate.sh` and `bash questions/01-secret/cleanup.sh`. Validation prints individual checks and exits zero when all pass. To retry from scratch, run cleanup followed by start. This also works after an interrupted setup.

## Exercises

| # | Exercise | What you practice |
|---|---|---|
| 1 | [Secret](questions/01-secret/question.md) | Replace literal Pod environment variables with a Secret reference |
| 2 | [Ingress backend](questions/02-ingress-backend/question.md) | Correct a Service name and port |
| 3 | [Ingress host](questions/03-ingress-host/question.md) | Add a host and HTTP route |
| 4 | [NetworkPolicy](questions/04-network-policy/question.md) | Choose two policies from four manifests |
| 5 | [Resource defaults](questions/05-quota/question.md) | Create a namespace, ResourceQuota and LimitRange |
| 6 | [Image archive](questions/06-image/question.md) | Build, tag and save a container image |
| 7 | [Canary](questions/07-canary/question.md) | Share a Service between stable and canary replicas |
| 8 | [Service selector](questions/08-service/question.md) | Reconnect a Service to two Pods |
| 9 | [CronJob](questions/09-cronjob/question.md) | Schedule work and verify the Job output |
| 10 | [Security context](questions/10-security-context/question.md) | Apply UID and filesystem restrictions |
| 11 | [RBAC](questions/11-rbac/question.md) | Grant a ServiceAccount access to Pod logs |
| 12 | [Readiness](questions/12-readiness/question.md) | Add an HTTP readiness probe |
| 13 | [Rollback](questions/13-rollback/question.md) | Update a Deployment and restore its previous revision |
| 14 | [API migration](questions/14-api-migration/question.md) | Repair and apply a legacy manifest |

Each cluster exercise uses its own namespace. Exercise 5 asks you to create and label `team1` yourself. Cleanup checks the exercise label before deleting a namespace. Exercises 4, 6 and 14 use local files under `work/<exercise-id>/`. Exercise 6 reserves the two image tags in its question and removes them during cleanup.

Ingress grading checks the routing rule and backend endpoints, so no Ingress controller is required. NetworkPolicy grading checks the applied policies. For live traffic experiments use a playground CNI that enforces them. The CronJob grader launches a temporary Job and removes it after checking its output.
