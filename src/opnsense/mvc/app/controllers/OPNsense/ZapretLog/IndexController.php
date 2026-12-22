<?php
namespace OPNsense\ZapretLogViewer;

class IndexController extends \OPNsense\Base\IndexController
{
    public function indexAction()
    {
        $this->view->pick('OPNsense/ZapretLogViewer/index');
    }
}
