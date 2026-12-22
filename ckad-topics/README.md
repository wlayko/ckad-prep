# CKAD topic set

63 exercises grouped by exam topic, for a disposable KodeKloud Kubernetes playground. Every task has a reference solution, and the runner can deploy a timed mock exam. This folder is self-contained: the runner, the helpers (`lib/`), the install scripts (`tools/`) and the tasks (`questions/`) all live here. See the [repository README](../README.md) for how to get it onto the playground and for the other practice set.

Run it from this folder, or from the repository root by putting the set name first:

```bash
cd ~/ckad-prep/ckad-topics && ./ckad.sh start secctx-2
cd ~/ckad-prep && ./ckad.sh ckad-topics start secctx-2      # same thing
cd ~/ckad-prep && ./ckad.sh start secctx-2                  # also the same: commands without a set go here
```

## 1. Commands

| Command | What it does |
|---|---|
| `./ckad.sh list [topic]` | all tasks with number and id (`*` = currently deployed) |
| `./ckad.sh topics` | topics and how many tasks each has |
| `./ckad.sh start <id\|nr>` | deploy a task (re-deploys from scratch if it is already running) |
| `./ckad.sh show <id\|nr>` | print the task text again |
| `./ckad.sh validate <id\|nr>` | grade your solution (exit code 0 = solved) |
| `./ckad.sh solution <id\|nr>` | reference solution, explanations, gotchas |
| `./ckad.sh cleanup <id\|nr>` | delete everything the task created |
| `./ckad.sh reset <id\|nr>` | cleanup + start |
| `./ckad.sh random [topic]` | deploy a random task (optionally from one topic) |
| `./ckad.sh exam [n] [min]` | **mock exam**: deploy `n` random tasks at once, one per topic first (default 10 tasks, 8 min each) |
| `./ckad.sh status` | deployed tasks + remaining exam time |
| `./ckad.sh grade` | validate all deployed tasks and print a score card |
| `./ckad.sh cleanup-all` | clean up every deployed task |
| `./ckad.sh preflight` | check kubectl, CNI, ingress, storage, podman, internet |

You can use tasks by id (`rbac-3`) or by the number shown in `list` (`14`).

## 2. Before you start: the environment

`./ckad.sh preflight` tells you what your playground supports:

| Feature | Used by | If it is missing |
|---|---|---|
| CNI that enforces NetworkPolicy (Calico, Cilium, Weave…) | `netpol-*` | the spec and "allowed" connections are still graded; "must be blocked" checks show **SKIP** |
| Ingress controller | `ingress-*` | tasks are graded on the Ingress spec. Optional: `bash tools/install-ingress-nginx.sh` (from this folder) adds end-to-end curl checks |
| Dynamic provisioner `rancher.io/local-path` | `storage-2`, `storage-5` | installed automatically by their setup (`tools/install-local-path.sh`) |
| `podman` (or `docker`) | `podman-*` | the setup installs podman with apt/dnf (`tools/install-podman.sh`) |
| Internet / Docker Hub | everything | images used: `nginx:1.2x-alpine`, `busybox:1.36`, `curlimages/curl:8.5.0`, `polinux/stress`, `alpine:3.20` |

Conventions used by every task:

- Each task uses its **own namespace(s)**, named after the task (`secret-1`, `netpol-4-mon`, …), so several tasks can run side by side.
- Files for a task live in **`/opt/ckad/<task-id>/`**.
- Cleanup deletes the task's namespaces and data folder, plus any cluster-scoped objects (PVs, StorageClasses,
  ClusterRoles, images, containers). `storage-5` also restores your original default StorageClass.

## 3. Tasks

