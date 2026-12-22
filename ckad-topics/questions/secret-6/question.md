# secret-6 — Special Secret types: TLS and docker-registry (imagePullSecrets)

**Namespace:** `secret-6`

A certificate and key exist at `/opt/ckad/secret-6/tls.crt` and `/opt/ckad/secret-6/tls.key`.
ServiceAccount `deployer` already exists.

## Task

1. Create a **TLS** Secret named `shop-tls` from that certificate and key.
2. Create a **docker-registry** Secret named `private-reg` with:
   server `registry.ckad.local:5000`, username `ci-bot`, password `r3g1stry-pw`, email `ci@ckad.local`.
3. Configure ServiceAccount `deployer` so that **every Pod using it automatically gets** `private-reg`
   as an image pull secret.
4. Create a Pod `shop` (image `nginx:1.25-alpine`) that runs with ServiceAccount `deployer`.
