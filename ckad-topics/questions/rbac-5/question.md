# rbac-5 — Pick the right existing Role for a failing workload

**Namespace:** `rbac-5`

Deployment `metrics-agent` lists **pods** and **services** through the Kubernetes API, and its logs show `HTTP 403`.
ServiceAccount `metrics-agent` and three Roles (`role-a`, `role-b`, `role-c`) already exist in the namespace.

## Task

1. Inspect the existing Roles and find the one that grants what the workload needs with the **least privilege**.
2. Bind **that** Role to ServiceAccount `metrics-agent` with a RoleBinding named `metrics-agent-binding`.
   Do not create or modify any Role.
3. Make Deployment `metrics-agent` run with ServiceAccount `metrics-agent`.
4. Confirm that the Deployment's logs show `HTTP 200` for both calls.
