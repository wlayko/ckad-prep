# svc-2 — The Service is correct: fix the Pod labels instead

**Namespace:** `svc-2`

Service `payments-svc` must send traffic **only** to the Pods of Deployment `payments`. Right now it sends
traffic to the wrong Pod.

## Task

1. **Do not modify Service `payments-svc`.**
2. Make the Pods of Deployment `payments` (2 replicas) endpoints of `payments-svc`.
3. Make sure the old Pod `legacy-payments` no longer receives traffic from `payments-svc`.
   **Do not delete** `legacy-payments` – it is kept for debugging.
