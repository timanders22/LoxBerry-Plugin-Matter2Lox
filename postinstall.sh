#!/bin/bash
# Matter to Loxone - postinstall
# command <TEMPFOLDER> <NAME> <FOLDER> <VERSION> <BASEFOLDER>
#
# Das Plugin ist die BRUECKE, nicht der Matter-Controller. Der Controller ist
# der offiziell zertifizierte Matter-Server (python-matter-server); er laeuft
# in einem eigenen Container, weil er Host-Netzwerk, mDNS und Bluetooth ueber
# D-Bus braucht.
#
# Diese Installation legt an: Ordner, Konfiguration und eine kleine virtuelle
# Python-Umgebung mit genau EINEM Paket (websockets). PEP 668 laesst ein
# systemweites pip3 install auf Debian 12/13 nicht zu - deshalb die venv.
# JEDER Rueckgabewert wird geprueft.

# ---- Wurzelblock (M3, seit 0.9.44; in preinstall, postinstall, preupgrade und postupgrade woertlich gleich) ----
# Bauform Alexa NG 1.0.6 (ax_ist_wurzel) und Intercom 2.2.23 (ic_wurzel). Ordner aus $3 mit Schranke ('' . .. und
# alles mit / oder ..); Wurzel aus $5, sonst LBHOMEDIR, sonst vom Ablageort aufwaerts gesucht (Regeln/06). Eine
# Wurzel gilt nur mit config/plugins, data/plugins UND config/system/general.json - ein Rest alter Prueflaeufe hat
# die dritte nie. Bis 0.9.43 prueften postinstall und preupgrade $5/LBHOMEDIR nur auf config/plugins, postupgrade
# nur -d, und preinstall wies den Ordnernamen "." nicht ab (Pruefbericht M3: mit "." trafen chown -R und chmod
# ganz data/plugins).
# mt_wurzel setzt PFOLDER und BASE; Rueckgabe 0 = erkannt, 1 = Ordnername unzulaessig, 2 = keine LoxBerry-Wurzel.
# [upgrade_daten] Gemeinsamer Baustein (Werkzeuge/gemeinsam/upgrade_daten.sh): vor allem anderen den Datenordner
# [upgrade_daten] aus der Sicherung von preupgrade.sh zurueckspielen, ohne eine Datei der neuen Installation zu
# [upgrade_daten] ueberschreiben. Ohne Sicherung (Neuinstallation) geschieht still nichts.
if [ -f "$(dirname "$0")/upgrade_daten.sh" ] && . "$(dirname "$0")/upgrade_daten.sh"; then
    upgrade_daten_zurueck "$3" "$5" "$(dirname "$0")" || :
else
    echo "<WARNING> Der Baustein upgrade_daten.sh fehlt neben $(basename "$0") - der Datenordner wurde nicht zurueckgespielt."
fi

