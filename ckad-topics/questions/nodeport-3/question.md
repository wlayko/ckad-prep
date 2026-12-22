# nodeport-3 — Multi-port NodePort for an app on non-standard ports

**Namespace:** `nodeport-3`

Deployment `echo` serves its API on container port **5678** and an admin page on **5679**.
The Pod spec declares **no** `containerPort`s.

## Task

Create a NodePort Service `echo-np` that selects the Pods of `echo` with two ports:

| name | port | targetPort | nodePort |
|---|---|---|---|
| `http` | `80` | `5678` | `32080` |
| `admin` | `81` | `5679` | `32081` |
