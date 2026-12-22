# Solution — nodeport-3

```bash
kubectl -n nodeport-3 get deploy echo -o jsonpath='{.spec.selector.matchLabels}'; echo   # app=echo, component=api
kubectl -n nodeport-3 expose deploy echo --name=echo-np --type=NodePort --port=80 --target-port=5678 \
  --dry-run=client -o yaml > echo-np.yaml       # copies the selector for you
```

Edit to two named ports with fixed nodePorts:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: echo-np
  namespace: nodeport-3
spec:
  type: NodePort
  selector:
    app: echo
    component: api
  ports:
  - name: http
    port: 80
    targetPort: 5678
    nodePort: 32080
  - name: admin
    port: 81
    targetPort: 5679
    nodePort: 32081
```

```bash
kubectl apply -f echo-np.yaml
curl http://<node-ip>:32080 ; curl http://<node-ip>:32081
```

> `containerPort` in the Pod spec is informational – traffic reaches any port the process listens on.
> Without declared ports, `kubectl expose` needs `--port` (and `--target-port` if it differs).
