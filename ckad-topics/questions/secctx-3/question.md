# secctx-3 — Harden an existing Deployment from its manifest (watch for duplicate keys)

**Namespace:** `secctx-3`

Deployment `billing` was created from `/opt/ckad/secctx-3/billing.yaml` and currently runs as root.

## Task

Edit `/opt/ckad/secctx-3/billing.yaml` **in place** and apply it so that:

- **Pod level:** `runAsUser: 1001`, `runAsGroup: 1001`, `runAsNonRoot: true`, seccomp profile `RuntimeDefault`
- **Container `billing`:** `allowPrivilegeEscalation: false`, `privileged: false`, drop **all** capabilities

The manifest must still contain only one `securityContext` per level. All replicas must be running.
