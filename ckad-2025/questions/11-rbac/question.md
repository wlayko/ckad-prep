# 11-rbac — Give a log reader namespaced permissions

**Namespace:** `ckad25-11`

The `broken` Pod tries to read `writer`'s logs through the Kubernetes API.
Inspect its logs to diagnose the failure. Create ServiceAccount `log-reader`,
Role `logrole` and RoleBinding `logrb`. Grant that account only `get` and
`list` on the core `pods/log` subresource within this namespace.

Recreate `broken` with the new ServiceAccount, keeping its original image,
API request and `OnFailure` restart policy. A successful run must finish and
print the writer's log line.
