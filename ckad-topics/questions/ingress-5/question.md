# ingress-5 — End to end: Deployment → Service → Ingress

**Namespace:** `ingress-5`

Deployment `catalog` runs in namespace `ingress-5`. Its container listens on port **8080**. There is no Service yet.

## Task

1. Expose the Deployment with a ClusterIP Service `catalog-svc` on port **80**, forwarding to container port **8080**.
2. Create an Ingress `catalog` (IngressClass `nginx`) for host `catalog.ckad.local`:
   path `/products`, pathType `Prefix`, backend `catalog-svc:80`.
3. From a **temporary Pod inside the cluster**, fetch `http://catalog-svc.ingress-5.svc.cluster.local` and
   save the response body to `/opt/ckad/ingress-5/curl.txt` (on this machine).
