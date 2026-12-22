# netpol-4 — Cross-namespace ingress: namespaceSelector AND podSelector

**Namespaces:** `netpol-4`, `netpol-4-mon`, `netpol-4-other`

Pod `metrics-api` (`app=metrics-api`, TCP 9090) runs in `netpol-4` behind Service `metrics-svc:9090`.
Namespace `netpol-4-mon` has the label `team=monitoring` and runs Pods `prometheus` (`app=prometheus`)
and `grafana` (`app=grafana`). Namespace `netpol-4-other` (`team=other`) also runs a Pod `prometheus`.

## Task

Create a NetworkPolicy `allow-prometheus` in namespace `netpol-4` so that `metrics-api` accepts traffic on
**TCP 9090 only** from Pods that have label `app=prometheus` **and** run in a namespace labelled
`team=monitoring`. All other ingress to `metrics-api` must be denied.

| Source | Expected |
|---|---|
| `netpol-4-mon/prometheus` | allowed |
| `netpol-4-mon/grafana` | denied |
| `netpol-4-other/prometheus` | denied |
