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
            <div class="col-md-3">
                <button class="btn btn-default" id="btnClear" type="button">Сбросить фильтр</button>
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
    function loadLogs() {
        let filterVal = $('#filterInput').val();
        $('#btnSearch i').removeClass('fa-search').addClass('fa-spinner fa-spin');

        ajaxCall('/api/zapretlogviewer/log/search', { filter: filterVal }, function(data, status) {
            $('#btnSearch i').removeClass('fa-spinner fa-spin').addClass('fa-search');
            let logBox = $('#logOutput');
            if (data && data.log) {
                logBox.text(data.log);
            } else {
                logBox.text('Совпадений не найдено или лог пуст.');
            }
            // Прокрутка в самый низ к свежим записям
            logBox.scrollTop(logBox[0].scrollHeight);
        });
    }

    // Загрузка при открытии страницы
    loadLogs();

    // Поиск по кнопке и по нажатию Enter
    $('#btnSearch').click(loadLogs);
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
