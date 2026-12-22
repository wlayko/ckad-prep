# Solution — podman-4

```bash
podman load -i /opt/ckad/podman-4/mystery.tar          # "Loaded image: localhost/mystery-tool:7.4"
podman images | grep mystery
echo "localhost/mystery-tool:7.4" > /opt/ckad/podman-4/image-name.txt

podman inspect mystery-tool:7.4 --format '{{index .Config.Labels "org.opencontainers.image.version"}}' \
  > /opt/ckad/podman-4/version.txt
#   or: podman inspect mystery-tool:7.4 | grep -A5 Labels

cd /opt/ckad/podman-4/build
podman build --build-arg BASE_TAG=7.4 --build-arg RELEASE=7.5.0 -t mystery-tool:7.5 .
podman inspect mystery-tool:7.5 --format '{{.Config.Labels}}'

podman save -o /opt/ckad/podman-4/mystery-tool-7.5.tar mystery-tool:7.5
```

Notes
- An `ARG` declared **before** `FROM` can only be used in the `FROM` line; re-declare it after `FROM` to use it later.
- `podman load` reads docker-archive and oci-archive; `podman import` is something else (creates an image from a plain rootfs tarball).
- Docker: `docker load -i …`, `docker inspect --format …`, `docker build --build-arg …` – same flags.
