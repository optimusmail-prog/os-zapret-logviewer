<style>
    .log-pos { color: #4ec9b0; font-weight: bold; }
    .log-neg { color: #f48771; }
    .log-host { color: #9cdcfe; text-decoration: underline; }
    .log-desync { color: #dcdcaa; font-weight: bold; }
    .log-ip { color: #b5cea8; }
    .preset-bar { margin-bottom: 12px; }
    .preset-bar .btn { margin-right: 5px; margin-bottom: 5px; }
</style>

<div class="content-box">
    <div class="content-box-main" style="padding: 20px;">
        <!-- Панель быстрых пресетов -->
        <div class="row preset-bar">
            <div class="col-md-12">
                <span style="margin-right: 8px; font-weight: bold; color: #666;">Быстрые фильтры:</span>
                <button type="button" class="btn btn-xs btn-default preset-btn" data-filter="">Все записи</button>
                <button type="button" class="btn btn-xs btn-info preset-btn" data-filter="youtube|googlevideo|ytimg|ggpht">YouTube / Google</button>
                <button type="button" class="btn btn-xs btn-success preset-btn" data-filter="positive|matches">Hostlist: Positive</button>
                <button type="button" class="btn btn-xs btn-warning preset-btn" data-filter="dpi desync">DPI Desync</button>
                <button type="button" class="btn btn-xs btn-danger preset-btn" data-filter="error|warn|fail|invalid">Ошибки / Warn</button>
            </div>
        </div>

        <!-- Основная панель поиска и настроек -->
        <div class="row" style="margin-bottom: 15px;">
            <div class="col-md-5">
                <div class="input-group">
                    <input type="text" id="filterInput" class="form-control" placeholder="Фильтр grep (например: youtube|googlevideo|positive)...">
                    <span class="input-group-btn">
                        <button class="btn btn-primary" id="btnSearch" type="button">
                            <i class="fa fa-search"></i> Фильтр
                        </button>
                    </span>
                </div>
            </div>
            <div class="col-md-7" style="display: flex; align-items: center; flex-wrap: wrap; gap: 8px;">
                <div class="btn-group" role="group">
                    <button type="button" class="btn btn-default" id="btnRefreshIcon" title="Обновить сейчас">
                        <i class="fa fa-refresh"></i>
                    </button>
                    <div class="btn-group" role="group">
                        <button type="button" class="btn btn-default dropdown-toggle" data-toggle="dropdown" aria-haspopup="true" aria-expanded="false">
                            <span id="selectedLines">100</span> <span class="caret"></span>
                        </button>
                        <ul class="dropdown-menu">
                            <li><a href="#" class="line-option" data-lines="20">20</a></li>
                            <li><a href="#" class="line-option" data-lines="50">50</a></li>
                            <li class="active"><a href="#" class="line-option" data-lines="100">100</a></li>
                            <li><a href="#" class="line-option" data-lines="500">500</a></li>
                        </ul>
                    </div>
                </div>

                <button class="btn btn-default" id="btnCopy" type="button" title="Скопировать вывод в буфер обмена">
                    <i class="fa fa-copy"></i> Копировать
                </button>

                <button class="btn btn-default" id="btnClear" type="button">Сбросить</button>

                <label style="margin: 0 0 0 5px; cursor: pointer; font-weight: normal; user-select: none;">
                    <input type="checkbox" id="autoRefreshCheck" style="vertical-align: middle; margin-top: -2px;">
                    Авто (3с)
                </label>
            </div>
        </div>

        <!-- Окно вывода лога -->
        <div class="row">
            <div class="col-md-12">
                <pre id="logOutput" style="height: 620px; overflow-y: scroll; background-color: #1e1e1e; color: #d4d4d4; font-family: Consolas, Monaco, monospace; font-size: 12px; line-height: 1.45; padding: 15px; border-radius: 4px;">Загрузка логов...</pre>
            </div>
        </div>
    </div>
</div>

<script>
$(document).ready(function() {
    let currentLines = 100;
    let autoRefreshTimer = null;
    let isLoading = false;

    function highlightLog(rawText) {
        let escaped = rawText
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;");

        escaped = escaped
            .replace(/\b(positive|matches|reinject modified)\b/gi, '<span class="log-pos">$1</span>')
            .replace(/\b(negative|error|fail|failed|invalid)\b/gi, '<span class="log-neg">$1</span>')
            .replace(/\b(dpi desync|desync profile \d+)\b/gi, '<span class="log-desync">$1</span>')
            .replace(/(for\s+)([a-zA-Z0-9.-]+\.[a-zA-Z]{2,})/g, '$1<span class="log-host">$2</span>')
            .replace(/\b(\d{1,3}(?:\.\d{1,3}){3}(?::\d+)?)\b/g, '<span class="log-ip">$1</span>');

        return escaped;
    }

    function loadLogs(isAuto = false) {
        if (isLoading) return;
        isLoading = true;

        let filterVal = $('#filterInput').val();
        if (!isAuto) {
            $('#btnSearch i').removeClass('fa-search').addClass('fa-spinner fa-spin');
        }
        $('#btnRefreshIcon i').addClass('fa-spin');

        ajaxCall('/api/zapretlogviewer/log/search', { filter: filterVal, lines: currentLines }, function(data, status) {
            isLoading = false;
            $('#btnSearch i').removeClass('fa-spinner fa-spin').addClass('fa-search');
            $('#btnRefreshIcon i').removeClass('fa-spin');

            let logBox = $('#logOutput');
            let isAtBottom = (logBox[0].scrollHeight - logBox.scrollTop() - logBox.outerHeight()) < 50;

            if (data && data.log && data.log.trim() !== '') {
                logBox.html(highlightLog(data.log));
            } else {
                logBox.text('Совпадений не найдено или лог пуст.');
            }

            if (!isAuto || isAtBottom) {
                logBox.scrollTop(logBox[0].scrollHeight);
            }
        });
    }

    // Копирование в буфер обмена (работает и по HTTPS, и по HTTP)
    $('#btnCopy').click(function() {
        let textToCopy = $('#logOutput').text();
        let btn = $(this);

        function showCopied() {
            btn.removeClass('btn-default').addClass('btn-success')
               .html('<i class="fa fa-check"></i> Скопировано');
            setTimeout(function() {
                btn.removeClass('btn-success').addClass('btn-default')
                   .html('<i class="fa fa-copy"></i> Копировать');
            }, 2000);
        }

        if (navigator.clipboard && window.isSecureContext) {
            navigator.clipboard.writeText(textToCopy).then(showCopied);
        } else {
            let tempArea = $('<textarea>');
            $('body').append(tempArea);
            tempArea.val(textToCopy).select();
            document.execCommand('copy');
            tempArea.remove();
            showCopied();
        }
    });

    $('.preset-btn').click(function() {
        $('#filterInput').val($(this).data('filter'));
        loadLogs(false);
    });

    $('.line-option').click(function(e) {
        e.preventDefault();
        currentLines = parseInt($(this).data('lines'), 10);
        $('#selectedLines').text(currentLines);
        $('.line-option').parent().removeClass('active');
        $(this).parent().addClass('active');
        loadLogs(false);
    });

    $('#autoRefreshCheck').change(function() {
        if ($(this).is(':checked')) {
            loadLogs(false);
            autoRefreshTimer = setInterval(function() { loadLogs(true); }, 3000);
        } else {
            clearInterval(autoRefreshTimer);
            autoRefreshTimer = null;
        }
    });

    loadLogs(false);

    $('#btnSearch, #btnRefreshIcon').click(function() { loadLogs(false); });
    $('#filterInput').keypress(function(e) {
        if (e.which == 13) loadLogs(false);
    });

    $('#btnClear').click(function() {
        $('#filterInput').val('');
        loadLogs(false);
    });
});
</script>
