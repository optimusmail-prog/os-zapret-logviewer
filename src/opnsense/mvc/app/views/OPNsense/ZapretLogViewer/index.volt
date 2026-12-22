<div class="content-box">
    <div class="content-box-main" style="padding: 20px;">
        <div class="row" style="margin-bottom: 15px;">
            <div class="col-md-6">
                <div class="input-group">
                    <input type="text" id="filterInput" class="form-control" placeholder="Фильтр grep (например: youtube|googlevideo|error)...">
                    <span class="input-group-btn">
                        <button class="btn btn-primary" id="btnSearch" type="button">
                            <i class="fa fa-search"></i> Фильтровать / Обновить
                        </button>
                    </span>
                </div>
            </div>
            <div class="col-md-6">
                <div class="btn-group" role="group">
                    <button type="button" class="btn btn-default" id="btnRefreshIcon" title="Обновить">
                        <i class="fa fa-refresh"></i>
                    </button>
                    <div class="btn-group" role="group">
                        <button type="button" class="btn btn-default dropdown-toggle" data-toggle="dropdown" aria-haspopup="true" aria-expanded="false">
                            <span id="selectedLines">100</span> <span class="caret"></span>
                        </button>
                        <ul class="dropdown-menu">
                            <li><a href="#" class="line-option" data-lines="20">25</a></li>
                            <li><a href="#" class="line-option" data-lines="50">50</a></li>
                            <li class="active"><a href="#" class="line-option" data-lines="100">100</a></li>
                            <li><a href="#" class="line-option" data-lines="500">500</a></li>
                            <li><a href="#" class="line-option" data-lines="10000">10000</a></li>
                        </ul>
                    </div>
                </div>
                <button class="btn btn-default" id="btnClear" type="button" style="margin-left: 10px;">Сбросить фильтр</button>
            </div>
        </div>

        <div class="row">
            <div class="col-md-12">
                <pre id="logOutput" style="height: 600px; overflow-y: scroll; background-color: #1e1e1e; color: #d4d4d4; font-family: monospace; font-size: 12px; padding: 15px;">Загрузка логов...</pre>
            </div>
        </div>
    </div>
</div>

<script>
$(document).ready(function() {
    let currentLines = 100;

    function loadLogs() {
        let filterVal = $('#filterInput').val();
        $('#btnSearch i').removeClass('fa-search').addClass('fa-spinner fa-spin');
        $('#btnRefreshIcon i').addClass('fa-spin');

        ajaxCall('/api/zapretlogviewer/log/search', { filter: filterVal, lines: currentLines }, function(data, status) {
            $('#btnSearch i').removeClass('fa-spinner fa-spin').addClass('fa-search');
            $('#btnRefreshIcon i').removeClass('fa-spin');
            let logBox = $('#logOutput');
            if (data && data.log) {
                logBox.text(data.log);
            } else {
                logBox.text('Совпадений не найдено или лог пуст.');
            }
            logBox.scrollTop(logBox[0].scrollHeight);
        });
    }

    // Выбор количества строк из выпадающего меню
    $('.line-option').click(function(e) {
        e.preventDefault();
        currentLines = parseInt($(this).data('lines'), 10);
        $('#selectedLines').text(currentLines);
        $('.line-option').parent().removeClass('active');
        $(this).parent().addClass('active');
        loadLogs();
    });

    // Загрузка при открытии страницы
    loadLogs();

    // Поиск и обновление
    $('#btnSearch, #btnRefreshIcon').click(loadLogs);
    $('#filterInput').keypress(function(e) {
        if (e.which == 13) loadLogs();
    });

    // Сброс фильтра
    $('#btnClear').click(function() {
        $('#filterInput').val('');
        loadLogs();
    });
});
</script>
