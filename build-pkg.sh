#!/bin/sh
set -e

PKG_NAME="os-zapret-logviewer"
PKG_VERSION="0.1"
STAGE_DIR="/tmp/pkg-stage-${PKG_NAME}"
OUT_DIR="/tmp"

echo "1. Подготовка временной директории сборки..."
rm -rf "$STAGE_DIR"
mkdir -p "${STAGE_DIR}/usr/local"
cp -R src/* "${STAGE_DIR}/usr/local/"

echo "2. Генерация манифеста пакета (+MANIFEST)..."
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

echo "3. Генерация списка файлов (plist)..."
find "${STAGE_DIR}/usr/local" -type f | sed "s|^${STAGE_DIR}||" > "${STAGE_DIR}/plist"

echo "4. Сборка пакета .pkg..."
pkg create -r "$STAGE_DIR" -m "$STAGE_DIR" -p "${STAGE_DIR}/plist" -o "$OUT_DIR"

echo "5. Очистка временных файлов..."
rm -rf "$STAGE_DIR"

echo "Готово! Пакет собран: ${OUT_DIR}/${PKG_NAME}-${PKG_VERSION}.pkg"
