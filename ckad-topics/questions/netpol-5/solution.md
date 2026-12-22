# Solution — netpol-5

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny-egress, namespace: netpol-5}
spec:
  podSelector: {}
  policyTypes: [Egress]
  egress:
  - ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: fetcher-external, namespace: netpol-5}
spec:
  podSelector:
    matchLabels: {app: fetcher}
  policyTypes: [Egress]
  egress:
  - to:
    - ipBlock:
        cidr: 0.0.0.0/0
        except:
        - 10.0.0.0/8
        - 172.16.0.0/12
        - 192.168.0.0/16
    ports:                         # same rule → (ipBlock) AND (port 80 OR 443)
    - {protocol: TCP, port: 80}
    - {protocol: TCP, port: 443}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: worker-to-fetcher, namespace: netpol-5}
spec:
  podSelector:
    matchLabels: {app: worker}
  policyTypes: [Egress]
  egress:
  - to:
    - podSelector:
        matchLabels: {app: fetcher}
    ports:
    - {protocol: TCP, port: 8080}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: fetcher-from-worker, namespace: netpol-5}
spec:
  podSelector:
    matchLabels: {app: fetcher}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: {app: worker}
    ports:
    - {protocol: TCP, port: 8080}
```

```bash
kubectl -n netpol-5 exec worker   -- wget -qO- -T 3 http://fetcher-svc:8080   # fetcher ok
kubectl -n netpol-5 exec intruder -- wget -qO- -T 3 http://fetcher-svc:8080   # timeout (egress denied)
```

Notes
- When **both** ends are isolated, a connection needs egress on the source **and** ingress on the destination.
- `ipBlock` is meant for cluster-external IPs; Pod IPs are matched with pod/namespace selectors.
- A pod selected by several policies gets the **union** of everything they allow.
