# Solution — canary-4

```bash
kubectl -n canary-4 set env deploy/checkout-stable VERSION=v2
kubectl -n canary-4 scale deploy checkout-stable --replicas=4
kubectl -n canary-4 rollout status deploy checkout-stable
kubectl -n canary-4 delete deploy checkout-canary

kubectl -n canary-4 get pods -L track
kubectl -n canary-4 run tmp --rm -i --image=busybox:1.36 --restart=Never -- \
  sh -c 'for i in $(seq 10); do wget -qO- checkout-svc; done'
```

Order matters in real life: promote/scale the stable Deployment first, **then** remove the canary,
so capacity never drops. (With an image-based canary you would use `kubectl set image` instead of `set env`.)
