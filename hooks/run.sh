#!/usr/bin/env bash
# Runs the shared hooks in the repository that calls it.
# Usage: run.sh files <list> [file...] | message <file> | history
# <list> is standard, or the name of a list in this folder, such as go.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
mode=$1
shift

list=standard
if [ "$mode" = files ]; then
  list=$1
  shift
fi
source="$root/hooks/$list.yaml"
[ "$list" = standard ] && source="$root/.pre-commit-config.yaml"

# The hooks run in the calling repository, so paths into this one must be absolute
config="$root/.absolute.$list.yaml"
sed -e "s|\.github/linters/|$root/.github/linters/|" -e "s|SHARED_ROOT|$root|" "$source" > "$config.$$"
mv "$config.$$" "$config"

# betterleaks reads this file only when it is told to
if [ -f .betterleaksignore ]; then
  export BETTERLEAKS_IGNORE_FILE="$PWD/.betterleaksignore"
fi

# The shared workflow fills its cache this way, without checking any files
if [ "${SHARED_HOOKS_INSTALL_ONLY:-}" = 1 ]; then
  exec pre-commit install-hooks --config "$config"
fi

case $mode in
  files) pre-commit run --config "$config" --show-diff-on-failure --files "$@" ;;
  message) pre-commit run --config "$config" --hook-stage commit-msg --commit-msg-filename "$1" ;;
  history) pre-commit run betterleaks-history --config "$config" --hook-stage manual --all-files ;;
  *) echo "unknown mode: $mode" >&2; exit 2 ;;
esac
