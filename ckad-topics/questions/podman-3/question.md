# podman-3 — Re-tag an image, run a container from it, save the new tag

**Tools:** `podman` (or `docker`)

The image `legacy-app:latest` exists locally.

## Task

1. Tag `legacy-app:latest` additionally as **`registry.ckad.local:5000/team-a/legacy-app:3.0`**.
2. Run a **detached** container named `legacy-test` from the **new** tag, publishing host port **18080**
   to container port **8080**.
3. Save the response of `http://localhost:18080` to `/opt/ckad/podman-3/response.txt`.
4. Save the image `registry.ckad.local:5000/team-a/legacy-app:3.0` (docker-archive) to
   `/opt/ckad/podman-3/legacy-app-3.0.tar`. The archive must contain that exact name and tag.
