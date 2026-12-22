# 01-secret — Move application credentials into a Secret

**Namespace:** `ckad25-01`

The running `web` Pod has two literal environment variables in its `app` container.
Read their current values. Put both keys in an Opaque Secret named `app-secret`.
Recreate the Pod with the same name, container and image. Import the Secret with
`envFrom.secretRef`, remove the two literal entries, and verify that the
application still sees the original values.