| # | id | Topic | Task |
|---|---|---|---|
| 1 | `secret-1` | Secrets | Secret from literals → env vars with different names |
| 2 | `secret-2` | Secrets | envFrom: load every key of a Secret (with a prefix) |
| 3 | `secret-3` | Secrets | Mount a Secret as files (items, custom paths, defaultMode) |
| 4 | `secret-4` | Secrets | Troubleshoot: Deployment stuck in CreateContainerConfigError |
| 5 | `secret-5` | Secrets | Decode an existing Secret and build a new one with stringData |
| 6 | `secret-6` | Secrets | Special Secret types: TLS and docker-registry (imagePullSecrets) |
| 7 | `cron-1` | CronJobs & Jobs | Create a CronJob (schedule, history limits, restartPolicy) |
| 8 | `cron-2` | CronJobs & Jobs | Job-template fields: completions, parallelism, backoffLimit, deadlines, TTL |
| 9 | `cron-3` | CronJobs & Jobs | CronJob-level controls: concurrencyPolicy, startingDeadlineSeconds, suspend, timeZone |
| 10 | `cron-4` | CronJobs & Jobs | Fix a broken CronJob manifest (fields at the wrong level) |
| 11 | `cron-5` | CronJobs & Jobs | Jobs: trigger a CronJob now, read the logs, create a one-off Job |
| 12 | `rbac-1` | ServiceAccount / Role / RoleBinding | ServiceAccount + Role + RoleBinding, used by a Deployment |
| 13 | `rbac-2` | ServiceAccount / Role / RoleBinding | Role with several API groups, subresources and resourceNames; bind to a user and a group |
| 14 | `rbac-3` | ServiceAccount / Role / RoleBinding | Troubleshoot: fix a broken Role and RoleBinding |
| 15 | `rbac-4` | ServiceAccount / Role / RoleBinding | ClusterRole: ClusterRoleBinding vs. RoleBinding to a ClusterRole |
| 16 | `rbac-5` | ServiceAccount / Role / RoleBinding | Pick the right existing Role for a failing workload |
| 17 | `podman-1` | Container images (Podman / Docker) | Build an image from an existing Containerfile and save it as a tarball |
| 18 | `podman-2` | Container images (Podman / Docker) | Write a Containerfile from a spec, custom file name, OCI archive |
| 19 | `podman-3` | Container images (Podman / Docker) | Re-tag an image, run a container from it, save the new tag |
| 20 | `podman-4` | Container images (Podman / Docker) | Load an image from a tarball, inspect it, rebuild with build args |
| 21 | `ingress-1` | Ingress | Create an Ingress for an existing Service |
| 22 | `ingress-2` | Ingress | Fan-out Ingress: several paths, Exact vs Prefix, port by name |
| 23 | `ingress-3` | Ingress | Fix a broken Ingress (and the Service behind it) |
| 24 | `ingress-4` | Ingress | Multiple hosts, TLS, default backend and an annotation |
| 25 | `ingress-5` | Ingress | End to end: Deployment → Service → Ingress |
| 26 | `svc-1` | Services & Endpoints | Service has no endpoints: fix the Service selector |
| 27 | `svc-2` | Services & Endpoints | The Service is correct: fix the Pod labels instead |
| 28 | `svc-3` | Services & Endpoints | Endpoints exist but connections fail: targetPort and named ports |
| 29 | `svc-4` | Services & Endpoints | Create a multi-port ClusterIP Service and a headless Service |
| 30 | `nodeport-1` | NodePort Services | Create a NodePort Service with an exact port mapping |
| 31 | `nodeport-2` | NodePort Services | Convert an existing ClusterIP Service to NodePort |
| 32 | `nodeport-3` | NodePort Services | Multi-port NodePort for an app on non-standard ports |
| 33 | `netpol-1` | NetworkPolicy | Default-deny ingress + allow one client on one port |
| 34 | `netpol-2` | NetworkPolicy | Egress: app traffic AND DNS as separate rules |
| 35 | `netpol-3` | NetworkPolicy | The policies are correct: fix the Pod labels |
| 36 | `netpol-4` | NetworkPolicy | Cross-namespace ingress: namespaceSelector AND podSelector |
| 37 | `netpol-5` | NetworkPolicy | Egress lock-down, ipBlock with except, and both directions |
| 38 | `canary-1` | Canary deployments | Canary with a shared label: 80 / 20 split |
| 39 | `canary-2` | Canary deployments | Canary by replica ratio with a fixed Pod budget |
| 40 | `canary-3` | Canary deployments | Take a faulty canary out of rotation (without deleting it) |
| 41 | `canary-4` | Canary deployments | Promote a successful canary |
| 42 | `rollout-1` | Deployment update & rollback | Update an image, record the change-cause, check status and history |
| 43 | `rollout-2` | Deployment update & rollback | Roll back a broken rollout to a specific revision |
| 44 | `rollout-3` | Deployment update & rollback | Tune the update strategy: RollingUpdate parameters and Recreate |
| 45 | `rollout-4` | Deployment update & rollback | Pause, batch several changes, resume (exactly one new revision) |
| 46 | `secctx-1` | SecurityContext | Pod-level securityContext: runAsUser, runAsGroup, fsGroup |
| 47 | `secctx-2` | SecurityContext | Container-level: capabilities and read-only root filesystem |
| 48 | `secctx-3` | SecurityContext | Harden an existing Deployment from its manifest (watch for duplicate keys) |
| 49 | `secctx-4` | SecurityContext | Pod vs. container precedence in a multi-container Pod |
| 50 | `secctx-5` | SecurityContext | Troubleshoot: hardened Deployment does not start |
| 51 | `res-1` | Requests, limits, LimitRange & ResourceQuota | Requests and limits per container, and QoS classes |
| 52 | `res-2` | Requests, limits, LimitRange & ResourceQuota | ResourceQuota: make a Deployment fit the namespace quota |
| 53 | `res-3` | Requests, limits, LimitRange & ResourceQuota | LimitRange defaults and a ResourceQuota you create |
| 54 | `res-4` | Requests, limits, LimitRange & ResourceQuota | Troubleshoot: OOMKilled and Pending Pods caused by resources |
| 55 | `storage-1` | PV / PVC / StorageClass / volumes | Static provisioning: PV → PVC → Pod volume → volumeMount |
| 56 | `storage-2` | PV / PVC / StorageClass / volumes | Dynamic provisioning: StorageClass → PVC → (automatic PV) → Deployment |
| 57 | `storage-3` | PV / PVC / StorageClass / volumes | Troubleshoot: Pod Pending because its PVC does not bind |
| 58 | `storage-4` | PV / PVC / StorageClass / volumes | Volume mounts: shared emptyDir (sidecar), ConfigMap file with subPath |
| 59 | `storage-5` | PV / PVC / StorageClass / volumes | Default StorageClass and a PVC without storageClassName |
| 60 | `init-1` | InitContainers | InitContainer prepares content in a shared volume |
| 61 | `init-2` | InitContainers | Troubleshoot: Pods stuck in Init (waiting for a dependency) |
| 62 | `init-3` | InitContainers | Add several ordered InitContainers to an existing Deployment |
| 63 | `init-4` | InitContainers | Native sidecar: an initContainer with restartPolicy Always |

