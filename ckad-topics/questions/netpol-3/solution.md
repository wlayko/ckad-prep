# Solution — netpol-3

Read every policy and note which labels it expects:

```bash
kubectl -n netpol-3 get netpol
kubectl -n netpol-3 describe netpol
```

| Policy | Applies to | Allows | Needed label on newpod |
|---|---|---|---|
| default-deny-all | all pods | nothing (in + out) | – |
| allow-dns | all pods | egress 53 | – |
| client-egress | `role=client` | egress to web/storage/db :80 | **`role=client`** |
| web-ingress | `app=web` | ingress from `web-access=true` | **`web-access=true`** |
| storage-ingress | `app=storage` | ingress from `storage-access=true` | **`storage-access=true`** |
| db-ingress | `app=db` | ingress from `db-access=true` | (do **not** add) |

Traffic must be allowed on **both** ends: egress of the source **and** ingress of the destination.

```bash
kubectl -n netpol-3 label pod newpod role=client web-access=true storage-access=true
kubectl -n netpol-3 get pod newpod --show-labels

kubectl -n netpol-3 exec newpod -- wget -qO- -T 3 http://web-svc       # web ok
kubectl -n netpol-3 exec newpod -- wget -qO- -T 3 http://storage-svc   # storage ok
kubectl -n netpol-3 exec newpod -- wget -qO- -T 3 http://db-svc        # timeout
```
