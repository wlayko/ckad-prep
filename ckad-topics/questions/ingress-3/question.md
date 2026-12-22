# ingress-3 — Fix a broken Ingress (and the Service behind it)

**Namespace:** `ingress-3`

Users of `http://blog.ckad.local/` get errors. Deployment `blog`, Service `blog-service` and Ingress
`blog-ingress` exist in namespace `ingress-3`.

## Task

1. Fix the setup so that Ingress `blog-ingress` routes `/` for host `blog.ckad.local` to the Pods of
   Deployment `blog` through Service `blog-service` (use the Service's port).
   Do not rename or delete the Deployment or the Service.
2. The manifest `/opt/ckad/ingress-3/blog-admin.yaml` for a second Ingress `blog-admin` fails to apply.
   Fix the file in place and apply it. It should route host `admin.blog.ckad.local`, path `/admin`
   (Prefix) to `blog-service`.
