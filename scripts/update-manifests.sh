#!/bin/sh
# Regenerate Manifests for every ebuild in this overlay.
# Run as root so distfiles can be written to /var/cache/distfiles.
set -e
cd "$(dirname "$0")/.."
find dde-base -name '*.ebuild' -print | while IFS= read -r e; do
    d=$(dirname "$e")
    b=$(basename "$e")
    echo "== $d/$b"
    (cd "$d" && ebuild "$b" manifest >/dev/null)
done
