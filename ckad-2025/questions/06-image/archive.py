"""Check a saved image without extracting files or loading tags into the engine."""
import hashlib
import json
import sys
import tarfile

TAG = "registry.local/myapp:v1"


def contains_image(archive, image_id):
    def read(path):
        with archive.extractfile(path) as stream:
            return stream.read()

    def blob(descriptor):
        algorithm, digest = descriptor["digest"].split(":", 1)
        return f"blobs/{algorithm}/{digest}"

    def matches(config, layers, manifest_matches=False):
        config_id = hashlib.sha256(read(config)).hexdigest()
        return (
            (manifest_matches or config_id == image_id)
            and bool(layers)
            and all(archive.getmember(path).isfile() for path in layers)
        )

    if "manifest.json" in archive.getnames():
        for manifest in json.loads(read("manifest.json")):
            if TAG in (manifest.get("RepoTags") or []) and matches(
                manifest["Config"], manifest["Layers"]
            ):
                return True

    if "index.json" in archive.getnames():
        def oci_image(descriptor, tagged=False, manifest_matches=False):
            refs = descriptor.get("annotations", {})
            tagged = tagged or TAG in (
                refs.get("org.opencontainers.image.ref.name"),
                refs.get("io.containerd.image.name"),
            )
            payload = read(blob(descriptor))
            digest = hashlib.sha256(payload).hexdigest()
            if descriptor["digest"] != f"sha256:{digest}":
                return False
            # Engines may identify a tag by its index, manifest or image config.
            manifest_matches = manifest_matches or digest == image_id
            document = json.loads(payload)
            if "manifests" in document:
                return any(
                    oci_image(child, tagged, manifest_matches)
                    for child in document["manifests"]
                    if child.get("annotations", {}).get("vnd.docker.reference.type") != "attestation-manifest"
                )
            return tagged and matches(
                blob(document["config"]), [blob(layer) for layer in document["layers"]], manifest_matches
            )

        return any(oci_image(entry) for entry in json.loads(read("index.json"))["manifests"])
    return False


if __name__ == "__main__":
    try:
        with tarfile.open(sys.argv[1]) as archive:
            ok = contains_image(archive, sys.argv[2].split(":")[-1])
    except (OSError, tarfile.TarError, ValueError, KeyError, TypeError, AttributeError) as exc:
        sys.exit(f"Cannot read image archive: {exc}")
    sys.exit(0 if ok else "Archive does not contain the expected tagged image and layers.")
