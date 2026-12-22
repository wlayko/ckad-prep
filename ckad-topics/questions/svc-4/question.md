# svc-4 — Create a multi-port ClusterIP Service and a headless Service

**Namespace:** `svc-4`

Deployment `cache` (label `app=cache`) has two named container ports: `http` (8080) and `metrics` (9090).

## Task

1. Create a ClusterIP Service `cache-svc` with two ports:
   - name `http`, port `80` → targetPort the container port **named** `http`
   - name `metrics`, port `9090` → targetPort the container port **named** `metrics`
2. Create a **headless** Service `cache-headless` (port `8080`, targetPort `8080`) that selects the same Pods.
3. Write the IP addresses of the ready endpoints of `cache-svc` to `/opt/ckad/svc-4/endpoints.txt` (one per line).
