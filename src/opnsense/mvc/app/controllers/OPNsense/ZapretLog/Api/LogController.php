<?php
namespace OPNsense\ZapretLogViewer\Api;

use OPNsense\Base\ApiControllerBase;
use OPNsense\Core\Backend;

class LogController extends ApiControllerBase
{
    public function searchAction()
    {
        $filter = $this->request->getPost('filter', 'string', '');
        // Если фильтр пустой, передаем точку (совпадает с любой строкой в grep)
        $safeFilter = empty(trim($filter)) ? '.' : $filter;

        $backend = new Backend();
        // escapeshellarg критически важен для безопасности!
        $response = $backend->configdpRun('zapretlogviewer read', [escapeshellarg($safeFilter)]);

        return ['status' => 'ok', 'log' => $response];
    }
}