### What the topics cover

- **Secrets:** literal / env-file / file sources, `secretKeyRef` with renamed vars, `envFrom` + prefix, volume `items`/`defaultMode`, decoding, `stringData`, TLS + docker-registry + `imagePullSecrets`, case-sensitivity troubleshooting.
- **CronJobs:** which field lives at which level (CronJob / Job / Pod), concurrency, deadlines, suspend, timeZone, fixing misplaced fields, `create job --from=cronjob`.
- **RBAC:** SA → Role → RoleBinding, subresources, `resourceNames`, users and groups, ClusterRole via RoleBinding vs ClusterRoleBinding, troubleshooting, choosing least privilege, `kubectl auth can-i --as`.
- **Podman:** build, tag, `-f` custom file, build args, run with ports, `save` as docker-archive / oci-archive, `load`, `inspect`.
- **Ingress:** create (imperative and YAML), multiple paths, Exact vs Prefix, port number vs name, TLS, default backend, annotations, fixing broken Ingress + Service, migrating `v1beta1` manifests.
- **Services / NodePort:** selector vs labels, endpoints, `port` / `targetPort` / `nodePort`, named ports, multi-port, headless, converting ClusterIP → NodePort.
- **NetworkPolicy:** default deny, ingress + egress, DNS as a separate rule (OR vs AND), fixing access through Pod labels, cross-namespace selectors (AND), `ipBlock` + `except`, both directions.
- **Canary:** shared labels, replica ratio as the traffic split, fixed Pod budget, taking a canary out of rotation, promotion.
- **Rollouts:** `set image`, change-cause, history, `undo --to-revision`, strategy tuning, Recreate, pause/resume.
- **SecurityContext:** Pod vs container fields, fsGroup, capabilities, read-only root FS, duplicate-key trap, precedence, `runAsNonRoot` troubleshooting.
- **Resources:** requests/limits, QoS classes, ResourceQuota math, LimitRange defaults/max, OOMKilled vs Pending.
- **Storage:** static PV/PVC, dynamic StorageClass + `WaitForFirstConsumer`, PVC binding troubleshooting, emptyDir sidecar, `subPath`, default StorageClass.
- **InitContainers:** shared-volume setup, waiting for dependencies, ordering, native sidecars (`restartPolicy: Always`), testing from a temporary Pod.

## 4. Folder layout

```
ckad.sh                     topic runner (includes solutions and mock exams)
lib/common.sh               shared helpers (checks, probes, quantity math …)
tools/                      install-podman.sh, install-local-path.sh, install-ingress-nginx.sh
questions/<id>/
  question.md               the task text
  setup.sh                  creates the environment
  validate.sh               grades it (PASS/FAIL per check, exit code 0 = solved)
  solution.md               reference solution + explanations
  cleanup.sh                removes everything again
```

### Adding your own task

Copy any folder, for example `cp -r questions/svc-1 questions/svc-5`, and edit the five files. The folder name is the id
and its prefix is the topic. A new prefix also needs an entry in `TOPIC_ORDER` and `topic_name()` in `ckad.sh`.
Every script starts with:

```bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"     # gives you $Q (id) and $QDATA (/opt/ckad/<id>)
```

Useful helpers in `validate.sh`: `expect`, `expect_match`, `expect_set`, `expect_cpu`, `expect_mem`, `check`, `check_not`,
`jp <ns> <kind/name> <jsonpath>`, `secret_val`, `ready_endpoints`, `http_probe`, `can_reach`, `deploy_ready`, `pod_ready`, `summary`.

## 5. Exam-day habits these tasks train

```bash
alias k=kubectl
export do="--dry-run=client -o yaml"         # k create deploy x --image=nginx $do > x.yaml
kubectl explain cronjob.spec.jobTemplate.spec --recursive | less
kubectl auth can-i list pods -n ns --as=system:serviceaccount:ns:sa
kubectl run tmp --rm -i --image=busybox:1.36 --restart=Never -- wget -qO- -T 3 http://svc.ns:port
```

- Always check that you are in the right **namespace**.
- After editing YAML, check for **duplicate keys** (`securityContext`, `env`, `resources`).
- Services: compare `kubectl get svc -o wide` (selector) with `kubectl get pods --show-labels`.
- Read the exact **names, tags, ports, paths and file formats** in the task. Most lost points come from small typos.
