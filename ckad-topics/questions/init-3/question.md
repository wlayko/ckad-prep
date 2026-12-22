# init-3 — Add several ordered InitContainers to an existing Deployment

**Namespace:** `init-3`

Deployment `config-app` crashes because its config file `/config/app.conf` does not exist. The Pod already has
an `emptyDir` volume `config` mounted at `/config` in the main container.

## Task

Add **two** initContainers (both `busybox:1.36`, both mounting `config` at `/config`) that run in this order:

1. `init-base` — writes the line `env=prod` to `/config/app.conf`
2. `init-extra` — **appends** the line `feature=on` to `/config/app.conf`

The Deployment must roll out successfully. The main container prints the file at startup – its log must show
`env=prod` followed by `feature=on`.
