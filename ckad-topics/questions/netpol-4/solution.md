# Solution — netpol-4

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-prometheus
  namespace: netpol-4
spec:
  podSelector:
    matchLabels:
      app: metrics-api
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:          # ONE list item (one "-") containing BOTH selectors → AND
        matchLabels:
          team: monitoring
      podSelector:
        matchLabels:
          app: prometheus
    ports:
    - protocol: TCP
      port: 9090
```

**The dash matters:**

```yaml
# AND – pods with app=prometheus IN namespaces with team=monitoring      ✅
    - namespaceSelector: {matchLabels: {team: monitoring}}
      podSelector: {matchLabels: {app: prometheus}}

# OR – ANY pod in team=monitoring namespaces, OR app=prometheus pods in netpol-4   ❌
    - namespaceSelector: {matchLabels: {team: monitoring}}
    - podSelector: {matchLabels: {app: prometheus}}
```

A `podSelector` alone in `from` only matches Pods in the **policy's own namespace**.

```bash
kubectl get ns --show-labels | grep netpol-4
kubectl -n netpol-4-mon   exec prometheus -- wget -qO- -T 3 http://metrics-svc.netpol-4:9090   # ok
kubectl -n netpol-4-mon   exec grafana    -- wget -qO- -T 3 http://metrics-svc.netpol-4:9090   # timeout
kubectl -n netpol-4-other exec prometheus -- wget -qO- -T 3 http://metrics-svc.netpol-4:9090   # timeout
```

Every namespace automatically has the label `kubernetes.io/metadata.name=<name>` – handy to select one namespace by name.
