# nodeport-2 — Convert an existing ClusterIP Service to NodePort

**Namespace:** `nodeport-2`

Service `reports-svc` (ClusterIP, port 80 → 8080) exposes Deployment `reports`.

## Task

1. Change `reports-svc` to type **NodePort** with nodePort **31000**. Keep port `80` and targetPort `8080`.
2. Fetch the page through the node port from this machine and save it to `/opt/ckad/nodeport-2/out.txt`.
