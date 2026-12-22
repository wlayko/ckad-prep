# 02-ingress-backend — Repair an Ingress backend

**Namespace:** `ckad25-02`

Requests to `/` reach the wrong backend in `app-ing`. Point its hostless
`Prefix` route at the existing Service `app-svc` on numeric Service port `80`.
Keep the backend workload serving traffic.
