# secctx-4 — Pod vs. container precedence in a multi-container Pod

**Namespace:** `secctx-4`

## Task

Create a Pod `multi-sec` in namespace `secctx-4` with two containers (both `busybox:1.36`, command `sleep 3600`):

- **Pod level:** `runAsUser: 1000`, `runAsNonRoot: true`, seccomp profile `RuntimeDefault`
- container **`app`**: inherits the Pod's user (do not set a user on it)
- container **`sidecar`**: runs as user **`2000`** and group **`2500`** (override at container level)
- **both** containers: `allowPrivilegeEscalation: false`
