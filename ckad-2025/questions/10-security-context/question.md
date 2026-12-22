# 10-security-context — Harden a Deployment container

**Namespace:** `ckad25-10`

In Deployment `worker`, configure the `worker` container to run as UID `1000`
with a read-only root filesystem. Put both settings in the container security
context. Keep the existing workload running and wait for the rollout.
