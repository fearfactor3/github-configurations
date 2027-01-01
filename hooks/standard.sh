#!/usr/bin/env bash
# Runs the standard hooks of this repository in the repository that calls it.
# Usage: standard.sh files [file...] | message <file> | history
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
mode=$1
shift

# The hooks run in the calling repository, so the rule files need absolute paths
config="$root/.pre-commit-config.absolute.yaml"
sed "s|\.github/linters/|$root/.github/linters/|" "$root/.pre-commit-config.yaml" > "$config.$$"
mv "$config.$$" "$config"

case $mode in
  files) pre-commit run --config "$config" --show-diff-on-failure --files "$@" ;;
  message) pre-commit run --config "$config" --hook-stage commit-msg --commit-msg-filename "$1" ;;
  history) pre-commit run betterleaks-history --config "$config" --hook-stage manual --all-files ;;
  *) echo "unknown mode: $mode" >&2; exit 2 ;;
esac
