# init-4 — Native sidecar: an initContainer with restartPolicy Always

**Namespace:** `init-4`   (requires Kubernetes ≥ 1.29)

## Task

Create a Pod `app-with-sidecar` in namespace `init-4` with:

- an `emptyDir` volume `logs` mounted at `/logs` in both containers below
- a **native sidecar** named `log-shipper` (`busybox:1.36`), defined as an **initContainer** that keeps running
  for the lifetime of the Pod, with command `sh -c 'touch /logs/app.log; tail -F /logs/app.log'`
- a main container `app` (`busybox:1.36`) with command
  `sh -c 'while true; do echo "$(date) order processed" >> /logs/app.log; sleep 2; done'`

The logs of `log-shipper` must show the lines the app writes.
