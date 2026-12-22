# Solution — netpol-1

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-ingress
  namespace: netpol-1
spec:
  podSelector: {}            # {} = every Pod in the namespace
  policyTypes:
  - Ingress                  # Ingress listed + no ingress rules = deny all incoming
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-api-to-db
  namespace: netpol-1
spec:
  podSelector:
    matchLabels:
      app: db                # the policy protects the db Pods (destination)
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: api           # source Pods (same namespace)
    ports:
    - protocol: TCP
      port: 5432
```

```bash
kubectl apply -f netpol.yaml
kubectl -n netpol-1 exec api -- wget -qO- -T 3 http://db-svc:5432     # db ok
kubectl -n netpol-1 exec web -- wget -qO- -T 3 http://db-svc:5432     # timeout
```

**Key ideas**
- `podSelector` = the Pods the policy **applies to** (for ingress: destination; for egress: source).
- Policies are additive (union). There is no "deny" rule – isolation comes from being selected.
- `ports.port` is the port on the **Pod** (targetPort), not the Service port.
- Do not add `Egress` to `policyTypes` unless you want to restrict outgoing traffic too.
