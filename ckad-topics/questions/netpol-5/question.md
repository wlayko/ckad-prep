# netpol-5 — Egress lock-down, ipBlock with except, and both directions

**Namespace:** `netpol-5`

Pods `fetcher` (`app=fetcher`, serves TCP 8080 via Service `fetcher-svc`), `worker` (`app=worker`) and
`intruder` (`app=intruder`) run in `netpol-5`.

## Task

Create four NetworkPolicies in `netpol-5`:

1. `default-deny-egress` — all Pods: deny all outgoing traffic **except DNS** (UDP and TCP 53).
2. `fetcher-external` — Pods `app=fetcher` may connect to **any IP (`0.0.0.0/0`) except** the private ranges
   `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, on **TCP 80 and TCP 443** only.
3. `worker-to-fetcher` — Pods `app=worker` may connect to Pods `app=fetcher` on TCP 8080 (egress).
4. `fetcher-from-worker` — Pods `app=fetcher` accept incoming traffic **only** from `app=worker` on TCP 8080.

Afterwards `worker` can reach `http://fetcher-svc:8080`, `intruder` cannot.
