# Solution — canary-1

```bash
cp /opt/ckad/canary-1/web-stable.yaml canary.yaml
vi canary.yaml      # name, replicas, BOTH selector + template labels, VERSION
```

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-canary
  namespace: canary-1
spec:
  replicas: 1
  selector:
    matchLabels: {app: web, track: canary}
  template:
    metadata:
      labels: {app: web, track: canary}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        env:
        - name: VERSION
          value: "v2"
        # command/ports unchanged
```

```bash
kubectl apply -f canary.yaml

# Service: drop the 'track' key so it selects the shared label only
kubectl -n canary-1 edit svc web-svc          # selector: {app: web}
#   (kubectl patch with a merge would KEEP track – use edit, or a JSON patch:)
kubectl -n canary-1 patch svc web-svc --type=json -p '[{"op":"remove","path":"/spec/selector/track"}]'

kubectl -n canary-1 get endpointslices -l kubernetes.io/service-name=web-svc   # 5 endpoints
kubectl -n canary-1 run tmp --rm -i --image=busybox:1.36 --restart=Never -- \
  sh -c 'for i in $(seq 20); do wget -qO- web-svc; done' | sort | uniq -c
```

**How the split works:** the Service load-balances over all matching endpoints, so the traffic ratio ≈ the
Pod ratio: 4 stable : 1 canary = 80 % : 20 %. Change the ratio by scaling the Deployments.
