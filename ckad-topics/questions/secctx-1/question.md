# secctx-1 — Pod-level securityContext: runAsUser, runAsGroup, fsGroup

**Namespace:** `secctx-1`

## Task

Create a Pod `secure-app` (image `busybox:1.36`, command `sleep 3600`) in namespace `secctx-1`:

- **Pod level:** run as user `1000`, primary group `3000`, filesystem group `2000`
- an `emptyDir` volume named `data` mounted at `/data`
- **container level:** privilege escalation is **not** allowed
