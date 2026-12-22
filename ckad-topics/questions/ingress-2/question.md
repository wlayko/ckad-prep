# ingress-2 — Fan-out Ingress: several paths, Exact vs Prefix, port by name

**Namespace:** `ingress-2`

Services `api-svc` and `shop-svc` exist in namespace `ingress-2`. Inspect them to see their ports.

## Task

Create an Ingress named `store-ingress` (IngressClass `nginx`) for host `store.ckad.local` with two rules:

| Path | pathType | Backend |
|---|---|---|
| `/api` | `Prefix` | Service `api-svc`, port **number** `8080` |
| `/shop/checkout` | `Exact` | Service `shop-svc`, port **name** `web` |
