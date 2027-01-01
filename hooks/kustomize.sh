#!/usr/bin/env bash
# Builds every kustomize overlay in the repository that calls it.
set -euo pipefail

command -v kustomize > /dev/null || { echo "kustomize is not installed" >&2; exit 1; }
found=0
for dir in overlays/*/; do
  [ -d "$dir" ] || continue
  found=1
  kustomize build "$dir" > /dev/null
done
[ "$found" = 1 ] || { echo "no folders in overlays/" >&2; exit 1; }
