# netpol-2 — Egress: app traffic AND DNS as separate rules

**Namespace:** `netpol-2`

Pods `frontend` (`app=frontend`), `backend` (`app=backend`, TCP 8080) and `cache` (`app=cache`, TCP 6379) run in
`netpol-2`, with Services `backend-svc:8080` and `cache-svc:6379`.

## Task

Create a NetworkPolicy `frontend-egress` that controls the **outgoing** traffic of the `frontend` Pod:

- allow connections to Pods with `app=backend` on **TCP 8080**
- allow DNS lookups: **UDP and TCP port 53** to any destination
- deny every other outgoing connection (e.g. to `cache`)

`frontend` must still be able to use the **Service name** `backend-svc`.
