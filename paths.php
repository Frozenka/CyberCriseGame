<?php
// Server paths - copy this file to paths.local.php and adjust it to your installation
// Keep this folder outside any public web root: it contains the exercise configuration

$BASE_DIR = '/var/www/ccg';

return [
    'config'    => $BASE_DIR . '/config/config.json',
    'scenarios' => [
        'ransomware'   => $BASE_DIR . '/scenarios/ransomware/index.html',
        'darkweb'      => $BASE_DIR . '/scenarios/darkweb/index.html',
        'reverseshell' => $BASE_DIR . '/scenarios/reverseshell/index.html',
        'adfailure'    => $BASE_DIR . '/scenarios/adfailure/index.html'
    ],
    // Optional: extra locations that receive a full copy of the config, URL codes included
    'config_targets' => []
];
