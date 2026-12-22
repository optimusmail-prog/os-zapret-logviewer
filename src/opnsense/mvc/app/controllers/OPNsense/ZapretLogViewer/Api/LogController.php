<?php
namespace OPNsense\ZapretLogViewer\Api;

use OPNsense\Base\ApiControllerBase;
use OPNsense\Core\Backend;

class LogController extends ApiControllerBase
{
    public function searchAction()
    {
        $filter = $this->request->getPost('filter', 'string', '');
        $safeFilter = empty(trim($filter)) ? '.' : $filter;

        // Разрешаем только конкретные значения строк
        $allowedLines = { 25, 50, 100, 500, 10000 };
        $lines = (int)$this->request->getPost('lines', 'int', 100);
        if (!in_array($lines, $allowedLines, true)) {
            $lines = 100;
        }

        $backend = new Backend();
        $cmd = sprintf(
            'zapretlogviewer read %s %s',
            escapeshellarg((string)$lines),
            escapeshellarg($safeFilter)
        );
        $response = $backend->configdRun($cmd);

        return ['status' => 'ok', 'log' => $response];
    }
}
