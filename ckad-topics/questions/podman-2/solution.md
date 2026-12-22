# Solution — podman-2

```dockerfile
# /opt/ckad/podman-2/src/Containerfile.prod
FROM docker.io/library/alpine:3.20
LABEL maintainer="ckad@example.com"
ENV APP_ENV=production
COPY app.sh /usr/local/bin/app.sh
RUN chmod +x /usr/local/bin/app.sh
USER 1001
ENTRYPOINT ["/usr/local/bin/app.sh"]
```

```bash
cd /opt/ckad/podman-2/src
podman build -f Containerfile.prod -t ckad-api:2.0.1 -t ckad-api:latest .
#   or: podman build ... -t ckad-api:2.0.1 . && podman tag ckad-api:2.0.1 ckad-api:latest

podman run --rm ckad-api:2.0.1                  # ckad-api running as uid 1001 in production
podman inspect ckad-api:2.0.1 --format '{{.Config.User}} {{.Config.Entrypoint}} {{.Config.Labels}}'

podman save --format oci-archive -o /opt/ckad/podman-2/ckad-api-2.0.1.tar ckad-api:2.0.1
tar -tf /opt/ckad/podman-2/ckad-api-2.0.1.tar   # oci-layout, index.json, blobs/sha256/…
```

Notes
- `COPY --chmod=755 app.sh /usr/local/bin/app.sh` also works (BuildKit/buildah) instead of `RUN chmod`.
- Docker: `docker save` always writes a docker-archive (Docker ≥ 25 also includes `oci-layout`/`index.json`).
- `ENTRYPOINT` = fixed executable; `CMD` = default arguments that `podman run IMAGE args` replaces.
