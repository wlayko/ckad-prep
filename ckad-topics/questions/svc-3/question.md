# svc-3 — Endpoints exist but connections fail: targetPort and named ports

**Namespace:** `svc-3`

Deployment `inventory` serves its application on one container port and metrics on another.
Neither Service `inventory-svc` nor Service `inventory-metrics` works.

## Task

**Without changing the Deployment**, fix both Services so that:

1. `http://inventory-svc:80` returns the application page.
2. `http://inventory-metrics:9100` returns the metrics page.

Inspect the Deployment's container ports first.
