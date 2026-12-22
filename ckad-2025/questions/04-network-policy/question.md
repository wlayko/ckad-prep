# 04-network-policy — Choose two ingress policies

**Namespace:** `ckad25-04`

Inspect the four candidate manifests in `work/04-network-policy/` and apply the
two that implement the following rules. Leave exactly those two policies active.

- Protect Pods matching **both** `app=db` and `tier=backend`.
- Admit traffic from same-namespace Pods with **both** `app=api` and `tier=frontend`.
- Also admit same-namespace Pods labeled `role=monitor`.
- Permit any port from those sources. Leave other sources blocked and egress unrestricted.

The `db` Pod serves HTTP on port 80. The `api`, `monitor` and `other` Pods have
`wget` for testing if your playground CNI enforces NetworkPolicy.
