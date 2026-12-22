# Solution — netpol-2

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: frontend-egress
  namespace: netpol-2
spec:
  podSelector:
    matchLabels:
      app: frontend          # egress policy → selects the SOURCE pods
  policyTypes:
  - Egress
  egress:
  - to:                      # rule 1: backend on 8080
    - podSelector:
        matchLabels:
          app: backend
    ports:
    - protocol: TCP
      port: 8080
  - ports:                   # rule 2: DNS to anywhere (no "to" = any destination)
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
```

**Why two rules?** Items in the `egress` list are **OR**ed. Inside **one** rule, `to` and `ports` are **AND**ed.
If you put port 53 in the backend rule, DNS is only allowed *to backend pods* → name resolution
fails and `wget backend-svc` breaks even though the backend rule looks correct.

Stricter DNS rule (optional):

```yaml
  - to:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: kube-system
      podSelector:
        matchLabels:
          k8s-app: kube-dns
    ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
```

```bash
kubectl -n netpol-2 exec frontend -- wget -qO- -T 3 http://backend-svc:8080   # backend ok
kubectl -n netpol-2 exec frontend -- wget -qO- -T 3 http://cache-svc:6379     # times out
```
