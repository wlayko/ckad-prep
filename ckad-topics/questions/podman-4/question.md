# podman-4 — Load an image from a tarball, inspect it, rebuild with build args

**Tools:** `podman` (or `docker`)

## Task

1. Load the image stored in `/opt/ckad/podman-4/mystery.tar`.
2. Write the loaded image's **repository:tag** to `/opt/ckad/podman-4/image-name.txt`
   (a `localhost/` prefix is accepted).
3. Write the value of its label `org.opencontainers.image.version` to `/opt/ckad/podman-4/version.txt`.
4. `/opt/ckad/podman-4/build/Containerfile` uses the build arguments `BASE_TAG` and `RELEASE`.
   Build it as **`mystery-tool:7.5`** with `BASE_TAG` set to the tag of the loaded image and `RELEASE=7.5.0`.
5. Save `mystery-tool:7.5` to `/opt/ckad/podman-4/mystery-tool-7.5.tar`.
