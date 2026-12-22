#!/bin/sh
cp -R src/* /usr/local/
service configd restart
rm -rf /tmp/opnsense_menu_cache.xml
rm -rf /var/lib/php/tmp/*
echo "ZapretLogViewer успешно установлен! Обновите страницу в браузере (Ctrl+F5)."
