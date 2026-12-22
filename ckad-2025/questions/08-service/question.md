# 08-service — Reconnect a Service to its backend

**Namespace:** `ckad25-08`

The `backend-svc` Service has no endpoints. Repair its selector to match
`app=backend` and preserve its port mapping from TCP 8080 to container port 80.
Both replicas of the existing `backend` Deployment must become Ready endpoints.
