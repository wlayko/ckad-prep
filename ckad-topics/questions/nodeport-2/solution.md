# Solution — nodeport-2

```bash
kubectl -n nodeport-2 patch svc reports-svc -p '{"spec":{"type":"NodePort","ports":[{"port":80,"targetPort":8080,"nodePort":31000}]}}'
#   or: kubectl -n nodeport-2 edit svc reports-svc   → type: NodePort, add nodePort: 31000

kubectl -n nodeport-2 get svc reports-svc         # 80:31000/TCP
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
curl -s http://$NODE_IP:31000 > /opt/ckad/nodeport-2/out.txt
cat /opt/ckad/nodeport-2/out.txt
```

> A strategic-merge patch on `ports` matches entries by `port`, so the existing entry is updated.
> Switching back to ClusterIP requires removing `nodePort` as well.