mt_ist_wurzel() {
    [ -n "$1" ] && [ -d "$1/config/plugins" ] && [ -d "$1/data/plugins" ] && [ -f "$1/config/system/general.json" ]
}
mt_wurzel_suchen() {
    v=$(cd "$(dirname "$(readlink -f "$0")")" 2>/dev/null && pwd)
    i=0
    while [ -n "$v" ] && [ "$v" != "/" ] && [ $i -lt 8 ]; do
        if mt_ist_wurzel "$v"; then printf '%s\n' "$v"; return 0; fi
        v=$(dirname "$v"); i=$((i + 1))
    done
    return 1
}
mt_wurzel() {
    PFOLDER="${1:-matter2lox}"
    case "$PFOLDER" in
        ''|.|..|*/*|*..*) return 1 ;;
    esac
    BASE=""
    for MT_K in "$2" "$LBHOMEDIR"; do
        if mt_ist_wurzel "$MT_K"; then BASE="$MT_K"; break; fi
    done
    [ -n "$BASE" ] || BASE=$(mt_wurzel_suchen)
    [ -n "$BASE" ] || return 2
    return 0
}
# ---- Ende Wurzelblock ----
mt_wurzel "$3" "$5"
case $? in
    1) echo "<FAIL> Unzulaessiger Ordnername '$PFOLDER' - es wurde nichts angelegt; das Plugin ist nicht lauffaehig."
       exit 1 ;;
    2) echo "<FAIL> Der LoxBerry-Wurzelordner liess sich nicht bestimmen."
       echo "<FAIL> Ohne ihn wuerden Ordner im Wurzelverzeichnis des Systems"
       echo "<FAIL> angelegt. Es wurde nichts angelegt; das Plugin ist nicht lauffaehig."
       exit 1 ;;
esac

PBIN="$BASE/bin/plugins/$PFOLDER"
PDATA="$BASE/data/plugins/$PFOLDER"
PLOG="$BASE/log/plugins/$PFOLDER"
PCONFIG="$BASE/config/plugins/$PFOLDER"
VENV="$PBIN/venv"
# Fabric und Geraetenummern liegen NEBEN dem Datenordner. Der Installer
# loescht data/plugins/<ordner>/ bei jedem Upgrade vollstaendig
# (plugininstall.pl, purge_installation); Nachbarn ueberleben. Bis 0.9.16 lag
# die Fabric darin, und jedes Update kostete alle angelernten Geraete.
PFABRIC="$BASE/data/plugins/$PFOLDER.matter"
PNUMMERN="$BASE/data/plugins/$PFOLDER.nummern.json"
MARKE="$BASE/data/plugins/$PFOLDER.upgrade_laeuft"
LIEF="$BASE/data/plugins/$PFOLDER.lief"
BK="$BASE/config/plugins/$PFOLDER.backup.json"

# I1 (Durchgang 30.09.2026, Entscheidung 1): eingespielt wird aus der
# Zweitschrift und gestartet nach dem Startmerker NUR bei einer
# Aktualisierung - und die erkennt dieses Skript allein an der Marke, die
# preupgrade.sh als Erstes anlegt (kein Altersvergleich). Festgehalten wird
# es hier, am Anfang, bevor irgendetwas die Marke entfernt. Bis 0.9.30
# spielte eine Neuinstallation eine liegengebliebene Zweitschrift samt Token,
# WLAN-Passwort und Thread-Dataset zurueck, startete den Dienst und meldete
# "Aktualisierung abgeschlossen" (gemessen, Bericht installer I1, Fall N2).
UPGRADE=0
[ -f "$MARKE" ] && UPGRADE=1
# Die Marke faellt spaetestens beim Ende dieses Skripts - auch nach einem
# "exit 1" (Python, venv, pip). Ohne den trap bliebe der Dienststart eine
# Stunde gesperrt. Entfernt wird sie ausserdem ausdruecklich nach dem
# Dienststart unten, und postupgrade.sh raeumt sie als Fangnetz noch einmal.
trap 'rm -f "$MARKE" 2>/dev/null' EXIT

# Neuinstallation: preinstall.sh hat die Zweitschrift schon beiseitegelegt.
# Liegt sie trotzdem noch da (preinstall.sh lief nicht), geschieht es hier -
# bevor irgendetwas sie lesen kann (die Selbstheilung der Oberflaeche liest
# backup.json, nie .alt).
if [ "$UPGRADE" = 0 ]; then
    BEISEITE=""
    # 0.9.42: dazu die Zweitschriften der Bridge (Loxone-Zugang).
    for ZIEL in "$BK" "$BK.kaputt" "$BASE/config/plugins/$PFOLDER.backup.bridge.json" \
                "$BASE/config/plugins/$PFOLDER.backup.bridge_zugang.json"; do
        if [ -f "$ZIEL" ] && [ ! -L "$ZIEL" ]; then
            rm -f "$ZIEL.alt" 2>/dev/null
            if mv -f "$ZIEL" "$ZIEL.alt" 2>/dev/null; then
                chmod 600 "$ZIEL.alt" 2>/dev/null
                BEISEITE="$BEISEITE $ZIEL.alt"
            fi
        fi
    done
    if [ -e "$LIEF" ]; then
        rm -f "$LIEF" && BEISEITE="$BEISEITE (Startmerker $LIEF entfernt)"
    fi
    if [ -n "$BEISEITE" ]; then
        echo "<WARNING> Neuinstallation: Einstellungen und Zugangsdaten einer frueheren Installation werden NICHT eingespielt. Beiseitegelegt:$BEISEITE (die Deinstallation raeumt sie ab)."
    fi
fi

mkdir -p "$PDATA/befehle" "$PDATA/antworten" "$PFABRIC" "$PLOG" "$PCONFIG" || {
    echo "<FAIL> Plugin installiert, aber nicht lauffaehig: Ordner konnten nicht angelegt werden."
    exit 1
}
chmod 755 "$PDATA" "$PLOG" "$PCONFIG" 2>/dev/null
# In der Warteschlange liegen WLAN-Passwort, Thread-Dataset und Anlerncode.
chmod 700 "$PDATA/befehle" 2>/dev/null
# Hier liegen Fabric und Zertifikate des Matter-Controllers.
chmod 700 "$PFABRIC" 2>/dev/null

# Rueckfall, falls preupgrade.sh nicht lief (Neuinstallation ueber einen alten
# Bestand, von Hand ausgepackt): einen Altbestand einmal uebernehmen.
if [ -d "$PDATA/matter" ] && [ ! -e "$PFABRIC/.initialized" ]; then
    if [ -z "$(ls -A "$PFABRIC" 2>/dev/null)" ]; then
        if cp -a "$PDATA/matter/." "$PFABRIC/" 2>/dev/null; then
            chmod 700 "$PFABRIC" 2>/dev/null
            echo "<OK> Fabric vom alten Ort uebernommen."
        fi
    fi
fi
if [ -f "$PDATA/nummern.json" ] && [ ! -f "$PNUMMERN" ]; then
    cp -p "$PDATA/nummern.json" "$PNUMMERN" 2>/dev/null \
        && echo "<OK> Geraetenummern vom alten Ort uebernommen."
fi

[ -f "$PCONFIG/matter2lox.json" ] || echo '{}' > "$PCONFIG/matter2lox.json"
chmod 600 "$PCONFIG/matter2lox.json"

CF="$PCONFIG/matter2lox.json"
# Zurueckgespielt wird nach INHALT, nie nach Groesse. Stufe 2 = JSON-Objekt
# mit nicht leerem aktionstoken, 1 = JSON-Objekt mit mindestens einem
# Eintrag, 0 = nichts Brauchbares (dieselbe Einteilung wie in preupgrade.sh).
# Die Sicherung ersetzt die Konfiguration nur, wenn diese kein Token traegt
# und die Sicherung mehr traegt als sie. Bis 0.9.28 entschied "leer oder
# genau {}": eine beschaedigte Datei ("xx") blieb stehen, und eine Sicherung
# "{}" wurde als "wiederhergestellt" gemeldet (in WSL gemessen 25.09.2026,
# Pruefung-Matter2Lox-0.9.29, Faelle K3 und K5).
mt_inhalt() {
    python3 -c '
import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as d:
        c = json.load(d)
except Exception:
    print(0); sys.exit(0)
if not isinstance(c, dict) or not c:
    print(0)
elif str(c.get("aktionstoken") or "").strip():
    print(2)
else:
    print(1)
' "$1" 2>/dev/null || echo 0
}
# Nur bei einer Aktualisierung (I1).
if [ "$UPGRADE" = 1 ] && [ -f "$BK" ]; then
    CF_STUFE=$(mt_inhalt "$CF")
    BK_STUFE=$(mt_inhalt "$BK")
    if [ "$CF_STUFE" -lt 2 ] && [ "$BK_STUFE" -gt "$CF_STUFE" ]; then
        if [ "$CF_STUFE" -eq 0 ] && [ -s "$CF" ] && [ "$(cat "$CF" 2>/dev/null)" != "{}" ] \
           && [ ! -e "$CF.kaputt" ]; then
            # Die beschaedigte Datei bleibt zum Nachsehen liegen, wie in
            # mt_config() der Oberflaeche.
            cp "$CF" "$CF.kaputt" 2>/dev/null && chmod 600 "$CF.kaputt" 2>/dev/null
        fi
        if cp "$BK" "$CF"; then
            if [ "$BK_STUFE" -eq 2 ]; then
                echo "<OK> Konfiguration aus Sicherung wiederhergestellt."
            else
                echo "<INFO> Konfiguration aus Sicherung wiederhergestellt - sie traegt kein Aktionstoken."
            fi
        else
            echo "<WARNING> Die Sicherung $PFOLDER.backup.json liess sich nicht zurueckspielen."
        fi
    elif [ "$CF_STUFE" -lt 2 ] && [ "$BK_STUFE" -eq 0 ]; then
        echo "<INFO> Die Sicherung $PFOLDER.backup.json ist leer oder nicht lesbar - nicht zurueckgespielt."
    fi
fi
chmod 600 "$PCONFIG/matter2lox.json"

# ---------- Uebergang Gruppe 8 (0.9.44, Entscheidung 1, E1; Bauart Chromecast befehle_cmd_ein) ----------
# Der HTTP-Endpunkt fuer Loxone haengt seit 0.9.44 am Haken endpunkt_ein, ab Werk aus. Eine BESTEHENDE Anlage
# (Aktualisierung, Konfiguration mit Inhalt) behaelt ihn: fehlt der Schluessel, wird 1 eingetragen, dazu
# befehle_mqtt_ein und befehle_mqtt_entsperren mit 0. Vorhandene Werte bleiben. Eine leere Konfiguration ({}) bekommt
# nichts - sie ist neu. Nebendatei 0600, Laengenpruefung, rename. Laeuft nach dem Zurueckspielen der Sicherung und
# vor jedem Dienststart; die Befehlsbruecke startet erst der Waechter in cron.01min.
if [ "$UPGRADE" = 1 ] && [ "$(mt_inhalt "$CF")" -ge 1 ]; then
    MT_UE=$(python3 -c '
import json, os, sys
p = sys.argv[1]
try:
    with open(p, encoding="utf-8") as d:
        c = json.load(d)
except Exception:
    print("fehl")
    sys.exit(0)
if not isinstance(c, dict) or not c:
    print("leer")
    sys.exit(0)
neu = []
for k, w in (("endpunkt_ein", 1), ("befehle_mqtt_ein", 0), ("befehle_mqtt_entsperren", 0)):
    if k not in c:
        c[k] = w
        neu.append("%s=%d" % (k, w))
if not neu:
    print("da")
    sys.exit(0)
t = json.dumps(c, indent=4, ensure_ascii=False) + "\n"
tmp = p + ".neu"
try:
    fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as d:
        d.write(t)
    if os.path.getsize(tmp) != len(t.encode("utf-8")):
        raise OSError("Laenge")
    os.replace(tmp, p)
    os.chmod(p, 0o600)
except OSError:
    try:
        os.unlink(tmp)
    except OSError:
        pass
    print("fehl")
    sys.exit(0)
print(" ".join(neu))
' "$CF" 2>/dev/null)
    case "$MT_UE" in
        da|leer) ;;
        fehl|'') echo "<WARNING> Die Konfiguration liess sich nicht ergaenzen - der HTTP-Endpunkt fuer Loxone ist damit AUS. Wer ihn braucht: Reiter Einbindung in Loxone, Haken 'HTTP-Endpunkt fuer Loxone annehmen'." ;;
        *) echo "<INFO> Konfiguration ergaenzt: $MT_UE (bestehende Anlage - der HTTP-Weg bleibt an; Befehle ueber MQTT ab Werk aus)." ;;
    esac
fi

# ---------- Bridge (0.9.42, Beta) ----------
# Nur beim Upgrade: bridge.json und bridge_zugang.json aus der Zweitschrift
# neben dem Konfigordner zurueck (preupgrade.sh). Gestartet wird NICHTS - der
# Bridge-Container laeuft durch, sein Ordner liegt neben dem Datenordner.
# Weicht er von der neuen Soll-Gestalt ab, bietet die Oberflaeche
# "Einstellungen uebernehmen" an.
if [ "$UPGRADE" = 1 ]; then
    for BRF in bridge bridge_zugang; do
        BRB="$BASE/config/plugins/$PFOLDER.backup.$BRF.json"
        if [ ! -f "$PCONFIG/$BRF.json" ] && [ -f "$BRB" ]; then
            if cp "$BRB" "$PCONFIG/$BRF.json" 2>/dev/null; then
                chmod 600 "$PCONFIG/$BRF.json" 2>/dev/null
                echo "<OK> Bridge-Einstellung zurueckgespielt: $BRF.json"
            else
                echo "<WARNING> Die Bridge-Einstellung $BRF.json liess sich nicht zurueckspielen."
            fi
        fi
    done
fi
for BRF in bridge bridge_zugang; do
    [ -f "$PCONFIG/$BRF.json" ] && chmod 600 "$PCONFIG/$BRF.json" 2>/dev/null
done

# ---------- Architektur ----------
# 0.9.35 (Nr. 20): massgeblich ist das BENUTZERLAND, nicht der Kern. Raspberry
# Pi OS 32 Bit startet auf Pi 4/5 einen 64-Bit-Kern; uname -m sagt dann
# aarch64, Docker und jedes Abbild laufen aber als armhf - und den
# Matter-Server gibt es dafuer nicht. Bis 0.9.34 hiess das "64 Bit OK", und
# erst "docker pull" scheiterte.
ARCH=$(uname -m)
DPKG_ARCH=$(dpkg --print-architecture 2>/dev/null)
WORTBREITE=$(getconf LONG_BIT 2>/dev/null)
case "$DPKG_ARCH" in
    amd64|arm64) BENUTZERLAND64=1 ;;
    "") [ "$WORTBREITE" = "64" ] && BENUTZERLAND64=1 || BENUTZERLAND64=0 ;;
    *) BENUTZERLAND64=0 ;;
esac
case "$ARCH" in
    x86_64|aarch64|arm64) KERN64=1 ;;
    *) KERN64=0 ;;
esac
if [ "$KERN64" = 1 ] && [ "$BENUTZERLAND64" = 1 ]; then
    echo "<OK> Architektur $ARCH (${DPKG_ARCH:-Wortbreite $WORTBREITE}) ist 64 Bit."
else
    # Kein Abbruch mehr: die Bruecke selbst (reines Python) laeuft auch auf
    # 32 Bit - nur den Matter-Server kann dieser Rechner nicht betreiben. Bis
    # 0.9.34 endete das Skript hier mit Rueckgabe 1, noch vor der venv; ein
    # Matter-Server auf einem anderen Rechner liess sich dann gar nicht
    # anbinden, obwohl Hilfe und README genau diesen Weg nennen.
    echo "<WARNING> Das System ist nicht durchgehend 64 Bit: Kern $ARCH, Benutzerland ${DPKG_ARCH:-unbekannt} (Wortbreite ${WORTBREITE:-unbekannt})."
    echo "<WARNING> Den Matter-Server kann dieser LoxBerry NICHT selbst betreiben - er laeuft"
    echo "<WARNING> ausdruecklich nur auf 64-Bit-Systemen; ein 64-Bit-Kern unter einem"
    echo "<WARNING> 32-Bit-Raspberry-Pi-OS genuegt nicht. Ein Matter-Server auf einem ANDEREN"
    echo "<WARNING> Rechner laesst sich anbinden: Reiter Einstellungen, Haken 'vom Plugin"
    echo "<WARNING> betreiben lassen' abnehmen und dessen Adresse eintragen."
fi

# ---------- IPv6 ----------
# Matter beruht auf IPv6-Link-Local-Multicast. Ohne IPv6 laeuft gar nichts.
if [ -e /proc/net/if_inet6 ] && [ "$(cat /proc/sys/net/ipv6/conf/all/disable_ipv6 2>/dev/null)" != "1" ]; then
    echo "<OK> IPv6 ist auf diesem System aktiv."
else
    echo "<INFO> ACHTUNG: IPv6 sieht abgeschaltet aus."
    echo "<INFO> Matter beruht auf IPv6-Link-Local-Multicast und wird ohne IPv6 NICHT"
    echo "<INFO> funktionieren. Der Reiter Test des Plugins prueft das erneut und nennt"
    echo "<INFO> die Abhilfe. Die Installation laeuft weiter."
fi

# ---------- Python ----------
PY=""
if command -v python3 >/dev/null 2>&1 && python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3,9) else 1)'; then
    PY="python3"
fi
if [ -z "$PY" ]; then
    echo "<FAIL> Plugin installiert, aber nicht lauffaehig: es wurde kein Python 3.9 oder neuer gefunden ($(python3 -V 2>&1))."
    exit 1
fi
echo "<INFO> Verwendetes Python: $($PY -V 2>&1)"

# Warum nicht einfach 'test -x': eine venv, deren Python nicht mehr startet
# (Systemwechsel von 3.11 auf 3.13, halb geloeschter Ordner), sieht von
# aussen heil aus. Deshalb wird sie einmal WIRKLICH aufgerufen - und wenn
# das misslingt, steht der Grund im Protokoll, statt dass hier stumm
# geloescht und neu gebaut wird.
BRAUCHBAR=0
if [ -x "$VENV/bin/python3" ]; then
    if PRUEFAUSGABE=$("$VENV/bin/python3" -c 'import sys' 2>&1); then
        BRAUCHBAR=1
    else
        echo "<INFO> Die vorhandene virtuelle Umgebung startet nicht und wird neu gebaut."
        echo "<INFO> Grund: $PRUEFAUSGABE"
    fi
elif [ -d "$VENV" ]; then
    echo "<INFO> In $VENV steht kein ausfuehrbares python3 - die Umgebung wird neu gebaut."
fi
if [ "$BRAUCHBAR" -eq 0 ]; then
    rm -rf "$VENV"
    if ! "$PY" -m venv "$VENV"; then
        echo "<FAIL> Plugin installiert, aber nicht lauffaehig: die virtuelle Umgebung konnte nicht angelegt werden ($VENV)."
        echo "<FAIL> Fehlt das Paket python3-venv? (apt install python3-venv)"
        exit 1
    fi
    echo "<OK> Virtuelle Umgebung angelegt: $VENV"
fi

# 0.9.35 (Nr. 6): websockets kommt aus dem Plugin selbst, nicht aus dem Netz.
# Der Installer loescht bei JEDEM Upgrade auch bin/plugins/<ordner>/ samt venv
# (plugininstall.pl, purge_installation Schritt 7 haengt nicht an "all").
# Bis 0.9.34 holte dieses Skript das Paket danach jedes Mal von PyPI - ein
# kurzer Netzausfall waehrend einer AUTOMATISCHEN Aktualisierung liess den
# Dienst ohne Paket zurueck, und er startete nicht wieder. Das Wheel liegt
# unter bin/vendor/ (reines Python, py3-none-any, Fassung fest); geprueft
# wird seine Pruefsumme. Nur wenn es fehlt oder nicht passt, wird PyPI
# gefragt - mit fester Obergrenze der Hauptfassung.
WS_WHEEL="$PBIN/vendor/websockets-15.0.1-py3-none-any.whl"
WS_SHA256="f7a866fbc1e97b5c617ee4116daaa09b722101d4a3c170c787450ba409f9736f"
WS_OK=0
if [ -f "$WS_WHEEL" ] && [ "$(sha256sum "$WS_WHEEL" 2>/dev/null | cut -d' ' -f1)" = "$WS_SHA256" ]; then
    echo "<INFO> Installiere websockets aus dem Plugin (ohne Internet) ..."
    if timeout 900 "$VENV/bin/python3" -m pip install --no-index --no-cache-dir --disable-pip-version-check \
            "$WS_WHEEL" </dev/null; then
        WS_OK=1
    else
        echo "<WARNING> Das mitgelieferte websockets liess sich nicht installieren - versuche PyPI."
    fi
else
    echo "<WARNING> Das mitgelieferte websockets fehlt oder seine Pruefsumme passt nicht ($WS_WHEEL) - versuche PyPI."
fi
if [ "$WS_OK" = 0 ]; then
    echo "<INFO> Installiere websockets aus dem Internet ..."
    if ! timeout 2400 "$VENV/bin/python3" -m pip install --no-cache-dir --disable-pip-version-check \
            "websockets>=13,<16" </dev/null; then
        echo "<FAIL> Plugin installiert, aber nicht lauffaehig: das Paket websockets liess sich nicht installieren."
        echo "<FAIL> Ohne dieses eine Paket kann der Dienst nicht mit dem Matter-Server reden."
        echo "<FAIL> Abhilfe: Plugin erneut installieren, sobald das Netz wieder geht."
        exit 1
    fi
fi
# Rueckgabewert allein genuegt nicht - es wird nachgesehen, ob es sich laden
# laesst. Die Fehlermeldung des Ladeversuchs wird MITGEGEBEN: ohne sie steht
# im Protokoll nur, dass es nicht ging, und die haeufigste Ursache (ein Wheel
# fuer die falsche Architektur oder eine fehlende Systembibliothek) bleibt
# unsichtbar.
if ! LADEFEHLER=$("$VENV/bin/python3" -c 'import websockets' 2>&1); then
    echo "<FAIL> Plugin installiert, aber nicht lauffaehig: websockets ist installiert, laesst sich aber nicht laden."
    echo "<FAIL> Grund: $LADEFEHLER"
    exit 1
fi
WSVER=$("$VENV/bin/python3" -c 'import websockets; print(websockets.__version__)' 2>/dev/null || echo "unbekannt")
echo "<OK> websockets geladen, Fassung $WSVER"

# ---------- Docker ----------
if command -v docker >/dev/null 2>&1; then
    # docker info mit Frist: ein haengender Docker-Dienst haelt die
    # Installation sonst unbegrenzt auf (Welle 2, E4).
    if timeout -k 5 20 docker info >/dev/null 2>&1; then
        echo "<OK> Docker vorhanden und ansprechbar: $(docker --version 2>/dev/null)"
    else
        echo "<INFO> Docker ist installiert, antwortet aber nicht."
        echo "<INFO> Meist fehlt dem Benutzer loxberry die Gruppe docker:"
        echo "<INFO>   sudo usermod -aG docker loxberry   (danach neu anmelden)"
        echo "<INFO> Gruppe und Dienst richtet das LoxBerry-Plugin Docker NG ein:"
        echo "<INFO>   https://github.com/timanders22/LoxBerry-Plugin-Docker-NG"
    fi
else
    echo "<INFO> Docker ist nicht installiert."
    echo "<INFO> Das ist nur dann ein Problem, wenn das Plugin den Matter-Server"
    echo "<INFO> selbst betreiben soll. Wer bereits einen Matter-Server hat,"
    echo "<INFO> traegt in den Einstellungen einfach dessen Adresse ein."
    echo "<INFO> Docker nachruesten: LoxBerry-Plugin Docker NG installieren:"
    echo "<INFO>   https://github.com/timanders22/LoxBerry-Plugin-Docker-NG"
    echo "<INFO> (das aeltere Plugin Docker geht auch). Danach im Reiter"
    echo "<INFO> Einstellungen den Knopf 'Matter-Server einrichten' druecken."
fi

chmod 755 "$PBIN/dienst.sh" "$PBIN/matter_dienst.py" 2>/dev/null
chown -R loxberry:loxberry "$PBIN" "$PDATA" "$PLOG" "$PCONFIG" 2>/dev/null
chown -R loxberry:loxberry "$PFABRIC" 2>/dev/null
[ -f "$PNUMMERN" ] && chown loxberry:loxberry "$PNUMMERN" 2>/dev/null
chmod 600 "$PCONFIG/matter2lox.json"
chmod 700 "$PFABRIC" 2>/dev/null
chmod 700 "$PDATA/befehle" 2>/dev/null

# ---------- Dienst wieder anwerfen, wenn er vorher lief ----------
# Der Sollmerker liegt in data/plugins/<ordner>/ und wird vom Installer
# mitgeloescht. Bis 0.9.16 lief der Dienst nach einem Update deshalb gar
# nicht wieder an - bis jemand die Oberflaeche oeffnete und Start drueckte.
# In Loxone sah das aus wie ein ruhiges Haus: der Herzschlag, der genau das
# verhindern soll, schwieg ja ebenfalls.
#
# Zuerst aufraeumen, was in der Luecke angelaufen ist. Solange die Marke
# aus preupgrade.sh liegt, stammt jeder eigene Dienst aus der Zeit vor oder
# waehrend der Installation - etwa ein Knopfdruck in der Oberflaeche, der
# die Marke um Sekunden verpasst hat, oder ein Dienst aus der Zeit vor 0.9.26.
# Er laeuft mit altem Code und ohne PID-Datei; 'dienst.sh stop' sucht seit
# 0.9.26 argumentweise und findet auch ihn. Danach laeuft genau einer.
if [ -f "$MARKE" ] && [ -x "$PBIN/dienst.sh" ]; then
    MT_GESCHEITERT=$(cat "$PDATA/start_gescheitert" 2>/dev/null)
    MT_STOPP=$("$PBIN/dienst.sh" stop 2>&1)
    [ -n "$MT_GESCHEITERT" ] && echo "$MT_GESCHEITERT" 2>/dev/null > "$PDATA/start_gescheitert"
    case "$MT_STOPP" in
        *angehalten*) echo "<INFO> Ein Dienst lief waehrend der Installation und wurde beendet." ;;
    esac
fi
# Nur bei einer Aktualisierung (I1): eine Neuinstallation startet nichts
# (Regeln/06).
if [ "$UPGRADE" = 1 ] && [ -f "$LIEF" ]; then
    rm -f "$LIEF"
    if [ -x "$PBIN/dienst.sh" ]; then
        # MT_START_TROTZ_MARKE=1: die Marke liegt noch (sie faellt erst
        # unten, NACH dem Start - sonst koennte der Minutentakt in die
        # Luecke zwischen Abraeumen und Start fallen). Nur hier wird sie
        # uebergangen; sie ist die eigene, und dies ist der letzte Schritt
        # der Installation. Vorbild: Chromecast4lox 1.3.11, postroot.sh.
        #
        # 0.9.35 (Nr. 22): su nur als root. Dieses Skript laeuft als loxberry
        # (plugininstall.pl: sudo -n -u loxberry); dort verlangte su ein
        # Passwort - jedes Update schrieb einen Fehlversuch ins auth.log, und an
        # einer Konsole wartete su unsichtbar auf eine Eingabe. </dev/null in
        # jedem Fall. Rueckgabe 4 von dienst.sh heisst "nichts gestartet".
        if [ "$(id -u)" = "0" ]; then
            su -s /bin/bash loxberry -c "MT_START_TROTZ_MARKE=1 $(printf '%q ' "$PBIN/dienst.sh" start)" </dev/null >/dev/null 2>&1
        else
            MT_START_TROTZ_MARKE=1 "$PBIN/dienst.sh" start </dev/null >/dev/null 2>&1
        fi
        MT_START_RC=$?
        if [ "$MT_START_RC" = 0 ]; then
            echo "<OK> Der Dienst lief vor dem Update und wurde wieder gestartet."
        else
            echo "<WARNING> Der Dienst lief vor dem Update, liess sich aber nicht"
            echo "<WARNING> starten (Rueckgabe $MT_START_RC). Reiter Einstellungen, Knopf 'Dienst starten'."
        fi
    fi
elif [ "$UPGRADE" = 1 ]; then
    echo "<INFO> Der Dienst lief vorher nicht und wurde nicht gestartet."
else
    echo "<INFO> Neuinstallation - der Dienst wird nicht gestartet. Reiter Einstellungen, Knopf 'Dienst starten'."
fi
# Die Marke faellt NACH dem Start. postupgrade.sh entfernt sie als Fangnetz
# noch einmal; bei einer Neuinstallation gibt es sie gar nicht.
rm -f "$MARKE" 2>/dev/null

# ---------- Schlusszeile ----------
# Dieses Skript laeuft bei der Erstinstallation UND bei jedem Upgrade
# (plugininstall.pl uebergibt kein Kennzeichen). Bis 0.9.27 stand die
# Anleitung "Container anlegen oder Adresse eintragen" nach jedem Upgrade,
# auch ueber einer eben zurueckgespielten Konfiguration.
# Entschieden wird nach dem INHALT von matter2lox.json nach dem
# Zurueckspielen, mit derselben Bedingung, nach der die Linie ihre
# Zweitschrift beurteilt (mt_config_speichern() in mt_lib.php: ohne
# Aktionstoken ist es "die blanke Werkseinstellung"): lesbares JSON-Objekt
# mit nicht leerem aktionstoken. Fehlt es, erscheint die Anleitung.
# Gemessen am 24.09.2026: Pruefung-Matter2Lox-0.9.28/postinstall_hinweis.md.
MT_EINGERICHTET=0
if "$PY" -c '
import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as d:
        c = json.load(d)
except Exception:
    sys.exit(1)
ok = isinstance(c, dict) and str(c.get("aktionstoken") or "").strip() != ""
sys.exit(0 if ok else 1)
' "$CF" 2>/dev/null; then
    MT_EINGERICHTET=1
fi

if [ "$UPGRADE" = 1 ] && [ "$MT_EINGERICHTET" -eq 1 ]; then
    echo "<OK> Aktualisierung abgeschlossen, Einstellungen uebernommen."
elif [ "$UPGRADE" = 1 ]; then
    echo "<OK> Aktualisierung abgeschlossen."
else
    echo "<OK> Installation abgeschlossen."
fi
if [ -d "$PDATA/matter" ]; then
    echo "<INFO> ACHTUNG: Der Matter-Container zeigt noch auf den alten"
    echo "<INFO> Datenpfad ($PDATA/matter), der beim naechsten Update"
    echo "<INFO> geloescht wird. Bitte im Reiter Einstellungen einmal"
    echo "<INFO> 'Einstellungen uebernehmen' bzw. 'Matter-Server einrichten' druecken."
    echo "<INFO> Die angelernten Geraete bleiben dabei erhalten."
fi
if [ "$MT_EINGERICHTET" -eq 0 ]; then
    echo "<INFO> Weiter in der Plugin-Oberflaeche: Reiter Einstellungen, dort entweder"
    echo "<INFO> 'Matter-Server einrichten' druecken oder die Adresse eines vorhandenen"
    echo "<INFO> Matter-Servers eintragen."
fi
exit 0
