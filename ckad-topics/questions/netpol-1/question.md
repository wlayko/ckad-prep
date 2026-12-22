# netpol-1 — Default-deny ingress + allow one client on one port

**Namespace:** `netpol-1`

Pods `db` (label `app=db`, listens on TCP 5432), `api` (`app=api`) and `web` (`app=web`) run in `netpol-1`.
Service `db-svc` exposes `db` on port 5432.

## Task

1. Create a NetworkPolicy `default-deny-ingress` that denies **all incoming** traffic to **all** Pods
   in namespace `netpol-1`. (Egress must not be restricted.)
2. Create a NetworkPolicy `allow-api-to-db` that allows Pods with `app=api` to connect to Pods with `app=db`
   on **TCP 5432** only.

After that, `api` can reach `db-svc:5432`, `web` cannot.
