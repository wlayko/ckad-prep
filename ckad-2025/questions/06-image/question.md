# 06-image — Build, tag and archive an image

Use the engine reported by setup (Docker or Podman) on the control-plane host.
Build `myapp:v1` from the supplied `work/06-image/app/` build context. Keep its
default command, which prints the contents of `release.txt`. Add a second tag
`registry.local/myapp:v1`. Save that tagged image to `work/06-image/myapp.tar`
as a Docker-save or OCI image archive. No registry is needed.
