# init-1 — InitContainer prepares content in a shared volume

**Namespace:** `init-1`

## Task

1. Create a Pod `web-init` with label `app=web-init`:
   - an `emptyDir` volume `www`
   - an **initContainer** `prepare` (`busybox:1.36`) that writes `<h1>Prepared by init</h1>` to `/work/index.html`
     (`www` mounted at `/work`)
   - a container `web` (`nginx:1.25-alpine`) that serves `www` from `/usr/share/nginx/html`
2. Expose the Pod with a ClusterIP Service `web-init-svc` on port 80.
3. From a **temporary Pod**, fetch `http://web-init-svc` and save the response to `/opt/ckad/init-1/output.html`.
