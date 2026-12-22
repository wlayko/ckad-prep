# secctx-2 — Container-level: capabilities and read-only root filesystem

**Namespace:** `secctx-2`

## Task

Create a Pod `net-tools` in namespace `secctx-2` with one container named `tools`
(image `busybox:1.36`, command `sleep 3600`):

- drop **all** Linux capabilities, then add only `NET_ADMIN` and `SYS_TIME`
- the container's root filesystem must be **read-only**
- the container must not run privileged
- the application must still be able to write temporary files to `/tmp` (use an `emptyDir`)
