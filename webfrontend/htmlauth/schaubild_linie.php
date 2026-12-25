<?php
/** Schaubild der Linie: was gezeigt und bedient wird. Zeichnen, Pruefen und Senden macht schaubild.php. */
if (!function_exists('mt_config')) {
    $mt_sb = basename(dirname(__DIR__)) === 'plugins' ? dirname(__DIR__, 3) . '/html/plugins/' . basename(__DIR__) : dirname(__DIR__) . '/html';
    require_once $mt_sb . '/mt_lib.php';
}
if (PHP_SAPI !== 'cli' && realpath((string) $_SERVER['SCRIPT_FILENAME']) === realpath(__FILE__)) { http_response_code(403); exit; }

if (!function_exists('mt_schaubild')) {

function mt_schaubild()
{
    $c = mt_config(false);
    $lox = mt_loxone();
    $geraete = mt_geraete();
    ksort($geraete, SORT_NUMERIC);
    $da = !empty($lox['ok']);
    $viele = count($geraete) > 8;
    $karten = array();
    $regler = array();
    foreach ($geraete as $nr => $g) {
        if (!is_array($g) || (int) $nr < 1) { continue; }
        $k = mt_schaubild_karte((int) $nr, $g, $c, $da);
        $r = $k['lage'] === 'weg' ? array() : mt_schaubild_bedienung((int) $nr, $g, $c, $viele);
        $k['regler'] = array_column($r, 'id');
        $regler = array_merge($regler, $r);
        $karten[] = $k;
    }
    if ($karten) { $regler[] = array('id' => 'abruf', 'name' => mt_t('BILD.R_ABRUF'), 'befehl' => 'abruf', 'rueckmeldung' => false) + mt_schaubild_http($c, 'abruf', array()); }
    $takt = isset($c['herzschlag']) && is_numeric($c['herzschlag']) ? (int) $c['herzschlag'] : 60;
    $z = mt_zustand();
    $stand = $takt > 0 ? (isset($z['herzschlag']) ? (int) $z['herzschlag'] : 0) : (isset($lox['ts']) ? (int) $lox['ts'] : 0);
    return array('stand' => $stand > 0 ? $stand : null, 'alt_ab' => $takt > 0 ? 3 * $takt : 86400 * 365,
        'hinweis' => !$karten ? '' : (mt_dienst_pid() === 0 ? mt_t('BILD.G_DIENST') : (!$da ? mt_t('BILD.G_VERBINDUNG') : '')),
        'teile' => array(array('art' => 'karten', 'id' => 'geraete', 'titel' => mt_t('BILD.T_GERAETE'), 'text' => $karten ? mt_t('BILD.X_GERAETE') : '', 'karten' => $karten, 'leer' => mt_t('BILD.LEER_GERAETE'))),
        'regler' => $regler);
}

/** Endpunkte eines Geraets: Nummer => Thema => Wert. */
function mt_schaubild_endpunkte(array $g)
{
    $aus = array();
    foreach (isset($g['endpunkte']) && is_array($g['endpunkte']) ? $g['endpunkte'] : array() as $ep => $felder) {
        if (preg_match('/^[0-9]{1,3}\z/', (string) $ep) === 1 && is_array($felder)) { $aus[(int) $ep] = $felder; }
    }
    ksort($aus);
    return $aus;
}

function mt_schaubild_zahl($w, $stellen = 0)
{
    return is_int($w) || is_float($w) ? round((float) $w, $stellen) : null;
}

function mt_schaubild_name($nr, array $g)
{
    $n = isset($g['name']) && is_string($g['name']) ? trim($g['name']) : '';
    return $n !== '' ? $n : sprintf(mt_t('BILD.GERAET'), $nr);
}

/** Ein Wert als Text; '' = wird auf der Karte nicht gezeigt. */
function mt_schaubild_wert($thema, $w, array $felder, $kontaktsensor)
{
    static $einheiten = array('helligkeit' => array('%', 0), 'farbtemperatur_kelvin' => array('K', 0), 'position' => array('%', 0), 'lamelle' => array('%', 0),
        'temperatur' => array('°C', 1), 'ist_temperatur' => array('°C', 1), 'soll_heizen' => array('°C', 1), 'soll_kuehlen' => array('°C', 1),
        'feuchte' => array('%', 0), 'luftdruck_hpa' => array('hPa', 0), 'helligkeit_lux' => array('lx', 0), 'leistung' => array('W', 1),
        'energie_bezug' => array('kWh', 1), 'luefter_ist' => array('%', 0), 'batterie' => array('%', 0));
    if (isset($einheiten[$thema])) {
        return mt_schaubild_zahl($w) === null ? '' : schaubild_zahl(round((float) $w, $einheiten[$thema][1]), $einheiten[$thema][1], array('t' => 'mt_t')) . ' ' . $einheiten[$thema][0];
    }
    if (!is_int($w)) { return ''; }
    if ($thema === 'schalter') { return mt_t($w === 1 ? 'BILD.AN' : 'BILD.AUS'); }
    if ($thema === 'schloss') { return mt_t($w >= 0 && $w <= 3 ? 'BILD.SCHLOSS_' . $w : 'BILD.UNBEKANNT'); }
    if ($thema === 'kontakt') { return mt_t($kontaktsensor ? ($w === 1 ? 'BILD.ZU' : 'BILD.OFFEN') : ($w === 1 ? 'BILD.JA' : 'BILD.NEIN')); }
    if ($thema === 'rauch_alarm' || $thema === 'co_alarm') { return mt_t($w >= 0 && $w <= 2 ? 'BILD.ALARM_' . $w : 'BILD.UNBEKANNT'); }
    return mt_t($w === 1 ? 'BILD.JA' : 'BILD.NEIN');
}

function mt_schaubild_karte($nr, array $g, array $c, $da)
{
    $k = array('name' => mt_schaubild_name($nr, $g), 'lage' => 'aus', 'text' => '', 'werte' => array());
    $themen = array('schalter', 'schloss', 'kontakt', 'bewegung', 'rauch_alarm', 'co_alarm', 'helligkeit', 'farbtemperatur_kelvin', 'position', 'lamelle', 'temperatur', 'ist_temperatur',
        'soll_heizen', 'soll_kuehlen', 'feuchte', 'luftdruck_hpa', 'helligkeit_lux', 'leistung', 'energie_bezug', 'luefter_ist', 'batterie');
    $eps = mt_schaubild_endpunkte($g);
    $weg = !$da || empty($g['erreichbar']);
    if ($weg) { $k['lage'] = 'weg'; $k['text'] = mt_t($da ? 'BILD.WEG' : 'BILD.ALT'); }
    $rang = array('aus' => 0, 'an' => 1, 'warn' => 2, 'fehler' => 3);
    foreach ($themen as $th) {
        $mit = array_filter($eps, function ($f) use ($th) { return isset($f[$th]); });
        foreach ($mit as $ep => $felder) {
            $w = $felder[$th];
            $typen = isset($g['typen'][$ep]) ? array_map('intval', (array) $g['typen'][$ep]) : array();
            $sensor = in_array(21, $typen, true);
            $s = mt_schaubild_wert($th, $w, $felder, $sensor);
            if ($s === '' || count($k['werte']) >= 7) { continue; }
            $name = $th === 'kontakt' && !$sensor ? 'BILD.N_MELDUNG' : 'BILD.N_' . strtoupper($th);
            $k['werte'][] = array(count($mit) > 1 ? sprintf(mt_t('BILD.ENDPUNKT'), mt_t($name), $ep) : mt_t($name), $s);
            if ($weg) { continue; }
            $l = 'aus';
            if ($th === 'rauch_alarm' || $th === 'co_alarm') { $l = $w === 0 ? 'aus' : 'fehler'; }
            elseif ($th === 'schloss') { $l = $w === 1 ? 'an' : 'warn'; }
            elseif ($th === 'kontakt') { $l = $sensor ? ($w === 1 ? 'aus' : 'warn') : ($w === 1 ? 'fehler' : 'aus'); }
            elseif ($th === 'schalter' || $th === 'bewegung') { $l = $w === 1 ? 'an' : 'aus'; }
            if ($rang[$l] > $rang[$k['lage']]) { $k['lage'] = $l; }
            if ($k['text'] === '') { $k['text'] = in_array($s, array(mt_t('BILD.JA'), mt_t('BILD.NEIN')), true) ? mt_t($name) . ': ' . $s : $s; }
            $ein = !isset($felder['schalter']) || $felder['schalter'] === 1;
            if (!isset($k['anteil']) && ($th === 'helligkeit' && $ein || $th === 'position')) { $k['anteil'] = mt_schaubild_zahl($w, 1); }
        }
    }
    $k['werte'][] = array(mt_t('BILD.N_LOXONE'), !empty($c['mqtt_ein']) && is_string($c['mqtt_topic']) ? $c['mqtt_topic'] . '/geraet' . $nr : 'geraet=' . $nr);
    return $k;
}

function mt_schaubild_http(array $c, $aktion, array $teile)
{
    if (!mt_endpunkt_an($c) || !is_string($c['aktionstoken']) || $c['aktionstoken'] === '') { return array(); }
    return array('http' => mt_endpunkt_basis($c) . '/index.php?token=' . rawurlencode($c['aktionstoken']) . '&aktion=' . $aktion
        . (isset($teile['geraet']) ? '&geraet=' . substr($teile['geraet'], 6) . '&endpunkt=' . $teile['ep'] : ''));
}

/** Regler eines Geraets nach dem, was seine Endpunkte koennen. */
function mt_schaubild_bedienung($nr, array $g, array $c, $viele)
{
    $aus = array();
    $eps = mt_schaubild_endpunkte($g);
    $grenze = $viele ? 2 : 4;
    $neu = function ($ep, $befehl, $name, $mehr) use (&$aus, $nr, $c, $eps, $grenze) {
        if (count($aus) >= $grenze) { return; }
        $t = array('geraet' => 'geraet' . $nr, 'ep' => (string) $ep);
        $h = $befehl === 'schalter' ? array() : mt_schaubild_http($c, $befehl, $t);
        if ($h && !array_key_exists('puls', $mehr)) { $h['http'] .= '&wert={w}'; }
        unset($mehr['puls']);
        $aus[] = $mehr + array('id' => 'g' . $nr . '_' . $ep . '_' . $befehl, 'name' => count($eps) > 1 && !empty($name[1]) ? sprintf(mt_t('BILD.ENDPUNKT'), mt_t($name[0]), $ep) : mt_t($name[0]),
            'befehl' => '{geraet}/{ep}/' . $befehl, 'teile' => $t) + $h;
    };
    $zahl = function ($f, $th) { return isset($f[$th]) ? mt_schaubild_zahl($f[$th]) : null; };
    $mehrfach = function ($th) use ($eps) { return count(array_filter($eps, function ($f) use ($th) { return isset($f[$th]); })) > 1; };
    foreach ($eps as $ep => $f) {
        $n = function ($id, $th) use ($mehrfach) { return array($id, $mehrfach($th)); };
        if (isset($f['schloss'])) {
            $wer = mt_schaubild_name($nr, $g);
            $neu($ep, 'sperren', $n('BILD.R_SPERREN', 'schloss'), array('puls' => 1, 'gefahr' => true, 'frage' => sprintf(mt_t('BILD.F_SPERREN'), $wer), 'rueckmeldung' => false));
            $neu($ep, 'entsperren', $n('BILD.R_ENTSPERREN', 'schloss'), array('puls' => 1, 'gefahr' => true, 'frage' => sprintf(mt_t('BILD.F_ENTSPERREN'), $wer), 'rueckmeldung' => false));
        }
        if (isset($f['schalter'])) { $neu($ep, 'schalter', $n('BILD.N_SCHALTER', 'schalter'), array('wert' => $f['schalter'] === 1 ? 1 : 0)); }
        if (isset($f['helligkeit'])) { $neu($ep, 'helligkeit', $n('BILD.N_HELLIGKEIT', 'helligkeit'), array('wert' => $zahl($f, 'helligkeit'), 'einheit' => '%', 'anfang' => 50)); }
        if (isset($f['position'])) { $neu($ep, 'rollo', $n('BILD.R_ROLLO', 'position'), array('wert' => $zahl($f, 'position'), 'einheit' => '%', 'anfang' => 0, 'rueckmeldung' => false, 'hilfe' => mt_t('BILD.H_ROLLO'))); }
        if ($viele) { continue; }
        if (isset($f['farbtemperatur_kelvin'])) {
            $ct = $zahl($f, 'farbtemperatur_kelvin');
            $neu($ep, 'farbtemperatur', $n('BILD.N_FARBTEMPERATUR_KELVIN', 'farbtemperatur_kelvin'), array('wert' => $ct === null ? null : round($ct / 100) * 100, 'einheit' => 'K', 'schritt' => 100, 'anfang' => 3000, 'min' => 2000, 'max' => 7000));
        }
        if (isset($f['soll_heizen'])) { $neu($ep, 'soll_heizen', $n('BILD.N_SOLL_HEIZEN', 'soll_heizen'), array('wert' => mt_schaubild_zahl($f['soll_heizen'], 1), 'einheit' => '°C', 'stellen' => 1, 'schritt' => 0.5, 'anfang' => 21, 'min' => 5, 'max' => 30)); }
        if (isset($f['luefter_soll'])) { $neu($ep, 'luefter', $n('BILD.R_LUEFTER', 'luefter_soll'), array('wert' => $zahl($f, 'luefter_soll'), 'einheit' => '%', 'anfang' => 0)); }
    }
    return $aus;
}

function mt_schaubild_befehle()
{
    $z = require mt_bin_datei('befehle_zuordnung.php');
    foreach ($z['befehle'] as $name => $e) {
        $aktion = substr((string) strrchr('/' . $name, '/'), 1);
        $z['befehle'][$name]['eingreifend'] = $aktion === 'sperren' || $aktion === 'entsperren';
        $z['befehle'][$name]['tun'] = function ($w, $t) use ($aktion) { return mt_bb_tun($aktion, $t, (string) $w, 'http'); };
    }
    return $z;
}

function mt_schaubild_sperre($befehl, $wert)
{
    $c = mt_config(false);
    $aktion = substr((string) strrchr('/' . $befehl, '/'), 1);
    if ($aktion !== 'abruf' && empty($c['steuerung_ein'])) { return mt_t('BILD.G_STEUERUNG'); }
    if (($aktion === 'sperren' || $aktion === 'entsperren') && empty($c['schloss_ein'])) { return mt_t('BILD.G_SCHLOSS'); }
    if (mt_dienst_pid() === 0) { return mt_t('BILD.G_DIENST'); }
    return mt_ok_endpunkt(mt_loxone(), $c) === 1 ? '' : mt_t('BILD.G_VERBINDUNG');
}

function mt_schaubild_speichern($block)
{
    $c = mt_config();
    $c['schaubild'] = $block;
    return mt_config_speichern($c) ? true : sprintf(mt_t('EINST.FEHLER_SPEICHERN'), mt_paths()['config']);
}

}
return array(
    't' => 'mt_t',
    'titel' => 'Matter2Lox',
    'bild' => 'mt_schaubild',
    'cfg' => function () { return mt_config(false); },
    'speichern' => 'mt_schaubild_speichern',
    'befehle' => 'mt_schaubild_befehle',
    'sperre' => 'mt_schaubild_sperre',
);
