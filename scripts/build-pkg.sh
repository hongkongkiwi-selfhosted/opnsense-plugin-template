#!/bin/sh
# Build a native FreeBSD/OPNsense .pkg archive (os-{{PLUGIN}}-<version>.pkg).
# Run on FreeBSD/OPNsense; expects the plugin tree in src/ and an optional
# daemon binary in dist/.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PLUGIN="{{PLUGIN}}"
CLASS="{{CLASS}}"
PACKAGE="os-${PLUGIN}"
DEFAULT_ABI="$(pkg config ABI 2>/dev/null || echo FreeBSD:14:amd64)"
ABI="${ABI:-${DEFAULT_ABI}}"
VERSION="$(awk -F= '/^PLUGIN_VERSION/ {gsub(/[ \t]/, "", $2); print $2; exit}' "$REPO_ROOT/Makefile" 2>/dev/null || echo 0.1.0)"
COMMENT="$(awk -F= '/^PLUGIN_COMMENT/ {sub(/^[ \t]+/, "", $2); print $2; exit}' "$REPO_ROOT/Makefile" 2>/dev/null || echo "")"
STAGE="$REPO_ROOT/dist/pkg-stage"
OUT_DIR="$REPO_ROOT/dist"

rm -rf "$STAGE"
mkdir -p "$STAGE/usr/local" "$OUT_DIR"
cp -R "$REPO_ROOT/src/etc" "$REPO_ROOT/src/opnsense" "$STAGE/usr/local/"

find "$STAGE/usr/local/opnsense/scripts" -type f -exec chmod 0755 {} + 2>/dev/null || true
find "$STAGE/usr/local/etc/rc.d" "$STAGE/usr/local/etc/rc.syshook.d/start" -type f -exec chmod 0755 {} + 2>/dev/null || true

(cd "$STAGE" && find usr -type f | sed 's|^|/|' | sort) > "$STAGE/plist"

cat >"$STAGE/+MANIFEST" <<EOF
name: "${PACKAGE}"
version: "${VERSION}"
origin: "sysutils/${PACKAGE}"
categories: ["sysutils"]
licenses: ["BSD2CLAUSE"]
comment: "${COMMENT}"
www: "https://github.com/hongkongkiwi-selfhosted/opnsense-os-${PLUGIN}"
maintainer: "andy@starship.nexus"
prefix: "/"
abi: "${ABI}"
desc: "OPNsense plugin ${PLUGIN}."
scripts: {
  post-install: "if [ -x /usr/local/sbin/configctl ]; then /usr/local/sbin/configctl template reload OPNsense/${CLASS} >/dev/null 2>&1 || true; fi\nif [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_INSTALL; fi"
  pre-deinstall: "true"
  post-deinstall: "if [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_DEINSTALL; fi"
}
EOF

if command -v pkg >/dev/null 2>&1 && [ "$(uname -s)" = "FreeBSD" ]; then
    pkg create -M "$STAGE/+MANIFEST" -r "$STAGE" -p "$STAGE/plist" -o "$OUT_DIR"
    ls -lh "$OUT_DIR/${PACKAGE}-${VERSION}.pkg"
else
    echo "==> Staged FreeBSD package manifest & plist in $STAGE (run on FreeBSD with 'pkg create' to emit .pkg)"
fi
