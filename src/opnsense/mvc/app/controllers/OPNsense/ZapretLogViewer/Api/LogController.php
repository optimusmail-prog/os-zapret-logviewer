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

        $backend = new Backend();
        $response = $backend->configdRun('zapretlogviewer read ' . escapeshellarg($safeFilter));

        return ['status' => 'ok', 'log' => $response];
    }
}
