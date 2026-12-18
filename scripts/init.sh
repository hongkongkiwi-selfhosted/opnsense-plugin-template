#!/bin/sh
# Fill in template placeholders for a new plugin repository.
# Usage: sh scripts/init.sh <plugin-name> <title> [description]
set -eu
[ "$#" -ge 2 ] || { echo "usage: $0 <plugin-name> <title> [description]" >&2; exit 2; }
PLUGIN="$1"
TITLE="$2"
DESCRIPTION="${3:-${TITLE} plugin for OPNsense}"
case "$PLUGIN" in
    *[!a-z0-9-]*|"") echo "plugin-name must match [a-z0-9-]+" >&2; exit 2 ;;
esac
CLASS="$(printf '%s' "$PLUGIN" | awk -F- '{for (i=1;i<=NF;i++) printf "%s%s", toupper(substr($i,1,1)), substr($i,2)}')"
cd "$(cd "$(dirname "$0")/.." && pwd)"
PLUGIN="$PLUGIN" CLASS="$CLASS" TITLE="$TITLE" DESCRIPTION="$DESCRIPTION" \
  perl -pi -e 's/\{\{PLUGIN\}\}/$ENV{PLUGIN}/g; s/\{\{CLASS\}\}/$ENV{CLASS}/g; s/\{\{TITLE\}\}/$ENV{TITLE}/g; s/\{\{DESCRIPTION\}\}/$ENV{DESCRIPTION}/g' \
  Makefile pkg-descr AGENTS.md README.md scripts/build-pkg.sh templates/release.yml
mkdir -p .github/workflows
mv templates/release.yml .github/workflows/release.yml
rmdir templates
echo "Initialized os-${PLUGIN} (class ${CLASS})."
