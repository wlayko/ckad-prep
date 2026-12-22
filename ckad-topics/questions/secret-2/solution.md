# Solution — secret-2

`--from-env-file` turns every `KEY=value` line into its own key.
(`--from-file=app.env` would create ONE key called `app.env` – a classic mistake.)

```bash
kubectl -n secret-2 create secret generic payment-config --from-env-file=/opt/ckad/secret-2/app.env
kubectl -n secret-2 get secret payment-config -o yaml        # 3 keys under .data

kubectl -n secret-2 edit deploy payment-api
```

```yaml
    spec:
      containers:
      - name: api
        image: nginx:1.25-alpine
        envFrom:
        - prefix: PAY_
          secretRef:
            name: payment-config
```

Imperative alternative (adds envFrom for you):

```bash
kubectl -n secret-2 set env deploy/payment-api --from=secret/payment-config --prefix=PAY_ -c api
```

Verify:

```bash
kubectl -n secret-2 rollout status deploy/payment-api
kubectl -n secret-2 exec deploy/payment-api -c api -- printenv | grep PAY_
```

> Careful: `kubectl set env --from=secret/...` writes one `env:` entry per key (with `secretKeyRef`), not `envFrom`.
> Both work at runtime, but this task asks for `envFrom` with a prefix – check the YAML.
