# Solution — init-1

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web-init
  namespace: init-1
  labels:
    app: web-init
spec:
  volumes:
  - name: www
    emptyDir: {}
  initContainers:                    # run to completion, in order, BEFORE the containers start
  - name: prepare
    image: busybox:1.36
    command: ["sh", "-c", "echo '<h1>Prepared by init</h1>' > /work/index.html"]
    volumeMounts:
    - name: www
      mountPath: /work
  containers:
  - name: web
    image: nginx:1.25-alpine
    volumeMounts:
    - name: www
      mountPath: /usr/share/nginx/html
```

```bash
kubectl apply -f web-init.yaml
kubectl -n init-1 expose pod web-init --name=web-init-svc --port=80
kubectl -n init-1 run tmp --image=busybox:1.36 --rm -i --restart=Never -q -- \
  wget -qO- http://web-init-svc > /opt/ckad/init-1/output.html
cat /opt/ckad/init-1/output.html
kubectl -n init-1 logs web-init -c prepare        # logs of the init container
```

Status while init runs: `Init:0/1`; failing init container: `Init:Error` / `Init:CrashLoopBackOff`.
