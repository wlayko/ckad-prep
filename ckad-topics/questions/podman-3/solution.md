# Solution — podman-3

```bash
podman tag legacy-app:latest registry.ckad.local:5000/team-a/legacy-app:3.0
podman images | grep legacy-app          # same IMAGE ID, two names

podman run -d --name legacy-test -p 18080:8080 registry.ckad.local:5000/team-a/legacy-app:3.0
podman ps                                # PORTS 0.0.0.0:18080->8080/tcp
curl -s http://localhost:18080 > /opt/ckad/podman-3/response.txt

podman save -o /opt/ckad/podman-3/legacy-app-3.0.tar registry.ckad.local:5000/team-a/legacy-app:3.0
tar -xOf /opt/ckad/podman-3/legacy-app-3.0.tar manifest.json; echo
```

Notes
- `-p HOST:CONTAINER` – the left side is the host port.
- `podman save` with an image **ID** instead of a name writes no tag into the archive – always save by name:tag.
- Useful: `podman logs legacy-test`, `podman exec -it legacy-test sh`, `podman stop/rm legacy-test`.
- Pushing would be `podman push registry.ckad.local:5000/team-a/legacy-app:3.0` (that registry does not exist here).
