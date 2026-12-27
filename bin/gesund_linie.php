<?php
/* Angaben fuer den Healthcheck (bin/healthcheck, gesund.php). */
return array(
    'name' => 'Matter to Loxone',
    'bibliothek' => 'html/mt_lib.php',
    'lage' => 'mt_gesund_lage',
    'takt' => array('cron.01min'),
    'konfig' => array('matter2lox.json' => '.backup.json', 'bridge.json' => '.backup.bridge.json',
        'bridge_zugang.json' => '.backup.bridge_zugang.json'),
);
