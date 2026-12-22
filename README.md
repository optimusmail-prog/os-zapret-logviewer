# os-zapret-logviewer

![Release](https://img.shields.io/badge/release-v0.1-orange?style=flat-square)
![Platform](https://img.shields.io/badge/platform-OPNsense-brightgreen?style=flat-square)
![License](https://img.shields.io/badge/license-BSD--2--Clause-brightgreen?style=flat-square)

> [!IMPORTANT]
> Этот проект и документация предназначены исключительно для диагностики и анализа сетевого трафика. Пользователь самостоятельно несёт ответственность за соблюдение законодательства при использовании ПО.

> [!TIP]
> Нативный плагин для веб-интерфейса **OPNsense**, позволяющий удобно просматривать, фильтровать и анализировать отладочные логи **Zapret (`dvtws2`)** прямо из браузера без необходимости подключаться к роутеру по SSH.

## Возможности

* **Живая фильтрация (`grep -iE`):** мгновенный поиск по регулярным выражениям (например, `youtube|googlevideo|positive`).
* **Быстрые фильтры-пресеты:** кнопки в один клик для отбора трафика YouTube/Google, срабатываний `hostlist`, применения `DPI Desync` и ошибок.
* **Подсветка синтаксиса:** визуальное выделение доменов, IP-адресов, статусов (`positive` / `negative`) и профилей десинхронизации.
* **Ограничение вывода:** выбор количества отображаемых последних строк (`20`, `50`, `100`, `500`) уже после применения фильтра.
* **Автообновление в реальном времени:** режим автоматической подгрузки лога каждые 3 секунды с умным удержанием прокрутки.
* **Копирование в буфер обмена:** выгрузка отфильтрованного текста в один клик.

---

## Установка готового пакета (`.pkg`)

1. Подключитесь к роутеру OPNsense по SSH.
2. Скачайте актуальный пакет из раздела [Releases](https://github.com/optimusmail-prog/os-zapret-logviewer/releases/download/v0.1/os-zapret-logviewer-0.1.pkg) и установите его:

```sh
fetch -o /tmp/os-zapret-logviewer-0.1.pkg https://github.com/optimusmail-prog/os-zapret-logviewer/releases/download/v0.1/os-zapret-logviewer-0.1.pkg
pkg add -f /tmp/os-zapret-logviewer-0.1.pkg
```

3. Обновите страницу веб-интерфейса OPNsense в браузере (**Ctrl + F5**).
4. Перейдите в меню **Services -> Zapret Log Viewer**.

*(Примечание: плагин читает лог из стандартного пути `/var/log/zapret2/dvtws2_debug.log`. Убедитесь, что в настройках вашего Zapret включено логирование в этот файл).*

---

## Сборка `.pkg` из исходников на роутере

Если вы хотите собрать пакет самостоятельно из актуальной ветки `main`:

```sh
fetch -o /tmp/zapretlogviewer.zip https://github.com/optimusmail-prog/os-zapret-logviewer/archive/refs/heads/main.zip
unzip -o /tmp/zapretlogviewer.zip -d /tmp/
cd /tmp/os-zapret-logviewer-main
chmod +x build-pkg.sh
./build-pkg.sh
pkg add -f /tmp/os-zapret-logviewer-0.1.pkg
```

---

## Удаление

Плагин можно удалить как через веб-интерфейс (**System -> Firmware -> Plugins**), так и через консоль:

```sh
pkg delete os-zapret-logviewer
```
## Скриншот
<img width="787" height="536" alt="Screenshot 2026-12-22 101149" src="https://github.com/user-attachments/assets/774fafb3-719f-4012-bbbc-7ce0efb27f97" />


## Лицензия

Проект распространяется под лицензией **BSD 2-Clause**.
