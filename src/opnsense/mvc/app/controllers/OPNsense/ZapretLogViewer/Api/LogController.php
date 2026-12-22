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

        $allowedLines = array(25, 50, 100, 500);
        $lines = (int)$this->request->getPost('lines', 'int', 100);
        if (!in_array($lines, $allowedLines, true)) {
            $lines = 100;
        }

        $backend = new Backend();
        $response = $backend->configdRun('zapretlogviewer read ' . escapeshellarg($safeFilter));

        if (!empty($response)) {
            $allLines = explode("\n", rtrim($response, "\r\n"));
            $slicedLines = array_slice($allLines, -$lines);
            $response = implode("\n", $slicedLines);
        }

        return ['status' => 'ok', 'log' => $response];
    }
}
