# Solution — secret-6

```bash
kubectl -n secret-6 create secret tls shop-tls \
  --cert=/opt/ckad/secret-6/tls.crt --key=/opt/ckad/secret-6/tls.key

kubectl -n secret-6 create secret docker-registry private-reg \
  --docker-server=registry.ckad.local:5000 \
  --docker-username=ci-bot --docker-password=r3g1stry-pw --docker-email=ci@ckad.local

# attach the pull secret to the ServiceAccount
kubectl -n secret-6 patch serviceaccount deployer -p '{"imagePullSecrets":[{"name":"private-reg"}]}'

kubectl -n secret-6 run shop --image=nginx:1.25-alpine --overrides='{"spec":{"serviceAccountName":"deployer"}}'
```

or as YAML:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: shop
  namespace: secret-6
spec:
  serviceAccountName: deployer
  containers:
  - name: shop
    image: nginx:1.25-alpine
```

Check: the ServiceAccount admission controller copies the SA's pull secrets into the Pod:

```bash
kubectl -n secret-6 get pod shop -o jsonpath='{.spec.imagePullSecrets}'; echo
kubectl -n secret-6 get secret private-reg -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d; echo
```

**Secret types to know:** `Opaque` (generic), `kubernetes.io/tls` (keys `tls.crt` / `tls.key`),
`kubernetes.io/dockerconfigjson` (key `.dockerconfigjson`), `kubernetes.io/service-account-token`.
You can also put `imagePullSecrets:` directly in a Pod spec instead of on the ServiceAccount.
