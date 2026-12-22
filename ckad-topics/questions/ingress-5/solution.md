# Solution — ingress-5

```bash
kubectl -n ingress-5 expose deployment catalog --name=catalog-svc --port=80 --target-port=8080
kubectl -n ingress-5 get endpointslices -l kubernetes.io/service-name=catalog-svc

kubectl -n ingress-5 create ingress catalog --class=nginx \
  --rule="catalog.ckad.local/products*=catalog-svc:80"

# temporary pod: output goes to YOUR terminal, so redirect it into the file
kubectl -n ingress-5 run tmp --image=busybox:1.36 --rm -i --restart=Never -q -- \
  wget -qO- http://catalog-svc.ingress-5.svc.cluster.local > /opt/ckad/ingress-5/curl.txt
cat /opt/ckad/ingress-5/curl.txt
```

Notes
- Use `-i` (not `-it`) when redirecting output to a file – a TTY adds `\r` and prompts.
- `-q` hides "pod deleted" messages; otherwise remove that line from the file.
- DNS forms: `catalog-svc` (same namespace) · `catalog-svc.ingress-5` · `catalog-svc.ingress-5.svc.cluster.local`.
- `curlimages/curl` works as well: `kubectl run tmp --image=curlimages/curl --rm -i --restart=Never -q -- curl -s http://…`
