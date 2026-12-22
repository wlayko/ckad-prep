# Solution — secctx-3

The trap: the file already has **empty** `securityContext: {}` placeholders. If you add a new
`securityContext:` block *above* them, the key exists twice in the same map → kubectl rejects the file
(`key "securityContext" already set in map`) or, in some editors/tools, the later empty `{}` wins and
silently wipes your settings. **Fill in the existing keys** instead:

```yaml
    spec:
      containers:
      - name: billing
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo billing run by uid $(id -u); sleep 10; done"]
        resources: {}
        securityContext:                   # replaces the container-level {}
          allowPrivilegeEscalation: false
          privileged: false
          capabilities:
            drop: ["ALL"]
      dnsPolicy: ClusterFirst
      restartPolicy: Always
      securityContext:                     # replaces the pod-level {}
        runAsUser: 1001
        runAsGroup: 1001
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      terminationGracePeriodSeconds: 30
```

```bash
grep -n securityContext /opt/ckad/secctx-3/billing.yaml       # exactly 2 lines
kubectl apply -f /opt/ckad/secctx-3/billing.yaml
kubectl -n secctx-3 rollout status deploy billing
kubectl -n secctx-3 logs deploy/billing --tail=1               # billing run by uid 1001
```

Watch the **indentation**: the pod-level block is a sibling of `containers:`, the container-level block is
inside the container list item.
