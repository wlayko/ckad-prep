# res-1 — Requests and limits per container, and QoS classes

**Namespace:** `res-1`

## Task

1. Create a Pod `web-with-proxy` with two containers:

   | container | image | requests | limits |
   |---|---|---|---|
   | `web` | `nginx:1.25-alpine` | cpu `100m`, memory `128Mi` | cpu `250m`, memory `256Mi` |
   | `proxy` | `busybox:1.36` (command `sleep 3600`) | cpu `50m`, memory `32Mi` | cpu `100m`, memory `64Mi` |

2. Create a Pod `critical` (image `nginx:1.25-alpine`) that gets the QoS class **`Guaranteed`**,
   with cpu `200m` and memory `128Mi`.
