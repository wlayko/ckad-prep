# Solution — nodeport-1

`kubectl expose` cannot set the nodePort → generate YAML and add it:

```bash
kubectl -n nodeport-1 expose deployment frontend --name=frontend-np --type=NodePort \
  --port=8080 --target-port=80 --dry-run=client -o yaml > np.yaml
```

```yaml
apiVersion: v1
kind: Service
metadata:
  name: frontend-np
  namespace: nodeport-1
spec:
  type: NodePort
  selector:
    app: frontend
  ports:
  - port: 8080          # ClusterIP port (inside the cluster)
    targetPort: 80      # container port
    nodePort: 30080     # on every node (default range 30000-32767)
    protocol: TCP
```

```bash
kubectl apply -f np.yaml
kubectl get nodes -o wide                        # INTERNAL-IP
curl http://$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[0].address}'):30080
```

Alternative: `kubectl -n nodeport-1 create service nodeport frontend-np --tcp=8080:80 --node-port=30080`
– but that sets the selector to `app=frontend-np`; fix it to `app=frontend`.
