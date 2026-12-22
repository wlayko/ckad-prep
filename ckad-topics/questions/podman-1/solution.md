# Solution — podman-1

```bash
cd /opt/ckad/podman-1/app
podman build -t ckad-web:1.0 .                 # "." = build context (Dockerfile/Containerfile found there)
podman images | grep ckad-web                   # localhost/ckad-web   1.0

podman save --format docker-archive -o /opt/ckad/podman-1/ckad-web-1.0.tar ckad-web:1.0
tar -tf /opt/ckad/podman-1/ckad-web-1.0.tar | head    # manifest.json, layer blobs, …
```

Docker equivalent: `docker build -t ckad-web:1.0 . && docker save -o /opt/ckad/podman-1/ckad-web-1.0.tar ckad-web:1.0`

**Watch out for**
- exact **name:tag** (podman stores it as `localhost/ckad-web:1.0` – that is fine)
- exact **output path and file name**
- **format**: `docker-archive` (podman default) vs `oci-archive` vs `oci-dir`
- `-f <file>` if the Containerfile has a non-default name; the last argument is always the context dir
