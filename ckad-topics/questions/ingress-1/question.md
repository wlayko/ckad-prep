# ingress-1 — Create an Ingress for an existing Service

**Namespace:** `ingress-1`

Deployment `web` and Service `web-svc` (port 80) exist in namespace `ingress-1`.

## Task

Create an Ingress named `web-ingress` in namespace `ingress-1`:

- IngressClass `nginx`
- host `web.ckad.local`
- path `/` with pathType `Prefix`
- backend: Service `web-svc`, port `80`
