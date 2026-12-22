# 03-ingress-host — Route a hostname to a Service

**Namespace:** `ckad25-03`

`host-ing` currently has only a default backend. Add an HTTP rule for
`web.example.com`. Its `/` prefix must forward to `app-svc` on Service port `80`.
The existing default backend may stay.
