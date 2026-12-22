# nodeport-1 — Create a NodePort Service with an exact port mapping

**Namespace:** `nodeport-1`

Deployment `frontend` (label `app=frontend`, container port 80) exists.

## Task

Create a Service `frontend-np` of type **NodePort** that exposes the Deployment with:

| Service port | targetPort | nodePort |
|---|---|---|
| `8080` | `80` | `30080` |

Then verify with `curl http://<node-ip>:30080`.
