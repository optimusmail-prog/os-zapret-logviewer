#!/bin/sh
set -e

PKG_NAME="os-zapret-logviewer"
PKG_VERSION="0.1"
STAGE_DIR="/tmp/pkg-stage-${PKG_NAME}"
OUT_DIR="/tmp"

echo "Prepairing temp directory..."
rm -rf "$STAGE_DIR"
mkdir -p "${STAGE_DIR}/usr/local"
cp -R src/* "${STAGE_DIR}/usr/local/"

echo "Manifest generation..."
cat << 'EOF' > "${STAGE_DIR}/+MANIFEST"
{
  "name": "os-zapret-logviewer",
  "version": "0.1",
  "origin": "opnsense/os-zapret-logviewer",
  "comment": "Zapret Log Viewer plugin for OPNsense",
  "desc": "Web UI viewer with live grep filtering, syntax highlighting and auto-refresh for Zapret logs.",
  "maintainer": "optimusmail-prog@github.com",
  "www": "https://github.com",
  "prefix": "/usr/local",
  "arch": "FreeBSD:*:amd64",
  "licenses": ["BSD2CLAUSE"],
  "scripts": {
    "post-install": "/usr/sbin/service configd restart >/dev/null 2>&1 || true; rm -f /tmp/opnsense_menu_cache.xml; rm -rf /var/lib/php/tmp/*; /usr/local/sbin/configctl webgui restart >/dev/null 2>&1 || true",
    "post-deinstall": "/usr/sbin/service configd restart >/dev/null 2>&1 || true; rm -f /tmp/opnsense_menu_cache.xml; rm -rf /var/lib/php/tmp/*; /usr/local/sbin/configctl webgui restart >/dev/null 2>&1 || true"
  }
}
EOF

echo "Generation files list..."
find "${STAGE_DIR}/usr/local" -type f | sed "s|^${STAGE_DIR}||" > "${STAGE_DIR}/plist"

echo "Building package..."
pkg create -r "$STAGE_DIR" -m "$STAGE_DIR" -p "${STAGE_DIR}/plist" -o "$OUT_DIR"

echo "Clear temp files..."
rm -rf "$STAGE_DIR"

echo "Done! Package builded: ${PKG_NAME}-${PKG_VERSION}.pkg"
