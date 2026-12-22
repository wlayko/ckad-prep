# ingress-4 — Multiple hosts, TLS, default backend and an annotation

**Namespace:** `ingress-4`

Services `main-svc`, `docs-svc` and `fallback-svc` (all port 80) exist. A wildcard certificate for `*.ckad.local`
is at `/opt/ckad/ingress-4/tls.crt` and `/opt/ckad/ingress-4/tls.key`.

## Task

1. Create a TLS Secret `ckad-tls` from the certificate and key.
2. Create an Ingress `portal` (IngressClass `nginx`) with:
   - host `www.ckad.local`, path `/` (Prefix) → `main-svc:80`
   - host `docs.ckad.local`, path `/` (Prefix) → `docs-svc:80`
   - TLS for **both** hosts using Secret `ckad-tls`
   - a **default backend** `fallback-svc:80` for requests that match no rule
   - the annotation `nginx.ingress.kubernetes.io/ssl-redirect: "true"`
