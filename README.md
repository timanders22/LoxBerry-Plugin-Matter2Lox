# LoxBerry-Plugin: Matter to Loxone

Bindet **Matter-Geräte** an Loxone an — Lampen, Steckdosen, Sensoren,
Thermostate, Behänge. Übersetzt Matter-Attribute in sprechende MQTT-Themen und
nimmt umgekehrt Schaltbefehle von Loxone entgegen.

> **Am echten Gerät geprüft (15.10.2026):** der python-matter-server mit einem
> Shelly 2PM Gen3 und Amazon Alexa – Kopplung per QR-Code, Schalten, *Fenster
> schließen*, *System trennen*. **Nur gegen Attrappen geprüft:** die übrigen
> Cluster, der matterjs-server und die Matter-Bridge (Beta, seit 0.9.42).
> Deshalb 0.9.x und nicht 1.0.0. Was sich nur an einer echten Anlage messen
> lässt, steht am Ende dieser Datei unter *Was nicht geprüft ist*.

## Neu in 0.9.64

- **Berichtigt – „seit einer halben Stunde nicht erreichbar“ gleich nach dem Start:** War der Matter-Server kurz vor einem Update, einem Neustart oder dem Anhalten des Dienstes gestört, zählte die ganze Pause als Ausfall mit, und die Ansage samt Meldung an SignalBot kam beim ersten Fehlversuch nach dem Start. Jetzt beginnt die halbe Stunde nach einer Pause von mehr als zehn Minuten neu (bei seltenem Herzschlag nach drei Herzschlägen).
- Der Healthcheck rechnet ebenso: Kurz nach dem Start des Dienstes ist eine fehlende Verbindung zum Matter-Server ein Hinweis, danach eine Warnung und erst nach einer halben Stunde ein Fehler.
- **Berichtigt – Dienst angehalten:** Wurde der Dienst mit dem Knopf angehalten, während die Verbindung zum Matter-Server als gestört gemeldet war, blieb eine andauernde Störung nach dem nächsten Start stumm, und nach einer behobenen kam Tage später noch „wieder erreichbar“. Mit dem Anhalten ist die Meldung jetzt erledigt: Eine andauernde Störung wird nach einer halben Stunde neu gemeldet, eine Entwarnung kommt nicht mehr. Dasselbe gilt, wenn Sie den Herzschlag auf 0 stellen. Nach einem Neustart des Dienstes oder einem Update gilt eine gemeldete Störung wie bisher als gemeldet.
- **Behoben – Entwarnung ging verloren:** Ließ sich „wieder erreichbar“ in dem Augenblick nicht weitergeben, etwa weil der LoxBerry überlastet war, blieb die Entwarnung aus und der nächste Ausfall ebenfalls. Jetzt versucht es das Plugin erneut, erst nach einer Minute, dann in wachsendem Abstand bis zu einer Viertelstunde.
- **Ansagen und SignalBot:** Hat sich eine Störung schon erledigt, bevor die Meldung hinausgeht, wird sie nicht mehr gesendet. Was während einer laufenden Ansage dazukommt, geht gleich danach hinaus und bleibt nicht liegen. Tritt dieselbe Störung nach einer Entwarnung bald wieder ein und hält an, kommt die zweite Meldung, sobald die eingestellte Sperre („Dieselbe Meldung frühestens wieder nach“) vorbei ist; bisher blieb sie aus. Wird eine Meldung eingeschaltet, während die Störung schon besteht, kommt sie nach der üblichen Wartezeit einmal; bisher blieb sie aus. Wer die Ansage ausschaltet, während eine Meldung noch auf das Ende der Sperre wartet, bekommt sie über SignalBot, sofern das eingeschaltet ist.
- **Healthcheck bei voller oder gesperrter Speicherkarte:** Lassen sich Daten- oder Konfigurationsordner des Plugins nicht beschreiben, nennt der Healthcheck das jetzt als Warnung.
- **SignalBot ohne Broker:** Ist der MQTT-Broker gerade nicht erreichbar, holt das Plugin die Meldung nach, sobald er wieder da ist, auch die Entwarnung. Bisher ging sie verloren.
- **LoxBerry-Benachrichtigung geht nicht mehr verloren:** Nimmt der Webserver des LoxBerry sie gerade nicht an, etwa kurz nach einem Stromausfall, versucht es das Plugin später erneut. Sie zählt im LoxBerry jetzt als Meldung dieses Plugins; bisher zählte sie als Meldung des Systems. Danach richtet sich, ob der LoxBerry dazu eine E-Mail schickt.

## Neu in 0.9.63

- **Neu – Zustand im Healthcheck des LoxBerry:** Das Plugin meldet dem LoxBerry selbst, ob es arbeitet. Geprüft wird: die Einstellungen, der Brückendienst und sein Lebenszeichen, die Verbindung zum Matter-Server, ob jedes angelernte Gerät erreichbar ist und, wenn eingeschaltet, ob die Matter-Bridge läuft. Zu sehen ist das in LoxBerry unter *Healthcheck*.
- Fehlt in der `general.json` die Angabe, ob das MQTT-Gateway von selbst startet (LoxBerry 3.0), gilt es jetzt wie bei LoxBerry selbst als eingeschaltet. Bisher meldete das Plugin dort zu Unrecht, das Gateway sei aus.
- Gehen die Auswahl oder der Zugang der Matter-Bridge verloren, holt das Öffnen der Seite sie aus der Zweitschrift zurück.
- Scheitert der Start des Brückendienstes, meldet der Healthcheck „läuft nicht“ statt „angehalten“.
- Wird eine abgebrochene Aktualisierung wiederholt, etwa nach einem Stromausfall, kommen Einstellungen und Daten auf den Stand davor zurück.
- Springt die Uhr des LoxBerry während einer Aktualisierung zurück, ruht der Hintergrundlauf trotzdem bis zu ihrem Ende. Bisher konnte er mitten in der Aktualisierung anlaufen.

## Neu in 0.9.62

- **Neuer Reiter „Schaubild“:** Er zeigt jedes Matter-Gerät als Karte mit Zustand, Messwerten und dem Anfang seiner Themen in Loxone. An der Karte lassen sich Schalter, Helligkeit, Behang und Sollwert bedienen; ein Schloss nur nach ausdrücklicher Bestätigung und nur, wenn „Schlösser schalten zulassen“ gesetzt ist. Schalten ist dort ab Werk aus; der Probelauf zeigt auch so, was gesendet würde und was es aufhielte. Darunter stehen die letzten 20 Befehle mit Herkunft und Ergebnis.
- **Neu – Zertifikat des Miniservers:** Ist die Verbindung zum Miniserver verschlüsselt, prüft auch die Anmeldeprüfung im Reiter *Bridge* jetzt dessen Zertifikat: anerkannte Stelle und Loxone-Name des Miniservers. Lässt es sich nicht prüfen, verbindet sie wie bisher und meldet es im Protokoll und im Reiter *Test*. Wer das nicht will, wählt unter *Verbindung zum Miniserver* „verschlüsselt, nur mit geprüftem Zertifikat“; dann verbindet sie in diesem Fall nicht. Die Matter-Bridge selbst prüft das Zertifikat wie bisher immer.
- **Berichtigt:** Der Text zum Kontakt nannte „1 = offen“. Matter meldet 1 für „geschlossen“; die gesendeten Werte ändern sich nicht. Wer den Wert aus der Liste nach diesem Text in Loxone eingebunden hat, prüft bitte die Richtung.
- **Berichtigt:** Die Testzeile „Führen Oberfläche und Dienst dieselben Vorgabewerte?“ war rot, weil sie Einstellungen verlangte, die der Dienst nicht liest.
- **Berichtigt:** Zwei weitere Testzeilen waren rot, ohne dass etwas fehlte: die zum Schutzmerkmal der Formulare und die zur Sperre von Fabrics und Kopplungsfenster. Gesperrt waren beide.
- Beschriftungen sind mit ihrem Eingabefeld verbunden: Ein Klick auf den Text setzt den Cursor in das Feld, und ein Vorleseprogramm nennt es.
- Kommt ein Eingabewert als Liste statt als Text, antwortet das Plugin mit „400“ und einer Erklärung statt mit einer PHP-Meldung.
- Reiter *Test*: Ist ein Eintrag der Sprachausgabe ungültig, nennt die Prüfzeile ihn samt Grund. Bisher stand dort nur, dass die Ansage aus ist.

## Neu in 0.9.61

- Gemeinsames Sprachmodul 1.5.1 (Beitrag von Liver64, AWM-Abfuhr PR #4): Ist das Plugin Sonos4Lox auf demselben LoxBerry installiert und sind dort Zonen eingerichtet, wird die Sonos-Zone (Sprachausgabe und weitere Ausgabeziele) aus einer Liste gewählt statt von Hand eingetippt. Ohne Sonos4Lox bleibt das Eingabefeld. Ein gespeicherter Zonenname, den Sonos4Lox nicht mehr kennt, bleibt erhalten und wählbar.
- Interne Verweise in Kommentaren vereinheitlicht; am Verhalten ändert sich nichts.
- In der Oberfläche fehlte an einzelnen Stellen das Leerzeichen zwischen zwei Angaben, weil PHP den Zeilenumbruch hinter `?>` verschluckt (etwa „Zustandaus“ statt „Zustand aus“); berichtigt.

## Neu in 0.9.59

- **Berichtigt – reservierte Namen unter `haus/tuer/` (Entscheidung des Hausherrn 23.11.2026):** Bisher ging ein Kontaktsensor oder Türschloss namens „Zaehler“ (auch „Zähler“) oder „Anbieter“ als `haus/tuer/zaehler/offen` bzw. `haus/tuer/anbieter/…` hinaus – auf der Ebene, auf der die Anbieter ihr Lebenszeichen (`haus/tuer/zaehler/<anbieter>`) und ihre Kennung (`haus/tuer/<name>/anbieter`) senden. Solche Namen werden jetzt abgewiesen und gemeldet, nicht umbenannt: Fiele ein Thema eines Geräts auf `zaehler` oder `anbieter`, geht von diesem Gerät unter `haus/tuer/` nichts hinaus, das Protokoll nennt es einmal, und der Reiter *Test* zeigt die neue Zeile „Trägt eine Tür oder ein Schloss einen Namen, der unter haus/tuer/ reserviert ist?“ rot. Abhilfe: das Gerät umbenennen (Reiter *Geräte anlernen*); danach gilt der neue Name. Der Name ist kein Feld der Einstellungen, sondern steht im Gerät – beim Speichern gibt es deshalb nichts zu beanstanden.
- Aktualisierungsfall: Hat eine frühere Fassung unter einem solchen Namen schon gesendet, gilt dieser feste Name nicht mehr, und der Dienst räumt die gemerkten Themen darunter ab (mit Nachlesen beim Broker, alle 5 Minuten ein Versuch, bis er bestätigt). Andere Namen und Themen ändern sich nicht; eine Anlage ohne ein so benanntes Gerät merkt davon nichts.
- **Neu – Themen-Präfix auf einem gemeinsamen Bereich (Entscheidung des Hausherrn 23.11.2026 „Nur gemeinsame Bereiche“):** Ein Präfix, das einer der gemeinsamen Bereiche ist oder darin beginnt (`haus/<bereich>` bzw. `haus/<bereich>/…` für abfahrt, abfuhr, alarm, ansage, anwesenheit, energie, fahrzeug, kalender, klima, pv, raumklima, sonne, speicher, strompreis, szene, tag, tuer, usv, wetter), weisen Speichern im Reiter *MQTT* und das Zurückspielen einer Sicherung jetzt mit Namen ab: Dort liefern die Plugins einander Zustände ohne eigenes Präfix. `haus` allein und andere Präfixe unter `haus/` (etwa `haus/fenster`) bleiben erlaubt; Groß und Klein zählen wie bei MQTT (`Haus/tuer` ist ein anderes Präfix). Ist ein solches Präfix schon gespeichert, ändert sich am Betrieb nichts – der Dienst sendet weiter darunter und nennt es einmal im Protokoll, und der Reiter *Test* zeigt die Zeile „Liegt das Themen-Präfix außerhalb der gemeinsamen Bereiche unter haus/?“ rot. Dieselbe Zeile vergleicht die Liste der Bereiche zwischen Oberfläche und Dienst. Die Befehlsbrücke benutzt dasselbe Präfix.
- Selbsttest des Dienstes (`matter_dienst.py --selbsttest`): neue Zeile zu den reservierten Namen. Gemessen auf dem Arbeitsrechner (Python, PHP 7.4 und 8.4, nachgebildete Installation); am Gerät nicht gemessen.
- **Gemeinsames Modul für die gemeinsamen Bereiche:** Liste, Prüfung, Protokollzeile und Texte der Regel zum Themen-Präfix (oben) kommen jetzt aus dem gemeinsamen Modul `haus_bereiche.php`/`haus_bereiche.py`, das alle Plugins mit einstellbarem Präfix tragen. Das Verhalten bleibt gleich; bei ausgeschalteter MQTT-Veröffentlichung ist die Zeile im Reiter *Test* grau mit eigenem Hinweis. Die Befehlsbrücke 1.0.4 nennt ein solches Präfix in ihrer Einrichtungsprüfung.
- **Statusmeldungen an SignalBot (Auftrag des Hausherrn 23.11.2026):** Im Reiter *Einstellungen* steht unter den Sprachansagen der neue Block „Meldungen an SignalBot“, ab Werk aus. Eingeschaltet schickt das Plugin dieselben Anlässe, die es ansagen kann – je Anlass eigener Haken, auch ohne eingerichtete Ansage – als Nachricht über MQTT an das Plugin SignalBot (Thema `haus/meldung/<ordner>`, nie retained; SignalBot ab 0.9.44 mit „Meldungen unter haus/meldung annehmen“ und diesem Ordner unter „Meldungen anderer Plugins annehmen von“). Dieselbe Meldung frühestens wieder nach der eingestellten Sperre (Vorgabe 60 Minuten), „wieder da“ nur nach einer gemeldeten Störung, höchstens 10 Nachrichten je Stunde, darüber eine Sammelzeile; die Nachtruhe stellt SignalBot. Ein Text, der wie ein Zugangsdatum aussieht, geht nicht hinaus. Der Knopf „Testmeldung senden“ prüft den Weg mit Quittung, die Zeile darunter nennt die letzte. Gemeinsames Modul `meldung.php`, Texte im Abschnitt `[SIGNALMELDUNG]`.
- Gemeinsames Sicherungsmodul auf 1.3.0 nachgezogen (Einheitlichkeit, wie in der Welle Lade-Beanstandungen); am Verhalten von „Einstellungen sichern“ und „Einstellungen zurückspielen“ ändert sich nichts.

## Neu in 0.9.58

- Gemeinsames Sprachmodul 1.5.0 (Entscheidung des Hausherrn 22.11.2026): Die Nachtruhe der Ansagen kann an Nicht-Schultagen (Samstag, Sonntag, Feiertage, Ferien) später enden. Neues Feld „Nachtruhe an Nicht-Schultagen bis“ bei „Wann gesprochen wird“, ab Werk leer: Dann gilt die Zeit, die im Plugin Ferien und Feiertage eingestellt ist (MQTT-Thema `haus/ansage/nachtruhe_frei_bis`); ohne sie endet die Nachtruhe wie an Schultagen. Ob heute ein Schultag ist, sagt `haus/kalender/heute/frei` (nur bei `haus/kalender/datum` = heute); ohne diese Aussage zählen nur Samstag und Sonntag. Dringende Ansagen übergehen die Nachtruhe wie bisher. Ohne Vorgabe und ohne eigene Zeit ändert sich nichts.
- Reiter Test: neue Zeile zum Ende der Nachtruhe an Nicht-Schultagen (Quelle der Zeit, Art des heutigen Tages).

## Neu in 0.9.57

- **Geändert – keine fest eingetragene Fassungsnummer mehr (Entscheidung des Hausherrn 22.11.2026):** Der Cache-Schlüssel des QR-Lesers (`qr-scanner.js?v=…`) ist jetzt die installierte Fassung aus demselben gemeinsamen Stück wie die Kopfzeile (`fassung.php`). Bis 0.9.56 stand dort fest die Nummer 0.9.50, unter der der QR-Leser aufgenommen wurde; ein Browser konnte deshalb nach einem Update eine alte Fassung des Skripts aus seinem Zwischenspeicher nehmen. Gemessen auf dem Arbeitsrechner (PHP 7.4 und 8.4, nachgebildete Installation); am Gerät nicht gemessen.

## Neu in 0.9.56

- Die Kopfzeile zeigt jetzt die installierte Fassung, einheitlich in allen Plugins.

## Neu in 0.9.55

- **Behoben – Takt lief während des Updates:** Während einer Aktualisierung ruht jetzt der Minutentakt, bevor irgendetwas angelegt wird. Bis 0.9.54 lief er in der Lücke zwischen dem Löschen der alten Fassung und `postinstall.sh` und legte im Datenordner `befehle/` neu an. Ist die Marke eine Stunde oder älter, liegt sie in der Zukunft oder enthält sie keine Unixzeit, gilt sie nicht, damit eine abgebrochene Aktualisierung den Takt nicht dauerhaft stilllegt. Alle Plugins dieser Reihe fragen die Marke mit demselben Block ab. Es wirkt schon beim Update auf diese Fassung, denn der Installer legt die Takte der neuen Fassung vor der Lücke an, und das `preupgrade.sh` der neuen Fassung legt die Marke an. Gemessen in einer Nachstellung des Update-Ablaufs auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Geändert – Befehlsbrücke 1.0.3:** Während einer Aktualisierung legen Wächter und Start der Befehlsbrücke nichts mehr an. Bis 1.0.2 entstanden in der Lücke `befehle/`, die Optionsdateien und die Sperrdatei, bevor die Marke den Start abwies. Gemessen in einer Nachstellung auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Gemeinsames Sprachmodul 1.4.4:** Das Modul bringt einen gemeinsamen Weg mit, die Einstellungen der Sprachausgabe in der Konfiguration zu prüfen: unbekannte Einträge verwerfen, jeden ungültigen Eintrag einzeln nennen und alles mit denselben Sätzen melden. Dieses Plugin ruft diesen Weg nicht auf; an seinem Verhalten ändert sich dadurch nichts. Gemessen auf dem Arbeitsrechner: Abschrift byte-gleich mit der Stammfassung 1.4.4, Abschnitt [ANSAGE] der Sprachdateien um die drei Sätze dieses Wegs ergänzt und gleich der Textdatei 1.4.4 (317 Schlüssel), Syntax unter PHP 7.4 und 8.4; am Gerät nicht gemessen.

## Neu in 0.9.54

- **Einstellungen sichern und zurückspielen wie in den übrigen Plugins:** Beide Knöpfe im Reiter *Einstellungen* laufen jetzt über das gemeinsame Sicherungsmodul (Fassung 1.2.11), das auch die anderen Plugins dieser Reihe benutzen. Der Knopf *Einstellungen zurückspielen* wirkt nur mit dem neuen Haken „Ja, die geltenden Einstellungen durch die Sicherung ersetzen“; ohne ihn wird nichts gelesen und nichts geändert.
- **Die Matter-Bridge reist mit:** Ist die Matter-Bridge eingerichtet, trägt die Sicherung jetzt auch ihre Einstellungen (Haken *Bridge betreiben*, Auswahl der Bausteine) und ihren Zugang (Loxone-Benutzer und -Kennwort, Kennwort der Bridge-Oberfläche). Bisher fehlten sie, und nach einem Umzug war die Bridge neu einzurichten. Die Datei ist deshalb noch mehr wie ein Passwort zu behandeln. Die Fabric und die Kopplungsdaten der Bridge stehen weiter nicht darin; sie haben eigene Knöpfe. Ebenso bleibt der Merker, ob die Bridge beim ersten Anlegen eigene Namen setzt, auf dem Gerät: Er richtet sich nach der Knotenablage dieser Anlage und behält beim Zurückspielen seinen geltenden Wert. Hat sich der Zugang durch das Zurückspielen geändert, verlangt der nächste Start der Bridge zuerst eine neue Testanmeldung.
- **Unbekannte Einstellungen weisen die Datei nicht mehr ab:** Eine Einstellung, die diese Fassung nicht kennt, wird verworfen und mit ihrem Namen genannt; der Rest wird zurückgespielt. Bisher wurde die ganze Datei abgewiesen. Einträge der geltenden Einstellungen, die diese Fassung nicht kennt, fallen beim Zurückspielen weg und werden ebenfalls mit Namen genannt, nie mit Wert.
- **Ältere Sicherungen:** Sicherungen aus 0.9.17 bis 0.9.53 werden an ihrem Kopf erkannt und angenommen. Einstellungen, die eine solche Fassung noch nicht kannte, behalten ihren geltenden Wert, und die Meldung nennt sie; bisher galt für die meisten die Werkseinstellung, und eine Sicherung aus 0.9.17 wurde abgewiesen. Eine Sicherung ohne `endpunkt_ein` lässt den HTTP-Endpunkt wie bisher an. Sicherungen ganz ohne Kopf (bis 0.9.16) sind von einer fremden Datei nicht sicher zu unterscheiden und werden abgewiesen. Eine Datei mit dem Kennzeichen eines anderen Plugins wird als Ganzes abgewiesen.
- **Leere Werte löschen nichts:** Ein leerer Wert in der Datei überschreibt keinen bestehenden; der bisherige bleibt, und die Meldung nennt ihn. Bisher galt das nur für das Aktionstoken.
- **Wie bisher:** Jeder Wert wird mit derselben Prüfung wie im Formular geprüft; eine Datei mit einem unzulässigen Wert ändert gar nichts, und alle Beanstandungen werden genannt. Eine Datei mit einem Sprechtoken wird abgewiesen, die hinterlegten Sprechtoken bleiben.
- **Zweitschrift bei jedem Speichern:** Die Zweitschrift `matter2lox.backup.json` neben dem Konfigordner wird jetzt bei jedem Speichern nachgezogen; bisher nur, wenn die Konfiguration ein Aktionstoken trug. Nach dem Zurückspielen prüft das Plugin, ob die Zweitschriften der Konfiguration und der Bridge-Dateien mit ihren Dateien übereinstimmen, und sagt es, wenn nicht.
- **Was danach geschieht, steht in der Meldung:** ob der Dienst läuft (er übernimmt die Einstellungen binnen weniger Sekunden selbst und wird nicht neu gestartet), ob die Befehlsbrücke gestartet oder angehalten wurde, ob der Container neu angelegt werden muss und dass Bridge-Einstellungen beim nächsten Start der Bridge wirken.
- **Knopf „Dokumentation“:** `plugin.cfg` nennt jetzt `WEBSITE=` mit diesem Repository; LoxBerry übernimmt die Adresse bei der Installation und zeigt sie in der Plugin-Verwaltung als Knopf.
- **Nicht gemessen:** Diese Fassung wurde nicht auf einem LoxBerry installiert. Gemessen wurde mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4, der über einen Webserver die echten Knöpfe drückt, und mit den Sicherungen aller 40 Vorfassungen 0.9.14 bis 0.9.53 im Arbeitsordner.
- **Sicherungsmodul 1.2.11:** Wandelt ein Plugin beim Zurückspielen eine Sicherung aus einer Textdatei um, sagt die Meldung das jetzt mit einem gemeinsamen Satz, und Mängel darin werden in allen Plugins mit denselben Bezeichnungen genannt. Dieses Plugin wandelt keine Textdateien um; an seinem Verhalten ändert sich dadurch nichts. Gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4. Am Gerät nicht gemessen.

## Neu in 0.9.53

- **Verbindung zum Miniserver wie LoxBerry:** Im Reiter *Bridge*, Schritt 2, steht die Auswahl *Verbindung zum Miniserver* mit *wie LoxBerry*, *unverschlüsselt* und *verschlüsselt (TLS)* (Einstellung `tls` in `matter2lox.json`: `"auto"`, `0`, `1`; Vorgabe `"auto"`). *Wie LoxBerry* verbindet verschlüsselt, wenn der LoxBerry den Miniserver mit https führt (*System, Miniserver*; in `general.json` `Preferhttps` 1 oder `Transport` `https`), und nimmt dann dessen https-Port (`Porthttps`, sonst 443); sonst unverschlüsselt mit `Port` (sonst 80). Andere Werte werden abgewiesen und gemeldet, im Formular wie beim Zurückspielen einer Sicherung; der eingetippte Wert bleibt sichtbar.
- **Nur die Bridge ist betroffen:** Matter2Lox spricht den Miniserver an zwei Stellen an, beide für die Matter-Bridge (Beta): die Testanmeldung (Abruf der Strukturdatei) und die Konfiguration, mit der matterbridge-loxone im Container selbst verbindet. Beide nehmen Adresse, Port und Verbindungsart jetzt aus einer einzigen Stelle. Der Brückendienst und MQTT sind nicht betroffen. Eine Änderung startet eine laufende Bridge neu.
- **Verschlüsselt mit dem Cloud-Namen:** Das gültige Zertifikat des Miniservers lautet auf `<IP mit Bindestrichen>.<Seriennummer>.dyndns.loxonecloud.com`; an der IP zeigt er ein selbstsigniertes. Der Container verbindet deshalb mit diesem Namen. Die Seriennummer stammt aus `msInfo.serialNr` der Strukturdatei, die die Testanmeldung holt, oder aus der Adresse, auf die der Miniserver umleitet; geraten wird sie nie. Fehlt sie oder steht beim Miniserver keine IPv4-Adresse, verbindet die Bridge nicht über die IP, sondern sagt im Reiter *Bridge*, im Reiter *Test* und im Protokoll, was zu tun ist. Widersprechen sich die beiden Quellen, wird das gemeldet. Die Testanmeldung selbst geht wie im Dashboard 0.9.44 verschlüsselt zur IP, ohne das Zertifikat zu prüfen – nur so lernt sie die Seriennummer. Der Reiter *Test* prüft, ob der Name auf die IP auflöst; der DNS-Rebind-Schutz eines Routers kann das verhindern (Fritz!Box: Ausnahme `dyndns.loxonecloud.com` eintragen).
- **Bestehende Einstellung bleibt:** Fehlt `tls`, gilt `"auto"`, und das Vervollständigen der Konfiguration trägt es so ein. Wer `tls` ausdrücklich auf `0` hatte, behält das; führt der LoxBerry den Miniserver mit https, zeigen der Reiter *Bridge* und der Reiter *Test* das rot, und das Protokoll nennt es einmal je Lauf.
- **Umleitung auf https:** Seit Firmware 17.3 leitet ein Miniserver `http://` mit 308 auf eine https-Adresse um. Die Testanmeldung folgt dem nicht und meldete bisher nur „antwortete unerwartet, Adresse prüfen“. Jetzt erkennt sie die Umleitung (301, 302, 307, 308 mit einer https-Adresse) und schreibt sie einmal je Lauf als eigene Zeile ins Protokoll; dasselbe gilt für die Meldung *Unexpected server response: 308* im Protokoll des Bridge-Containers. Der Reiter *Test* zeigt dann die Zeile *Leitet der Miniserver auf https um?*.
- **Nicht gemessen:** Diese Fassung wurde nicht auf einem LoxBerry installiert. Gemessen wurde mit einem Prüfstand unter PHP 7.4, 8.4 und 8.5 auf dem Arbeitsrechner, mit einer `general.json` wie am Gerät gemessen, einer nachgebauten Umleitung und einer vorgegebenen Namensauflösung. Ob matterbridge-loxone im Container mit dem Cloud-Namen verbindet, ist an keinem LoxBerry gemessen.

## Neu in 0.9.52

- **Konfiguration wird vervollständigt:** Fehlen in `matter2lox.json` Einstellungen, die eine neuere Fassung mitbringt, trägt das Plugin sie jetzt einmal mit ihrer Vorgabe in die Datei ein – beim Start des Dienstes und am Ende einer Aktualisierung (`postupgrade.sh`). Bisher ergänzte das Plugin fehlende Einstellungen nur beim Lesen; in die Datei kamen sie erst beim nächsten Speichern im Formular. Das Protokoll nennt die ergänzten Namen in einer Zeile, nie die Werte; das Installationsprotokoll sagt, was geschah.
- Geschrieben werden die Werte, die in der Datei stehen, plus die fehlenden Vorgaben. Schlüssel, die das Plugin nicht kennt, bleiben stehen; geschrieben wird nur, wenn etwas fehlt, auf demselben Weg wie beim Speichern (Rechte 0600, Zweitschrift). Eine fehlende Einstellung galt beim Lesen schon bisher mit ihrer Vorgabe, am Verhalten ändert sich deshalb nichts. `endpunkt_ein` trägt das Vervollständigen nicht ein: den Übergang einer bestehenden Anlage setzt weiter allein die Aktualisierung, und ein hier festgeschriebenes „aus“ könnte eine spätere Aktualisierung nicht mehr berichtigen.
- Während einer Aktualisierung geschieht nichts: Der Übergang in `postinstall.sh`, der einer bestehenden Anlage den HTTP-Endpunkt einschaltet, läuft vorher. Eine fehlende, leere oder beschädigte Datei und eine Datei ohne Aktionstoken oder mit leerem Aktionstoken werden nicht angefasst; das Aktionstoken selbst wird nie eingetragen, damit die Oberfläche beim ersten Aufruf weiterhin ein neues erzeugt.
- Gemessen ist das im Prüfstand unter PHP 7.4 und 8.4 auf dem Arbeitsrechner, einschließlich der neuen Kommandozeile `bin/mt_vervollstaendigen.php` und des Aufrufs aus dem Dienst. Nicht gemessen ist es an einem LoxBerry, also weder die Reihenfolge der Installationsskripte bei einer echten Aktualisierung noch der Start des Dienstes dort.
- Leere Objekte (`{}`) in der Datei bleiben beim Vervollständigen erhalten, auch verschachtelte und solche unter unbekannten Schlüsseln; sie werden dabei nicht mehr zu leeren Listen (`[]`). Das Speichern im Formular bleibt, wie es war.

## Neu in 0.9.51

- **Ansage-Brücke des Dienstes:** `bin/mt_ansage.php` nimmt eine LoxBerry-Wurzel nur noch an, wenn `config/plugins`, `data/plugins` und `config/system/general.json` vorhanden sind; sonst antwortet es mit `KENNUNG=WURZEL` und Rückgabewert 1.
- **Gemeinsames Sprachmodul 1.4.3:** Als LoxBerry-Wurzel aus `LBHOMEDIR` gilt für die Sprachausgabe nur noch ein Ordner mit `config/plugins`, `data/plugins` und `config/system/general.json`; bis 1.4.2 genügte `config/system`, und ein Prüfstand oder Rest mit diesem Ordner wurde wie ein LoxBerry gelesen. Auf einem LoxBerry ändert sich nichts.

## Neu in 0.9.50

Diese Fassung entstand nach Vorschlägen von centauri (PR #1, #2, #3).

- **QR-Code per Kamera oder Foto:** Im Reiter *Geräte anlernen* stehen unter dem Codefeld drei Knöpfe: *Mit Kamera scannen*, *QR-Foto aufnehmen* und *QR-Bild auswählen*. Das Bild wird im Browser gelesen und nicht hochgeladen; der erkannte Code landet nur im Codefeld, abgesendet wird erst mit *Jetzt anlernen*. Die Kamera lässt sich nur auf einer über HTTPS geladenen Seite verwenden, über HTTP bleiben Foto und Bild. Der Leser ist jsQR 1.4.0 (Apache-2.0), er liegt mit seiner Lizenz im Plugin und wird von keinem fremden Server geholt. An einem echten Telefon ist das noch nicht geprüft.
- **Dataset vom Border-Router:** Die Antwort wird strenger gelesen. Angenommen wird nur eine gerade Zahl von 20 bis 600 Hexadezimalziffern, als reiner Text oder als JSON-Zeichenkette; ungerade Längen, Objekte und einseitige oder einfache Anführungszeichen werden abgewiesen. Die Fehlermeldung zeigt keinen Teil der Antwort mehr an, denn eine fehlerhafte Antwort kann den Netzschlüssel enthalten. Bisher standen bis zu 80 Zeichen darin, auch im Zwischenspeicher des Reiters *Test*.
- **Nur im Netz suchen:** Der Haken wird im Dienst jetzt so ausgewertet wie alle anderen Haken. Aus der Oberfläche kam schon bisher nur 0 oder 1, deshalb ändert sich am Verhalten nichts.
- **Lesehilfe für die englische Oberfläche** (nach einem Vorschlag von centauri, PR #1): Im Reiter *Einbindung in Loxone* steht in der englischen Oberfläche eine aufklappbare Tabelle. Sie nennt zu jedem Endstück der MQTT-Themen und Befehle das englische Wort, die Bedeutung und den Wertebereich, etwa `helligkeit` = brightness, 0–100 %. Die Themen selbst bleiben deutsch und unverändert, denn an jedem Namen hängen bestehende Loxone-Projekte. Die deutsche Oberfläche bleibt, wie sie ist. Die Loxone-Vorlagen tragen in der englischen Oberfläche schon bisher englische Kommentare; Titel, Suchtexte, Themen und Adressen sind in beiden Sprachen gleich.
- **Reiter Test:** Eine neue Zeile prüft, ob der QR-Leser vollständig daliegt und jsQR unverändert ist (SHA-256 der Datei).
- Der Titel der MQTT-Befehlsvorlage eines Geräts ohne Namen zeigt wieder „Gerät“ statt einer verstümmelten Zeichenfolge.

## Neu in 0.9.49

- Gemeinsames Sprachmodul 1.4.2: Wird eine Ansage bewusst nicht gesprochen (gerade eben schon gesagt, gesperrt oder Ruhezeit), steht das im Protokoll jetzt so – und nicht mehr als Fehler.

## Neu in 0.9.48

- **Update:** Scheitert die Sicherung oder die Marke, bricht das Update ab und die bisherige Fassung bleibt.
- **Sprechtoken:** Ein von Hand eingetragenes Alexa- oder Google-Token wird nicht mehr vom Token des Nachbar-Plugins überschrieben.
- **Formular:** Ein beanstandeter Tafel- oder HomePod-Name bleibt zur Korrektur im Feld stehen.

## Neu in 0.9.47

**Ab dieser Fassung sind die Sprachansagen ab Werk an, auch nach einem Update, wenn Sie die Ausgabeart nie gespeichert haben.** Eine gespeicherte Einstellung bleibt, wie sie ist, auch „aus“. **Ausschalten:** Reiter *Einstellungen*, Abschnitt *Sprachansagen*, Ausgabeart **„aus“** wählen und speichern; das bleibt auch nach jedem weiteren Update aus.

* **Was angesagt wird:** nur der Ausfall: Der Dienst meldet seit 30 Minuten keinen nutzbaren Matter-Server, und wieder da (nur nach einer angesagten Störung); nachts schweigt das. Taster und andere Ereignisse werden nicht angesagt, sie gehören nach Loxone.
* **Wohin:** ab Werk zugleich Loxone Music Server (braucht seine Adresse), Google-Lautsprecher über Chromecast4lox (braucht dort ein Standardgerät oder hier den Namen) und Amazon Echo über Alexa-NG. Ein Ziel, das nicht bereitsteht, wird ohne Fehler übergangen; der Abschnitt *Sprachansagen* sagt, was ihm fehlt. Das Sprechtoken der beiden Plugins müssen Sie nicht abschreiben: Es wird übernommen, in der Konfiguration gespeichert und nachgezogen; ein von Hand eingetragenes bleibt.
* **Wann nicht:** Nachtruhe 22 bis 7 Uhr (einstellbar, wird nicht nachgeholt; Dringendes spricht trotzdem), dieselbe Ansage höchstens einmal in 30 Minuten (einstellbar) und solange Loxone das retained MQTT-Thema `haus/ansage/ruhe` auf 1 setzt (das gilt auch für Dringendes). Die Testansage spricht immer. Ausgabeart, Ziele und Regeln reisen in der Sicherung mit, das Sprechtoken nie.
* **Der Dienst wartet nicht auf Lautsprecher:** Gesprochen wird in einem eigenen Vorgang.


## Neu in 0.9.46

Pflegefassung. Meldungen im LoxBerry-Benachrichtigungszentrum gingen aus dem regelmäßigen Lauf verloren, das ist behoben.


## Neu in 0.9.45

Pflegefassung der Nachtwelle (29.10.2026), ohne neue Funktion und ohne Änderung an Werten, Themen
und Befehlen:

* **Befehlsbrücke 1.0.2** (gemeinsame Stammfassung, bisher 1.0.0): `stop` legt als root nichts mehr an,
  `befehle_start.log` wird gekappt, eine leere Uhr startet den Dienst nicht, der Befehlsordner ist nur für
  das Plugin lesbar (0700). Die Vorlage der MQTT-Befehle baut das Plugin selbst; sie hatte schon
  Windows-Zeilenenden (CRLF). Ein Neuimport ist nicht nötig.
* **Reiter Test, neue Zeile „Gateway V2: sind alle Datenpunkte der Hakenliste angehakt?“** Unter MQTT-Gateway V2
  liest das Plugin `config/system/subscriptions.json` und nennt jeden Datenpunkt der Hakenliste, der dort nicht
  angehakt ist, und jeden, bei dem „Noncached“ nicht stimmt (`status/ok` und `geraet<N>/erreichbar` brauchen es, die übrigen nicht; geprüft werden nur die Haken der
  Liste, deren Gerät es in dieser Anlage gibt).
  Unter Gateway V1 und bei ausgeschalteter MQTT-Veröffentlichung heißt die Zeile „trifft nicht zu“.
* **Knopf „Dienst starten“ grün** (Reiter Einstellungen), wie die Hausregel es sagt: Starten stört den Betrieb
  nicht; Anhalten und Neustarten bleiben orange.

## Neu in 0.9.44

Werte und Befehle über MQTT – der Weg des LoxBerry-Plugins Musterprojekts. Der HTTP-Endpunkt mit Token bleibt für
bestehende Anlagen, hängt aber an einem eigenen Haken.

* **Befehle über MQTT (gemeinsame Befehlsbrücke):** Loxone schaltet Matter-Geräte über den UDP-Eingang des
  MQTT-Gateways: `matter/befehl/geraet<N>/<Endpunkt>/<Befehl>` – schalter, umschalten, helligkeit, farbtemperatur,
  farbton, saettigung, loxfarbe, rollo, lamelle, rollo_auf/_zu/_stopp, soll_heizen, soll_kuehlen, betriebsart,
  luefter, identify, sperren, entsperren – dazu `…/geraet<N>/abruf` und `matter/befehl/abruf`. Jede Antwort kommt als
  `…/quittung`. Haken *Befehle über MQTT annehmen* (Reiter MQTT, ab Werk aus); schaltende Befehle brauchen wie bisher
  *Schreibende Befehle zulassen*, Schlösser *Schlösser schalten zulassen*, Entsperren über MQTT zusätzlich *Schlösser
  über MQTT entsperren erlauben* (ab Werk aus). Dieselbe Prüfung wie der HTTP-Endpunkt (Bereiche, Schlossbremse,
  derselbe Wert höchstens einmal je Minute); ein über MQTT eingereihter Befehl verfällt nach 30 s, ohne Verbindung
  zum Matter-Server wird er abgelehnt. Kein Rohweg, keine Kopplung über MQTT. Neu als Abhängigkeit: mosquitto-clients.
* **HTTP-Endpunkt hinter dem Haken** *HTTP-Endpunkt für Loxone annehmen* (Reiter Einbindung in Loxone): neu
  installiert aus, **nach dem Update an** – bestehende Projekte laufen unverändert weiter, die Antworten sind
  byte-gleich. Aus heißt 403 `GRUND=ENDPUNKT_AUS`.
* **Lebenszeichen** `matter/status/zaehler` (0 bis 999, je Herzschlag), dazu `status/ok` und `status/ts`; `online`,
  `ok` und `ts` bleiben für bestehende Projekte. Ein Zahlen-Zustand ohne Aussage meldet jetzt **-1** (Sollwerte
  -999) statt eines Strichs; Texte und `haus/…` unverändert.
* Reiter **Einbindung in Loxone**: Namenstabelle der Gateway-Eingänge mit Kopierknopf, V2-Hakenliste (Noncached,
  Resetaftersend), Befehlstabelle, Vorlage *MQTT-Befehle* je Gerät; der HTTP-Weg zugeklappt darunter. Die drei
  Seiten aus dem Musterprojekt in der neuen Form (Werte als Virtuelle Eingänge, Befehle „Matter2Lox: …“ am Ausgang
  „LoxBerry MQTT-Gateway“, Statustexte).
* **Berichtigt:** Der Dienst liest in `befehle/` nur noch Befehlsdateien (sonst hätte er die Dateien der
  Befehlsbrücke gefressen). Der Rückfall auf die bekannte Liste der gekoppelten Systeme greift auch, wenn das Gerät
  nicht antwortet. Die Prüfzeile Router-Advertisements warnt auch ohne Thread-Dataset – geteilte Thread-Geräte aus
  Google Home, Apple Home oder Alexa brauchen die Route trotzdem; der Hilfetext zum Border-Router sagt jetzt, wie man
  Geräte aus diesen Systemen holt. Ohne php-xml fehlen im Reiter Test keine Zeilen mehr; der Formulartest zählt je
  Formular; Downloads leeren vorher den Ausgabepuffer; der Bridge-Zugang behält nach einer Beanstandung den
  eingetippten Namen. Bridge: Frage an die matterbridge mit Gesamtfrist, Pfadvergleich über realpath, ein
  liegengebliebener eigener Hilfscontainer wird vor dem nächsten Lauf entfernt (ein fremder nicht), kein
  `curl_close()`-Hinweis unter PHP 8.5. Hakenskripte: einheitliche Prüfung von Wurzel und Ordnername, Sicherung der
  Bridge-Einstellungen nur mit Inhalt und atomar; Startsperre des Dienstes neben dem Datenordner; Hängergrenze
  mindestens 180 s.
* Nicht am Gerät geprüft; Prüfstand unter PHP 7.4, 8.4 und 8.5 (Brücke, Endpunkt, Oberfläche), Hakenskripte in WSL.

## Neu in 0.9.43

Einbindung in Loxone in Vollausstattung: Schritt 7 des Reiters zeigt statt der Baustein-Liste mit 16 Zeilen
drei fertig verbundene Seiten aus dem LoxBerry-Plugins Musterprojekt – je mit Schritt-für-Schritt-Anleitung
(„So übernehmen Sie diese Seite“), Tabelle, Hinweisen und Bild (drei Bilder).

* **Seite „Matter2Lox“** (21 Zeilen): Überwachung am Lebenszeichen `MATTER_1_ALTER` (Analogwertvalidierung,
  Tmc 300 s) und am MQTT-Herzschlag `matter_ts`, 600 s Bestätigung, eigene Meldung „Gerät antwortet nicht“ für
  Geräte am Netz (gesperrt, solange das Plugin selbst gestört ist), Status „Zustand (Matter)“.
* **Seite „Matter2Lox Geräte“** (27 Zeilen): dimmbare Leselampe mit Farbtemperatur (Dimmer, nur die Helligkeit
  geht hinaus – 0 schaltet aus), Steckdose mit Leistung und Zählerstand, Klimasensor, Matter-Taster (kurz und
  lang) und Bewegungsmelder über das MQTT-Gateway; die Namen der Gateway-Eingänge rechnet der Reiter aus dem
  Themen-Präfix.
* **Seite „Matter2Lox Bridge“** (3 Zeilen): die Gegenrichtung – ein Loxone-Schalter und ein Fühler für Alexa,
  Google Home und Apple Home; der Reiter *Bridge* verweist darauf.
* **Berichtigt – wer nach der bisherigen Liste gebaut hat, bitte ansehen:** Der Schwellwertschalter „Matter Werte
  veraltet“ (900/600 auf `ALTER`) entfällt. `ALTER` wächst in einem ruhigen Haus bis etwa 30 Minuten (das Plugin
  schreibt nur bei Änderungen) und ist ein Lebenszeichen, keine Altersgrenze – zu erwarten waren Fehlalarme und
  keine Meldung bei stehendem LoxBerry. „Beleuchtungssteuerung“, „Entprellung“ und „Vergleicher“ gab es so in
  Config nicht (jetzt Dimmer mit Sts/Str, „folgt nicht“ als Statuszeile); die Lampe bekam je Schaltvorgang zwei
  Befehle, jetzt einen.
* **Vorlagen (nur die Form):** Einheit `<v.0>` an Ja/Nein-Werten, Zählern und ganzzahligen Feldern, `<v.0> s` an
  `ALTER` (bisher überall `<v.1>`); die Behälterkommentare kommen aus der Sprachdatei und tragen kein
  Tagesdatum mehr (englische Oberfläche: englischer Kommentar, die Titel bleiben deutsch); die Sammelvorlage heißt
  „Matter alle Geräte“ statt „Matter alle Geraete“. **Eingelesene Vorlagen laufen unverändert weiter** – die neue
  Form bekommt nur, wer neu importiert, bei der Sammelvorlage mit neuem Behältertitel.
* Reiter Einbindung: Schritt 6 nennt `ALTER` als Lebenszeichen; der überholte Hinweis zum Update auf 0.9.10 ist
  entfernt; Spaltenkopf „Name“. Englische Oberfläche: die Bausteinnamen stehen deutsch wie im Musterprojekt.
* Dienst, Endpunkt, Themen und Bridge unverändert. Gerendert unter PHP 7.4, 8.4 und 8.5, Vorlagen gegen das
  Musterprojekt geprüft; nicht am Gerät.

## Neu in 0.9.42: Matter-Bridge (Beta)

Neuer Reiter **Bridge (Loxone → Alexa/Google/Apple)**: ausgewählte
Loxone-Bausteine erscheinen in Alexa, Google Home und Apple Home – die
Gegenrichtung zu *Geräte anlernen*. **Ab Werk aus, nicht am Gerät erprobt.**

* **Container:** `luligu/matterbridge:3.10.13` (feste Fassung, nicht `latest`)
  mit eigenem Label `de.loxberry.plugin.bridge=<ordner>`. Der Matter-Server
  trägt weiter `de.loxberry.plugin.folder=`; kein bestehender Knopf und auch
  *Einstellungen übernehmen* fasst die Bridge nicht an. Aufruf mit
  `--bind 127.0.0.1`, `--novirtual`, `--port 5550`,
  `--vendorId 65521 --productId 32768` (0xFFF1/0x8000 – dezimal, weil
  matterbridge Hex als 0 liest), eigenem Healthcheck, Speichergrenze 640 MB
  und Docker-Protokoll 2 × 2 MB.
* **Plugin:** matterbridge-loxone 2.1.1 über `npm ci` mit der mitgelieferten
  Sperrdatei (`bin/bridge_npm/`, 8 Pakete, Prüfsummen der npm-Registry) in den
  Bridge-Ordner, Registrierung mit `matterbridge --add`. Danach braucht die
  Bridge kein Internet mehr.
* **Loxone-Benutzer:** eigener Benutzer mit Recht *Webseite/Apps*. Das
  Kennwort wird einmal beim Speichern geprüft (ein Abruf der Strukturdatei) und
  steht nur in `bridge_zugang.json` und der abgeleiteten Plugin-Konfiguration
  (beide 0600), nie im Protokoll oder in der Oberfläche.
* **Wächter gegen die Anmeldesperre** in drei Stufen: kein Start ohne
  gelungene Testanmeldung; Stopp beim 2. Anmeldefehler in den ersten 120 s;
  Stopp beim 3. seit dem letzten Erfolg im Minutentakt. Netzfehler zählen nie.
  Danach Sperrmerker, rote Ampel, eine Benachrichtigung – und kein Takt startet
  neu.
* **Bausteinwahl** aus der Strukturdatei mit Vorschlag des Matter-Typs
  (Schalter → `outlet`, Lichtkreise → `lightoutput`, Jalousie → `shade`,
  Sensoren); Raumregler, Tore, Türen und Alarm sind ausgegraut, mit Grund.
* **Koppeln:** QR-Bild und Code im Reiter (nie im Protokoll, Protokollfilter
  für Codes, QR-Adresse und QR-Grafik), Kopplungsfenster für ein weiteres
  System (Alexa **und** Google), Liste der gekoppelten Systeme, Anleitung für
  die Google Home Developer Console. Google braucht einen Matter-Hub wie den
  Google Home Speaker oder einen Nest-Lautsprecher; ein Chromecast allein
  genügt nicht.
* **Sicherung** der Kopplungsdaten vor jedem Neuanlegen und Abbau (ohne das
  Loxone-Kennwort), Zurückspielen wie bei der Fabric; die Deinstallation
  entfernt nur Container mit dem Bridge-Label.

Außerdem: Spalte *Matter-Softwarestand (Angabe des Geräts)* in *Erkannte
Geräte*; öffnet die eigene Verbindung ein Kopplungsfenster am Gerät, heißt der
Öffner jetzt „Matter2Lox“.

## Neu in 0.9.41

Am 15.10.2026 mit dem python-matter-server, einem Shelly 2PM Gen3 und einem Amazon Echo an echten
Geräten geprüft: Kopplung per QR-Code mit Alexa, die Liste der gekoppelten Systeme, Schalten aus
beiden Systemen, *Fenster schließen*, *System trennen* (das fremde System verschwand, die Liste ging
von zwei auf ein System zurück, Matter2Lox blieb verbunden) und das Entfernen des Geräts; im
Protokoll stand kein Kopplungscode. Geändert sind nur Texte und Anzeige:

* *Fremde Systeme trennen*: der Zusatz, der Weg sei am Gerät nicht erprobt, entfällt an Haken,
  Knopf, Hilfe und Meldungen. Der Haken bleibt ab Werk aus, das Häkchen je Zeile bleibt Pflicht, und
  die eigene Verbindung wird weiter hart abgewiesen. Mit dem matterjs-server ist das Trennen weiter
  nur gegen die Attrappe gemessen.
* *Gekoppelte Systeme*: die eigene Zeile heißt „Matter2Lox (Test-Hersteller-ID)“ statt „Test“ (so
  nennt der Matter-Server die Hersteller-ID 0xFFF1). Erkannt wird sie an der eigenen Verbindung
  (CurrentFabricIndex), nicht an der Hersteller-ID.
* Spalte *Trennen*: ist der Haken an, die Steuerung aber aus, steht dort „Steuerung aus (Reiter
  Einstellungen)“ statt „aus (Reiter Einstellungen)“.
* Reiter *MQTT*: das Thema `firmware` heißt in der Erklärung „Matter-Softwarestand (Angabe des
  Geräts)“. Das muss nicht die Firmware des Herstellers sein – ein Shelly meldet über Matter z. B.
  1.3.0-s2, seine Shelly-Firmware ist 2.1. Der Themenname bleibt `firmware`.

## Neu in 0.9.40

*Fenster schließen* (Reiter *Geräte anlernen*) wirkt jetzt auch ohne die Freigabe schreibender
Befehle, denn Schließen nimmt Zugang weg und gibt keinen; das Öffnen des Fensters und das Trennen
fremder Systeme brauchen sie weiter.

## Neu in 0.9.39

Kopplungsfenster mit QR-Bild, Dauer und „Fenster schließen“, die Liste der gekoppelten Systeme je
Gerät – und zuerst ein Sicherheitsbefund. Gebaut gegen eine Attrappe beider Matter-Server
(python-matter-server und matterjs-server), **nicht am Gerät**: im Haus gibt es kein Matter-Gerät.

* **Sicherheitsbefund: der Kopplungscode stand im Protokoll.** Seit 0.9.10 schrieb der Dienst beim
  Öffnen eines Kopplungsfensters den manuellen Code und den QR-Text in `matter2lox.log` (Zeile
  „Befehl … (fenster): ok=1 Kopplungsfenster geoeffnet. Manueller Code: …“), und beide reisten in
  der Einmalmeldung nach dem Knopfdruck. Ein solcher Code gilt nur, solange das Fenster offen ist
  (der Server erzeugt je Fenster einen neuen) – er bleibt aber ein Zugang auf Zeit, und das
  Protokoll hängt oft an Fehlerberichten. Seit 0.9.39 stehen die Codes nur noch strukturiert in der
  Antwort des Dienstes (Datei 0600, nach dem Lesen gelöscht) und in `fenster.json` im Datenordner
  (0600, gelöscht bei Ablauf oder „Fenster schließen“), nie in einer Meldung. Dazu maskiert ein
  Schutzfilter am Protokoll jeden MT:-Text und jeden 11- oder 21-stelligen Code, und `antworten/`
  ist wie `befehle/` 0700 mit Dateien 0600. **Empfehlung: alte Protokolle löschen** – Reiter
  *Logdateien*, *Logdatei leeren*. Die neue Zeile *Steht ein Kopplungscode im Protokoll?* im Reiter
  *Test* zeigt, ob noch etwas darin steht.
* **QR-Bild.** Das Kopplungsfenster zeigt den Code als Bild zum Scannen, als Zahl zum Abtippen
  (`1234-567-8901`) und als QR-Text – sofort nach dem Öffnen, oben im Reiter *Geräte anlernen*,
  darüber ein gelber Sicherheitshinweis („Der Code ist ein Schlüssel …“). Das Bild entsteht auf dem
  LoxBerry (`bin/qr_svg.py`, Text über die Standardeingabe, nie über die Kommandozeile), als SVG
  direkt in der geschützten Seite, ohne Fremdquelle und ohne JavaScript. Gelingt es nicht, steht
  „Bild nicht erzeugt – bitte den Code unten abtippen“ da.
* **Dauer wählbar:** 3, 5, 10 oder 15 Minuten, Vorgabe 5. Die Dauer geht immer an den Server
  (`timeout`); bis 0.9.38 nahm er seine eigene Vorgabe. Die **Restzeit** läuft auf der Seite mit,
  ohne Nachfragen beim LoxBerry; ohne JavaScript steht „Offen bis 21:47:30 Uhr“ da. Nach dem
  Neuladen (F5) ist das Fenster weiter zu sehen, bis es abläuft; bis 0.9.38 waren die Codes nach
  120 s weg, während das Fenster noch offen war. War das Fenster schon offen, gilt die alte
  Restzeit weiter, und die Seite sagt es.
* **Fenster schließen:** schließt das Fenster sofort (Matter-Befehl `RevokeCommissioning`) – und
  jedes andere, das am Gerät gerade offen ist, auch das eines fremden Systems. War keines mehr offen,
  sagt es die Meldung.
* **Gekoppelte Systeme anzeigen** (grün, liest nur, ohne Steuerungsfreigabe): eine Tabelle mit
  Nummer, System (Herstellername vom Matter-Server, sonst aus einer kleinen eigenen Liste), Hersteller-ID
  und Bezeichnung; die Zeile *dieses Plugin* ist Matter2Lox selbst. Gelesen wird bei jedem Druck frisch
  vom Gerät (Attribute `0/62/1` und `0/62/5`, ungefiltert), mit beiden Servern auf demselben Weg.
* **Fremdes System trennen.** Mit dem neuen Haken *Fremde Systeme vom Gerät trennen zulassen*
  (Reiter *Einstellungen*, ab Werk aus) bekommt jede
  fremde Zeile ein Häkchen und den Knopf *System trennen*. Der Dienst liest die Liste unmittelbar
  davor neu, weist die eigene Verbindung hart ab und meldet danach, was die neu gelesene Liste zeigt.
  Belegt ist der Weg im Quelltext beider Server; am Gerät geprüft am 15.10.2026 mit dem
  python-matter-server (siehe *Neu in 0.9.41*).
* **Kopplungsfenster am Gerät:** liefert der Matter-Server den Fensterzustand des Geräts (Cluster 60),
  steht im Reiter, ob gerade ein Fenster offen ist und wer es geöffnet hat – auch ein fremdes. Liefert
  er ihn nicht, fehlt die Zeile.
* **Rohweg und Endpunkt bleiben zu.** Die Sperre der Cluster 31, 48, 49, 60, 62 und 63 im Rohweg ist
  unverändert, der Endpunkt kennt keine der neuen Aktionen. Die Knöpfe gehen über einen eigenen Weg,
  der genau zwei Befehle annimmt (`60/RevokeCommissioning`, `62/RemoveFabric`); die Zeile *Bleiben
  Fabrics und Kopplungsfenster für Rohweg und Endpunkt gesperrt?* im Reiter *Test* prüft das.
* **Rohdurchreichung ohne Fabrics:** mit *Unbekannte Attribute roh weiterreichen* gingen bis 0.9.38
  auch die Cluster 31 (Zugriffsrechte), 60 (Kopplungsfenster), 62 (Fabrics, Zertifikate) und 63
  (Gruppenschlüssel) auf den Broker und in das Abbild des Endpunkts (`aktion=roh`). Seit 0.9.39 nicht
  mehr – wie schon der Cluster 29.
* **Neue Zeile im Reiter *Test*:** *Kann das Plugin QR-Bilder erzeugen?* (mit der Zeit, die das Bild
  braucht).
* **Fremdbestandteil:** `bin/vendor/qrcodegen-1.8.0-py3-none-any.whl` – QR Code generator library von
  Project Nayuki, MIT-Lizenz, unverändert von PyPI (sha256
  `06bf87021bc351f1c6e722ac67db8a059c4fe27bbfbca39ed7a9a2364abdd7a6`, geprüft vor jedem Laden).

## Neu in 0.9.38

Baustein-Liste in der Schreibweise des Leitungswerkzeugs.

* **Baustein-Liste (Reiter Einbindung in Loxone, Schritt 7):** Die Spalte „Eingänge verbinden mit“
  nennt die Quellen in fester Form: `Ausgang von #3` statt „I ← #3“, `I1 = #6, I2 = #7` statt
  „I1 ← #6, I2 ← #7“, `Ausgang AQ von #11` statt „I ← #11 (AQ)“, am Statusbaustein `V1 = #2, V2 = #5`.
  Gleiche Bausteine, gleiche Verbindungen; den Taster an der Beleuchtungssteuerung (#11) schließen
  Sie wie bisher selbst an.
* Gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Neu in 0.9.37

Kopf wie alle Hausplugins: Statusübersicht über den Reitern, Zusammenfassung oben im ersten Reiter.

* Die **Zusammenfassung** oben im Reiter Einstellungen („Dieses Plugin ist die Brücke, nicht der
  Matter-Controller“) steht jetzt in einem grünen statt einem gelben Kasten – sie ist eine
  Erklärung, keine Warnung. Gelb bleiben die Warnungen weiter unten.
* Die Statuskacheln über den Reitern (Dienst, Container, Geräte, MQTT) bleiben, wie sie sind.
* Nur Oberfläche; gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Neu in 0.9.36

Zwei kleine Punkte aus der Verbesserungsliste (Docker-1-E5, Matter2Lox-k1).
Gemessen an einer Docker-Attrappe unter PHP 7.4, 8.3 und 8.5; **nicht am
Gerät**, und der Healthcheck selbst ist nicht in einem echten Container
gelaufen.

* **Healthcheck für den Matter-Server-Container – nur, wo das Abbild keinen
  hat.** Aus der Registry gelesen: `python-matter-server` bringt keinen mit,
  `matterjs-server` einen eigenen (`/usr/local/bin/healthcheck.sh`, alle 60 s,
  Startfrist 15 Minuten). Für `python-matter-server` legt das Plugin den
  Container jetzt mit einem eigenen an: eine TCP-Verbindung mit `python3` auf
  die WebSocket-Schnittstelle (127.0.0.1, eingestellter Port), dieselben Zeiten
  wie beim Nachfolger. Beim `matterjs-server` und bei jedem anderen Abbild setzt
  das Plugin keinen und überschreibt nichts.
* **Neue Zeile im Reiter *Test*:** *Healthcheck des Containers* – healthy,
  starting, unhealthy (mit Fehlschlägen in Folge und letzter Ausgabe) oder
  „kein Healthcheck“. Docker startet einen Container, der unhealthy wird,
  **nicht** neu; die Zeile ist eine Auskunft.
* **Ein vorhandener Container muss nicht neu angelegt werden.** Der
  Healthcheck zählt nicht als Abweichung, das Update hält also keinen Server
  an. Er kommt beim nächsten Neuanlegen von selbst (etwa *Einstellungen
  übernehmen*, Umstieg oder *Matter-Server einrichten*); bis dahin sagt der
  Reiter *Test* „kein Healthcheck – … beim nächsten Neuanlegen“.
* Die Aufrufzeile im Reiter *Einstellungen* zeigt die neuen Schalter
  (`--health-cmd` … `--health-retries 6`) mit.

## Neu in 0.9.35

Umsetzung der Prüfung vom 03.10.2026: Fehler, Sicherheit, Zusammenspiel mit
anderen Plugins und neue Funktionen. Gemessen an einer Matter-Server-Attrappe,
die das Rohformat des echten Servers nachbildet (Strukturen mit Feldnummern,
Statusliste bei `write_attribute`), an Attrappen für Docker und LoxBerry und
unter PHP 8.3 sowie Python 3.11; **nicht am Gerät** und nicht unter PHP 7.4
gelaufen (dort nur auf Syntax geprüft).

> **Nach dem Update einmal Hand anlegen:** Wer den Matter-Server vom Plugin
> betreiben lässt, drückt im Reiter *Einstellungen* auf **„Einstellungen
> übernehmen“**. Erst dann lauscht der Container nur noch auf 127.0.0.1 (siehe
> unten). Vorher wird automatisch eine Sicherung der Fabric angelegt; die
> Geräte bleiben angelernt.

**Fehler, die auf echten Anlagen gewirkt hätten**

* **Gerätetypen wurden nie erkannt.** Der Matter-Server liefert Strukturen
  mit Feldnummern (`{"0": 21, "1": 1}`), das Plugin suchte `deviceType`. Folge
  bis 0.9.34: leere Typanzeige, und `haus/tuer/<name>/offen` ging **nie**
  hinaus.
* **Größere Anlagen verbanden sich endlos neu.** Die WebSocket-Bibliothek
  nimmt ab Werk höchstens 1 MiB je Nachricht; der Knotenbestand einer Bridge
  ist größer. Jetzt ohne Grenze, wie im Client des Matter-Servers selbst.
* **Abgelehnte Schreibvorgänge galten als Erfolg** (Sollwert außerhalb der
  Grenzen: `OK=1`). Jetzt wird der Status des Geräts ausgewertet
  (`CONSTRAINT_ERROR` & Co.).
* **Die Warteschlange blockierte den Dienst.** Ein Gerät, das nicht antwortet,
  hielt alle anderen bis zu 60 s auf, und ein Anlernen konnte den Wächter
  einen „hängenden“ Dienst mitten im Vorgang neu starten lassen. Befehle
  laufen jetzt nebeneinander (je Gerät der Reihe nach), der Herzschlag läuft
  weiter.
* **Die Reihenfolge der Befehle war Zufall** (zufällige Dateinamen). Jetzt
  zeitlich; von mehreren Stellbefehlen derselben Art für ein beschäftigtes
  Gerät geht nur der jüngste hinaus (die älteren: `OK=2`, überholt).
* **Wartezeit abgelaufen:** Der Endpunkt sagt jetzt verlässlich, ob ein Befehl
  sicher nicht ausgeführt wurde (`OK=0`) oder noch läuft (`OK=2`).

**Sicherheit**

* Der eigene Matter-Server-Container lauscht nur noch auf **127.0.0.1**
  (Haken *nur lokal*, ab Werk an). Bis 0.9.34 war er im ganzen LAN ohne
  Anmeldung bedienbar – Token und Schlossfreigabe liefen dort ins Leere.
* **Schlossbremse neu:** `sperren` wird nie mehr unterdrückt oder gebremst;
  ein verworfener Befehl wird nicht mehr als gesendet gemerkt;
  `entsperren` gilt nur als unverändert, wenn das Schloss wirklich entriegelt
  meldet.
* **Rohweg:** Schlösser auch dort nur mit Schlossfreigabe; Zugriffsrechte,
  Fabrics und Netzzugang (Cluster 31, 48, 49, 60, 62, 63) gesperrt; die
  Nutzlast muss ein JSON-Objekt sein.
* **Lesetoken:** ein zweites Token nur für lesende Aufrufe.
* Fremde Container werden nicht mehr angefasst: Ein Container ohne Label gilt
  nur noch als Altbestand dieses Plugins, wenn sein `/data` die Fabric des
  Plugins ist. Die Vorgabe für den Containernamen heißt jetzt
  `matter2lox-server` (bisher `matter-server`, wie in der offiziellen
  Anleitung – und damit wie der Server mancher Home-Assistant-Anlage).
* Die Deinstallation führt kein Skript mehr als root aus, das dem Benutzer
  loxberry gehört.

**Zusammenspiel mit anderen Plugins**

* Das Plugin legt `mqtt_subscriptions.cfg` und `mqtt_resetaftersend.cfg` an.
  Das MQTT-Gateway von LoxBerry abonniert die Themen damit **selbst** (auch
  Fassung 1), und Tastendrücke kommen als Impuls an.
* `haus/tuer/`: Namen bleiben fest, fremde Werte werden nicht überschrieben
  (siehe Abschnitt *Türen und Schlösser*).
* Container mit dem Label des Plugins unter einem anderen Namen werden
  gefunden und lassen sich entfernen; die Deinstallation räumt sie mit ab.
* Reiter *Test*: Belegung der Ports 5580/5540 (wer lauscht?), IPv6-Router-
  Advertisements für Thread (`accept_ra`, `accept_ra_rt_info_max_plen`),
  Bluetooth-Adapter, Gateway-Dateien.
* Die Loxone-Vorlagen tragen die LoxBerry-IP (oder eine eingetragene Adresse)
  statt der Adresse, unter der der Browser die Seite aufgerufen hat.

**Neue Funktionen**

* `loxfarbe`: der Ausgang des Loxone-Lichtbausteins direkt (RGB `BBBGGGRRR`
  und Lumitech `20bbbtttt`); XY oder Farbton/Sättigung je nach Lampe. Dazu
  `farbe_xy` und die Themen `farbe_x`/`farbe_y` – XY ist bei Farblampen
  Pflicht, Farbton/Sättigung nicht.
* Jalousie: `lamelle` (Lesen und Stellen) und `position_ziel`.
* Taster: `taste_anzahl` sowie fertige Impulsthemen `taste_kurz`,
  `taste_lang`, `taste_doppelt` und `taste_dreifach` – je Druckart ein
  Eingang in Loxone. Das Gateway setzt sie nach dem Senden auf 0
  (`mqtt_resetaftersend.cfg`), und das Vollbild wiederholt sie nie.
* Neue Themen `betrieb_fehler` und `rvc_fehler` (Fehler von Waschmaschine,
  Spülmaschine, Saugroboter usw.).
* Neue Themen `tuerzustand` (Schloss mit Türsensor), `thermostat_betrieb`,
  `luftdruck_hpa`. Die Antwort trägt nach Schalt- und Schlossbefehlen `IST=`.
* Ausgangsvorlage je Endpunkt (Bridges, Mehrfachschalter), Sollwerte mit
  einer Nachkommastelle, neue Ausgänge für Farbe, Lamelle, Schloss und
  Betriebsart.
* Anlernen über die IP-Adresse des Geräts; Gerätenummer im Reiter als Auswahl
  mit Namen; Eingaben bleiben nach jedem Knopf stehen; „Entfernen“ und
  „Neues Token“ nur mit Bestätigungshaken.
* Container: Abweichung zwischen eingestellter und laufender Aufrufzeile wird
  erkannt („Einstellungen übernehmen“); Neuanlegen mit Rückweg (der alte
  Container bleibt, bis der neue läuft) und automatischer Fabric-Sicherung;
  **Fabric wiederherstellen** aus einer Sicherung oder einem hochgeladenen
  Archiv. Option `--primary-interface`.
* **Umstieg auf den Nachfolger `matterjs-server` (Beta, ungeprüft):** ein
  Knopf unter *Für Fortgeschrittene* stellt das Abbild um und legt den
  Container mit Sicherung und Rückweg neu an – ohne `--paa-root-cert-dir`, mit
  `--fabricid 1` und `--user` des Fabric-Ordners (der Nachfolger läuft nicht
  als root). Er übernimmt die Fabric beim ersten Start und schreibt die Dateien
  des Python-Servers weiter mit; „Zurück zu python-matter-server“ geht deshalb
  mit demselben Ordner. Beide dürfen nie gleichzeitig laufen – die neue Zeile
  *Welcher Matter-Server läuft?* im Reiter *Test* sagt es. Hat Docker den
  Fabric-Ordner einst als root angelegt, läuft auch der Nachfolger als root;
  `sudo chown -R loxberry:loxberry data/plugins/matter2lox.matter` behebt das.
* Reiter *Test*: Konflikte unter `haus/tuer/` und die festen Türnamen.
* Gespeichertes WLAN-Passwort und Thread-Dataset lassen sich löschen.
* Die Seite fragt den Stand eines Container-Vorgangs leise ab, statt alle 5 s
  neu zu laden; bei hängendem Docker braucht sie höchstens etwa 5 s.

**Installation**

* `websockets` kommt aus dem Plugin (`bin/vendor/`, Prüfsumme geprüft) – eine
  automatische Aktualisierung scheitert nicht mehr an einem Netzausfall.
* 64 Bit wird am Benutzerland geprüft, nicht am Kern. Auf 32 Bit bricht die
  Installation nicht mehr ab: ein Matter-Server auf einem anderen Rechner
  lässt sich anbinden.
* Kein `su` mehr als loxberry; ehrliche Meldungen, wenn der Dienst nach dem
  Update nicht startet; ein abgestürzter Dienst, der laufen sollte, startet
  nach dem Update wieder; scheitert die Upgrade-Marke, bricht das Update ab,
  statt die Einstellungen beiseitezulegen.
* Die Deinstallation löscht die Fabric nicht, solange ein Container sie
  einbindet, und lässt eine letzte Sicherung liegen.
* „Stop“ und Wächter laufen unter derselben Sperre – ein angehaltener Dienst
  bleibt angehalten.

## Neu in 0.9.34

Verbesserungen aus dem Durchgang (Verbesserungsliste
`Pruefung-Durchgang-2026-09-29/VERBESSERUNGEN_OFFEN.md`, Entscheidungen 16 und 19).
Gemessen an einer Matter-Server-Attrappe unter PHP 7.4, 8.3 und 8.5; nicht am Gerät.

* **Befehlsbremse:** Derselbe Sollwert (ein/aus, helligkeit, farbtemperatur, farbe,
  farbton, saettigung, rollo, soll_heizen, soll_kuehlen, betriebsart, luefter) geht
  höchstens einmal je Minute und Gerät hinaus; sonst `UNVERAENDERT=1`. Ein anderer
  Wert geht sofort hinaus, ein 429 gibt es nicht. umschalten, rollo_auf/_zu/_stopp,
  identify, attribut und befehl gehen immer hinaus; die Schlossbremse bleibt.
* **Nach einer Beanstandung wird nichts gespeichert:** leerer Containername oder
  leeres Abbild, ein MQTT-Präfix nur aus Schrägstrichen und Felder, die nicht als
  Text ankommen, werden beanstandet statt still ersetzt.
* Ein geleerter WLAN-Name wird jetzt gespeichert; bisher blieb der alte.
* Wartezeit 0 heißt „einreihen, nicht warten“: der Befehl geht hinaus. Bisher wurde
  er sofort wieder gelöscht.
* Geräteauswahl für MQTT: „1 2“ wird abgewiesen; bisher veröffentlichte der Dienst
  dann alle Geräte.
* Das Thread-Dataset erscheint nicht mehr im Formular (leer lassen = beibehalten).

## Neu in 0.9.33

Der Matter-Server lässt sich jetzt mit einem Knopf einrichten – so einfach wie
das Gateway bei MGiSmart. Gemessen mit einer Docker-Attrappe unter PHP 7.4,
8.3 und 8.5; nicht am Gerät.

* **Ein Knopf „Matter-Server einrichten“:** holt das Abbild, legt den Container
  mit dem Label des Plugins an und startet ihn – im Hintergrund, höchstens
  15 Minuten. Die Seite zeigt „wird eingerichtet … seit N s“ und bleibt
  bedienbar; bis 0.9.32 stand sie beim ersten Anlegen bis zu 15 Minuten. Ein
  eigener Container wird nur gestartet, ein fremder mit gleichem Namen nie
  angefasst. Auch „Abbild aktualisieren“ läuft jetzt im Hintergrund.
* **Ampel mit drei Zeilen:** Läuft der Container? Antwortet der Matter-Server?
  Ist die Brücke verbunden? Unbekannt ist grau, nie grün.
* Die Einzelschritte (starten, anhalten, neu starten, entfernen, Abbild holen)
  und die Aufrufzeile stehen zugeklappt unter „Für Fortgeschrittene“; der
  Einzelknopf „Container anlegen“ entfällt.
* **Docker kommt über das Plugin
  [Docker NG](https://github.com/timanders22/LoxBerry-Plugin-Docker-NG).** Die
  Oberfläche unterscheidet „Docker fehlt“ von „kein Zugriff auf Docker“ und
  nennt jeweils den Weg; ein Matter-Server auf einem anderen Rechner geht
  weiterhin. Das Installationsprotokoll fragt Docker mit 20 s Frist und meldet
  einen hängenden Docker-Dienst nicht mehr als „OK“.

## Neu in 0.9.32

Verbesserungen aus dem Durchgang vom 30.09.2026 (Verbesserungsliste
`Pruefung-Durchgang-2026-09-29/VERBESSERUNGEN_OFFEN.md`). Gemessen an Attrappen
für Matter-Server, Broker, Gateway und Docker unter PHP 7.4, 8.3 und 8.5; nicht
am Gerät.

* **Container-Knöpfe nur für den eigenen Container:** Starten, Anhalten, Neu
  starten, Entfernen und Aktualisieren prüfen – wie die Deinstallation –, ob es
  der Container dieses Plugins ist (Label oder Altbestand mit
  Matter-Server-Abbild). Sonst steht der Befehl zum Abtippen da, und nichts
  wird angefasst.
* **Schlossbremse:** Sperren/Entsperren über den Endpunkt – derselbe Befehl für
  dasselbe Schloss innerhalb von 60 s wird nicht erneut gesendet
  (`UNVERAENDERT=1`), ein anderer innerhalb von 10 s mit HTTP 429 abgewiesen.
  Licht, Dimmen und alle übrigen Befehle bleiben ungebremst.
* Reiter Geräte: je Gerät „zuletzt gesehen“, entfernte Gerätenummern bleiben
  sichtbar, und ein Knopf „Themen dieses Geräts abräumen“ (mit Häkchen, liest
  beim Broker nach).
* **Neu, ab Werk aus:** Türen und Schlösser zusätzlich als Haus-Themen
  `haus/tuer/<name>/offen` und `…/verriegelt` (0/1, zurückbehalten) für
  Funkwacht und Beschattungswächter. Abschalten und Deinstallation räumen sie
  ab. Die Namensregel steht in der README und in Regeln/07 des Hauses.
* Nach einer Beanstandung stehen die eingetippten Werte wieder im Formular;
  WLAN-Passwort und Thread-Dataset nie.
* „Einstellungen sichern“ warnt bei Werten, die das Zurückspielen nicht
  bestünden. Sicherungen aus 0.9.31 werden weiter angenommen.

## Neu in 0.9.31

Sammelnachzug vom 30.09.2026, sonst keine Änderung: `curl_close()` wird nur
noch unter PHP 7 aufgerufen. Ab PHP 8.0 wirkt der Aufruf nicht mehr, und
PHP 8.5 meldet ihn zur Laufzeit als veraltet. Bei eingeschalteter
Fehleranzeige konnte diese Meldung vor einer Antwort an Loxone landen. Am
LoxBerry mit PHP 7.4 ändert sich nichts.

## Neu in 0.9.30

Durchgang vom 30.09.2026 mit vier Prüfern (Code, Oberfläche, Installer, MQTT).
Gemessen an Attrappen für Matter-Server, Broker und Docker unter PHP 7.4, 8.3
und 8.5 sowie Python 3.12; nicht am Gerät. Befunde mit Datei:Zeile:
`Pruefung-Durchgang-2026-09-29/Matter2Lox_BEFUNDE_UND_VERBESSERUNGEN.md`.
Die Abschnitte zu älteren Fassungen darunter beschreiben den damaligen Stand.

**MQTT**

* **Farblampen legten alle MQTT-Werte lahm.** Hatte eine Lampe einen Farbton
  ungleich 0, brach das Abbild ab, und kein Gerätewert ging mehr hinaus. Das
  ist behoben; die Rohdurchreichung (`roh_ein`) wirkt jetzt auch.
* Zustände ohne Aussage und entfernte Geräte gehen einmal als `-` retained
  hinaus, statt alt stehen zu bleiben.
* Alle 30 Minuten geht der volle Satz hinaus; ein verlorenes Datagramm wird
  damit nachgeholt.
* Hersteller, Produkt, Bezeichnung und Firmware gehen unter `geraetN/0/`
  hinaus, wie die Themenliste es schon versprach.
* Ein Präfixwechsel sendet unter dem neuen Präfix sofort alles und räumt das
  alte ab; die Deinstallation räumt jedes je benutzte Präfix ab.
* Ist der Broker nicht zu befragen, gehen keine leeren Löschnachrichten mehr
  hinaus.

**Dienst und Endpunkt**

* Nur noch ein Dienst je Installation (Startsperre). Fehlt `soll_laufen`,
  endet der Dienst wirklich; bisher verband er sich alle 5 s neu.
* Der Endpunkt meldet `OK=0`, wenn der Dienst tot ist oder hängt (Herzschlag
  älter als das Dreifache des Takts). Der Wächter startet einen hängenden
  Dienst neu, höchstens alle 15 Minuten.
* Eine neue Adresse oder ein neuer Port des Matter-Servers greift sofort.
* Aus einer Sicherung übernommene Haken werden als Zahl gespeichert. Bisher
  hätte der Dienst eine Sicherung mit `"schloss_ein":"0"` als eingeschaltet
  gelesen und Schlossbefehle ausgeführt, während die Oberfläche „gesperrt“
  zeigte.
* Eine Sicherung mit leerem Token lässt das laufende Token in Kraft.

**Oberfläche**

* Nach jedem Knopf leitet die Seite um; F5 wiederholt nichts mehr, auch nicht
  Schloss sperren oder Container entfernen.
* Eingaben werden nicht mehr still geändert; Anführungszeichen in der SSID
  sind erlaubt. `wartezeit` ist in Formular und Sicherung auf 0–60 begrenzt.
* „Fabric sichern“ meldet einen Fehler statt ein halbes Archiv zu liefern.
* Die Einzelabruf-Spalte zeigt die volle Adresse; der Reiter Test lädt beim
  Klick.
* Die Dienstknöpfe sagen ehrlich, wenn gerade ein Update läuft.

**Installation**

* Eine Neuinstallation spielt keine alten Einstellungen (Token, WLAN-Passwort)
  mehr ein und startet nichts (neu: `preinstall.sh`, Reste nach `.alt`).
  Fabric und Gerätenummern bleiben liegen; die Warnung nennt sie.
* Die Deinstallation entfernt nur den eigenen Container: einen mit dem Label
  `de.loxberry.plugin.folder=matter2lox` (neu beim Anlegen) oder einen
  Altbestand, den das Plugin laut Einstellung selbst betreibt. Einen eigenen
  Matter-Server des Anwenders fasst sie nicht mehr an.
* Ein abgebrochenes Update bricht jetzt vor dem Abräumen ab, statt die Fabric
  zu löschen.
* Cron-Fehler landen in `cron.err`.

## Neu in 0.9.29

- **`geraetN/erreichbar` geht nicht mehr zurückbehalten (retained) hinaus.**
  Den Wert setzt der Matter-Server, wenn *seine* Verbindung zum Gerät
  abreißt — eine Aussage eines Dienstes in der Kette, keine Meldung des
  Geräts. Zurückbehalten blieb nach dem Ende des Dienstes oder des
  Matter-Servers eine `1` im Broker stehen, und nach jedem Neustart von
  Broker, Gateway oder Miniserver las Loxone „erreichbar" von einem Gerät,
  über das niemand mehr etwas wusste. Das Thema heißt weiter so und geht
  weiter bei jeder Änderung und jedem Vollbild hinaus, dazu jetzt mit jedem
  Herzschlag (Vorgabe 60 s) — Loxone hat den Wert nach einem Neustart also
  spätestens nach einem Takt wieder. Die Zustände, die das Gerät meldet
  (Schalter, Position, Schloss …), bleiben zurückbehalten.
- **Der Altwert wird einmal abgeräumt, bestätigt vom Broker.** Der Dienst
  fragt den Broker selbst (MQTT 3.1.1, Zugang aus der LoxBerry-Konfiguration),
  was unter `<praefix>/+/erreichbar` noch zurückbehalten steht, löscht genau
  das — die leere Löschung unmittelbar vor dem gültigen Wert — und liest
  danach nach. Erst wenn der Broker nichts mehr nennt, liegt der Merker
  `data/plugins/<ordner>/retain_erreichbar_geraeumt`. Lehnt der Broker die
  Anmeldung oder das Abonnement ab oder ist er nicht zu erreichen, gibt es
  keinen Merker; dann geht vor jedem Wert die Löschung mit hinaus. **Grenze:**
  die Löschung läuft über den UDP-Eingang des Gateways, der unter Last
  Datagramme verwirft — ohne Rückfrage beim Broker lässt sich nicht belegen,
  dass sie ankam.
- **Die Deinstallation leert die zurückbehaltenen Themen.** Bis 0.9.28 blieben
  Name, Knotennummer, Erreichbarkeit und alle Zustände jedes Geräts im Broker
  stehen. Jetzt fragt `uninstall` den Broker, löscht davon genau die Themen,
  die dieses Plugin je zurückbehalten gesendet hat (auch Namen aus 0.9.17 bis
  0.9.22), liest nach und sagt, was noch steht. Anderes unter demselben
  Präfix bleibt stehen. Der Schritt hat eine Frist von 60 s (danach SIGTERM,
  nach weiteren 5 s SIGKILL) und meldet einen Abbruch als Warnung.
- **Ohne LoxBerry-Wurzel geschieht nichts mehr.** `bin/dienst.sh`,
  `bin/matter_dienst.py`, `preupgrade.sh`, `postinstall.sh`, `uninstall` und
  die Oberfläche rechneten nach einer erfolglosen Suche noch „zwei oder drei
  Ebenen über mir" und nahmen einen fremden Baum ohne
  `config/system/general.json` als Wurzel; `uninstall` löschte dort die
  Sicherung mit WLAN-Passwort und Thread-Dataset und die Matter-Fabric. Die
  Oberfläche fiel zuletzt auf einen fest eingetragenen Standardort zurück.
  Jetzt gilt `$LBHOMEDIR` oder die Suche aufwärts mit `general.json`, sonst
  wird gewarnt und nichts getan.
- **Ein ausgepacktes Archiv fasst die Anlage nicht an.** Die Oberfläche nimmt
  die Pfade der Anlage nur, wenn sie dort installiert liegt oder `$LBHOMEDIR`
  und `$LBPPLUGINDIR` ausdrücklich gesetzt sind; aus einem Archiv heraus
  verweigern die Knöpfe für Dienst und Container, und `dienst.sh stop` hält
  aus einem Archiv nichts mehr an. Die Oberfläche lädt ihre Bibliothek nur
  noch aus dem eigenen Ablageort, nie aus einem Ordner darüber.
- **`kill -9` nur nach erneuter Probe.** `preupgrade.sh` und `uninstall`
  sehen vor dem harten Signal wieder argumentweise nach, ob die Nummer noch
  der eigene Dienst ist, und prüfen danach die Wirkung.
- **Alte Aufträge verfallen beim Dienststart.** Was beim Start länger als
  60 s in der Warteschlange liegt, wird verworfen und beantwortet — auch
  „Gerät entfernen", „anlernen" und „Name setzen", die sonst nicht verfallen.
- **Sicherung nach Inhalt.** `preupgrade.sh` überschreibt eine Sicherung mit
  Aktionstoken nicht mehr mit einer leeren oder beschädigten Konfiguration;
  `postinstall.sh` spielt sie auch über eine beschädigte Datei zurück (die als
  `.kaputt` liegen bleibt) und meldet eine leere Sicherung nicht mehr als
  „wiederhergestellt".
- **Fristen in der Oberfläche.** Docker-Aufrufe (30 s, Abbild holen und
  Container anlegen 15 min), der Selbsttest (30 s) und `dienst.sh` (60 s)
  laufen mit `timeout -k 5`; ein hängender Docker-Dienst hielt die Seite bis
  0.9.28 unbegrenzt an.

Gemessen in WSL, nicht am Gerät: `Pruefung-Matter2Lox-0.9.29/` (54 Fälle, 35 Rückbauten).

## Neu in 0.9.28

- **Die Kachel „MQTT" zeigt jetzt, ob dieses Plugin veröffentlicht.** Bis 0.9.27
  stand dort als großer Wert der Autostart des MQTT-Gateways von LoxBerry, und
  „MQTT ein" las sich, als sende das Plugin — auch wenn es im Reiter MQTT
  ausgeschaltet war. Der Autostart des Gateways steht jetzt klein darunter;
  fehlt der MQTT-Abschnitt in der LoxBerry-Konfiguration, heißt er dort
  „nicht feststellbar" statt „aus".
- **Nach einem Upgrade steht im Installationsprotokoll keine Erstanleitung
  mehr.** Bis 0.9.27 endete es jedes Mal mit „Container anlegen lassen oder
  die Adresse eines vorhandenen Matter-Servers eintragen", auch über einer
  eben zurückgespielten Konfiguration. Jetzt erscheint die Anleitung nur,
  wenn `matter2lox.json` danach kein Aktionstoken trägt (Erstinstallation
  oder gescheiterte Rückholung), sonst „Aktualisierung abgeschlossen,
  Einstellungen übernommen".

## Neu in 0.9.27

**Wurzel und Ordnername werden gelesen, nicht mehr aus dem Ablageort
geraten.** `bin/dienst.sh` rechnete bisher die LoxBerry-Wurzel als „drei
Ebenen über mir" und den Ordnernamen als „mein eigener Ordner" — und
überschrieb dabei ein gesetztes `$LBHOMEDIR`. Am 18.09.2026 in WSL
nachgestellt: ein `dienst.sh status` aus einem Prüfarchiv unter
`<LoxBerry-Wurzel>/pruefung/matter2lox/bin` legte in der **laufenden** Anlage
`data/plugins/bin` und `log/plugins/bin` an, und derselbe Aufruf mit `sudo`
reichte genau diese beiden Pfade an ein `chown -R` weiter; aus einem
ausgepackten Archiv heraus Pfade außerhalb jeder Anlage. Auch
`matter_dienst.py --selbsttest` legte aus dem Prüfarchiv `log/plugins/bin`
an.

Jetzt gilt in `bin/dienst.sh` und `bin/matter_dienst.py` dieselbe Reihenfolge:
die Wurzel kommt aus `$LBHOMEDIR`, sonst aus einer Suche aufwärts nach einem
Verzeichnis mit `config/plugins`, `data/plugins` **und**
`config/system/general.json`, erst zuletzt aus dem Ablageort; der
Ordnername aus `$LBPPLUGINDIR`, sonst aus dem Ablageort. Liegt das Skript
danach nicht unter `<LoxBerry-Wurzel>/bin/plugins/<ordner>`, startet es
nichts, legt nichts an und fasst als root nichts an — `status` gibt weiter
Auskunft. Ordner werden erst beim Start angelegt, nicht mehr bei jedem
Aufruf; ein `status` in der Aktualisierungslücke legt den eben gelöschten
Datenordner nicht mehr wieder an. Liegt die Wurzel hinter einem Verweis,
werden beide Seiten physisch verglichen.

**Die Marke „Aktualisierung läuft" hat 300 s Vorlauf.** Bisher galt eine
Marke „aus der Zukunft" nicht — schon eine Sekunde reichte. Die Uhr kann
nach dem Setzen aber ein Stück zurückspringen (in WSL gemessen bis 0,64 s).
Jetzt gilt eine Marke, die höchstens 300 s voraus ist, in `bin/dienst.sh`
wie im Reiter *Test*; weiter voraus gilt sie weiterhin nicht.

Am Gerät ist das **nicht** nachgemessen. Der Prüfstand
(`Pruefung-Matter2Lox-0.9.27/messe_h1.sh`, 38 Fälle) misst in WSL mit
Attrappen für `id`, `su` und `chown`; Gegenproben: installierte Lage mit
und ohne `$LBHOMEDIR`, Aufruf aus `/`, Wurzel hinter einem Verweis.

## Neu in 0.9.26

**Während einer Aktualisierung startet der Dienst nicht mehr.** Beim Upgrade
löscht der LoxBerry-Installer `config/plugins/matter2lox/` und
`data/plugins/matter2lox/` vollständig und baut danach in `postinstall.sh`
die virtuelle Python-Umgebung neu auf — zwischen beidem liegen mehrere
Minuten. Bisher war in dieser Lücke offen, was der minütliche Wächter nicht
konnte: Am 18.09.2026 in WSL gemessen, startete der Knopf *Dienst starten* im
Reiter Einstellungen den Dienst **mitten in der Installation**, und weil
`start` den Sollmerker neu anlegt, hielt ihn der Wächter danach am Leben.

`preupgrade.sh` legt jetzt als Erstes die Marke
`data/plugins/matter2lox.upgrade_laeuft` mit der Unixzeit **neben** den
Datenordner. Solange sie gilt, startet kein Weg den Dienst — weder der
Wächter noch der Knopf noch `postinstall.sh` selbst. Nur eine Marke, die
höchstens eine Stunde alt ist, zählt; eine ältere, eine aus der Zukunft und
eine unlesbare gelten nicht, damit eine abgebrochene Installation den Dienst
nicht für immer stilllegt. Lässt sich die Uhr nicht lesen, gilt die Marke —
ein Schutz fällt geschlossen aus. `postinstall.sh` entfernt sie **nach** dem
Dienststart, `postupgrade.sh` noch einmal als Fangnetz, `uninstall` räumt sie
weg. Der Reiter *Test* zeigt sie an.

Die Oberfläche wird dabei **nicht** gesperrt. Gemessen wurde, was in der
Lücke verlorengeht: nichts. Die Selbstheilung holt die Konfiguration aus der
Zweitschrift zurück, das Aktionstoken bleibt dasselbe, und die Zweitschrift
wird dabei nicht angefasst (byteweise gleich vor und nach dem Aufruf). Wer
in dieser Zeit *Dienst starten* drückt, bekommt eine Meldung statt eines
halb installierten Dienstes.

**Ein Dienst ohne PID-Datei wird wiedergefunden.** `purge_installation`
löscht mit dem Datenordner auch `dienst.pid`. Ein Dienst, der das überlebt
hat, war für die Oberfläche unsichtbar: `dienst.sh start` stellte einen
**zweiten** daneben (gemessen: 2 Prozesse), und `dienst.sh stop` meldete
„läuft nicht". Beide suchen jetzt argumentweise über `/proc` nach eigenen
Diensten — `start` übernimmt die gefundene Nummer zurück in die PID-Datei,
`stop` beendet alle und sieht die Wirkung nach.

**Prozesse werden vor jedem Signal genauer geprüft.** `preupgrade.sh` und
`uninstall/uninstall` verglichen bisher nur das erste Argument mit dem
Dienstpfad. Gemessen am 18.09.2026: ein fremdes `tail -f
…/matter_dienst.py` wurde dadurch beendet. Jetzt muss zusätzlich das nullte
Argument ein Python sein und der Prozess dem Dienstbenutzer gehören —
dieselbe Probe, die `bin/dienst.sh` schon führte. Auch die Oberfläche
entschied in `mt_dienst_pid()` über eine Teilzeichenkette der ganzen
Befehlszeile und meldete denselben fremden Prozess als laufenden Dienst;
auch dort wird jetzt argumentweise verglichen.

## Neu in 0.9.23

**Die Retain-Liste traf die Themen nicht.** Seit 0.9.17 gehen Zustände
zurückbehalten (retained) an den Broker, damit Loxone nach einem Neustart des
Miniservers, des Gateways oder des Brokers sofort wieder den Stand hat. Die
Liste dafür stand im Dienst — und war gegen eine **frühere Namensgebung**
geschrieben: `rauch` statt `rauch_alarm`, `verschlossen` statt `schloss`,
`ventil` statt `ventil_zustand`, `programm` statt `waschen_modus`.

Am 15.09.2026 am Gerät nachgemessen und gegen `matter_cluster.json`
ausgezählt: **19 der 23 Einträge kamen als Thema überhaupt nicht vor**, und
von 87 Themen gingen **83 flüchtig** hinaus. Zurückbehalten wurden nur
`schalter`, `kontakt`, `bewegung` und `betriebsart`. Nach einem Neustart des
Brokers fehlten Loxone damit Schlosszustand, Behangposition, Rauch- und
CO-Alarm, Wallbox-Zustand, Ventilstellung und die Kennung jedes Geräts —
genau der Mangel, für den es Retain gibt.

Jetzt sind es **64 zurückbehaltene und 23 flüchtige Themen**. Flüchtig
bleiben die Messwerte mit Zeitbezug (`temperatur`, `feuchte`, `luftdruck`,
`helligkeit_lux`, `leistung`, `spannung`, `strom`, `co2`, `pm25`, `voc`,
`ist_temperatur`, `heizanforderung`, `ww_heizanforderung`), die Restzeiten
und Dauern (`betrieb_restzeit`, `rvc_restzeit`, `evse_dauer`, `evse_energie`,
`ventil_dauer`, `ventil_rest`) und die vier Tastenereignisse (`taste`,
`taste_position`, `taste_zeit`, `taste_zaehler`) — ein zurückbehaltener
Tastendruck löste nach jedem Neustart erneut aus. Das Lebenszeichen war und
bleibt nie zurückbehalten.

**Damit das nicht wieder unbemerkt auseinanderläuft:**

- Die Themen-Tabelle im Reiter *MQTT* hat eine **Spalte „Zurückbehalten"**.
  Bis 0.9.22 kam das Wort in der Oberfläche überhaupt nicht vor, obwohl der
  Hausstandard es je Thema verlangt. Die Spalte liest die Liste **aus dem
  Dienst** — eine zweite Liste in PHP wäre eine zweite Wahrheit.
- Neue Prüfzeile im Reiter *Test*: **„Trifft die Retain-Liste die Themen, die
  es gibt?"** Sie nennt jeden Eintrag, der als Thema nie vorkommt. Genau daran
  wäre der Fehler drei Fassungen früher aufgefallen.

**Weiter berichtigt:**

- **Der Reiter *Einstellungen* zeigte den alten Ort der Matter-Fabric.** Die
  Zeile *Datenordner (Fabric und Zertifikate)* nannte
  `data/plugins/<ordner>/matter` — den Ort, den der LoxBerry-Installer bei
  **jedem** Update abräumt — und stellte die Größe des **neuen** Ortes
  daneben. Falscher Pfad mit richtiger Größe: wer danach sicherte, sicherte
  nichts. Die Aufrufzeile des Containers und die Prüfzeile *„Liegt die
  Matter-Fabric an der richtigen Stelle?"* waren immer richtig.
- **`thread_br` fehlte in den Vorgaben des Dienstes.** Der Schlüssel kam in
  0.9.18 in die Oberfläche und wurde nie nachgezogen; die eigene Prüfzeile
  *„Führen Oberfläche und Dienst dieselben Vorgabewerte?"* stand deshalb auf
  **jeder** Installation rot. Der Dienst benutzt den Wert nicht — er bekommt
  das Dataset fertig aus der Konfiguration —, aber beide Seiten führen
  dieselben Vorgaben, sonst misst die Zeile nichts.
- **Zeilenenden.** `plugin.cfg`, `release.cfg`, `prerelease.cfg` und
  `webfrontend/htmlauth/index.php` trugen CRLF; der ganze Ordner steht jetzt
  auf LF. Das ist mehr als Kosmetik: am Gerät gemessen, wandelt der
  LoxBerry-Installer zwar die PHP-Datei selbst um, aber **`file -b` nennt
  eine `.ini` „Generic INItialization configuration"** — ohne das Wort
  *text*. Der Installer zählte 21 von 28 Dateien als Text und ließ die
  Sprachdateien aus; sie lagen am Gerät weiter mit CRLF. Für sie ist das
  Packen die einzige Stelle, an der sich das richten lässt.
- Zwei Tore in `postinstall.sh` schwiegen im Fehlerfall; sie melden jetzt,
  woran es lag. Und die Kommentarzeile in `cron/cron.01min` enthielt den
  Platzhalter selbst — der Installer ersetzte ihn mit, und am Gerät stand
  danach ein Satz, der sich nicht mehr lesen ließ.

## Neu in 0.9.22

- **Die Fassungsauskunft war auf einer Installation leer.** `mt_fassung()`
  kannte nur Dateien — und `plugin.cfg` wird nirgendwohin installiert:
  `plugininstall.pl` liest sie im Auspackordner und löscht sie danach
  (`:450`). Im Arbeitsordner fiel das nie auf, weil dort der Archivfall der
  Kandidatenliste immer trifft. Jetzt wird zuerst `LBSystem::pluginversion()`
  gefragt (`loxberry_system.php:403`, liest die `plugindatabase.json`); die
  Dateikandidaten bleiben darunter für den Auspackordner stehen. Getragen
  wird die Nummer von der Sicherungsdatei, die das Plugin ausgibt.
  *Am Gerät nachgemessen (15.09.2026): `mt_fassung()` gibt dort `0.9.22`
  zurück, und in `data/system/install/<ordner>/` liegt tatsächlich keine
  `plugin.cfg`.*

## Neu in 0.9.21

- **Nur Schreibweise.** Die Sprachdateien führten für sichtbare Zeichen
  noch HTML-Entitäten (`&mdash;`, `&auml;`, `&bdquo;`); jetzt stehen dort die
  Zeichen selbst — in dieser Fassung **2** Stück. Das ist der Hausbeschluss
  vom 14.08.2026: mit direkten Zeichen darf `htmlspecialchars` folgenlos
  zweimal laufen, und die Doppelmaskierung fällt als Fehlerklasse weg.
  `&nbsp;` und `&shy;` bleiben Entität (unsichtbares Zeichen im Quelltext ist
  eine Wartungsfalle), ebenso die bedeutungstragenden `&amp;`, `&lt;`, `&gt;`,
  `&quot;` und `&apos;`. **Am Verhalten ändert sich nichts.**

## Neu in 0.9.20

- **Der Reiter Test sagt jetzt, ob die MQTT-Veröffentlichung dieses Plugins
  eingeschaltet ist.** Bis 0.9.19 stand dort nur der Zustand des MQTT-Gateways
  von LoxBerry — das ist eine Aussage über den LoxBerry, nicht über dieses
  Plugin. Wer die Veröffentlichung ausgeschaltet hatte, sah trotzdem einen
  grünen Haken und konnte am Reiter nicht erkennen, dass nichts an den Broker
  geht. Die neue Zeile steht vor der Gateway-Zeile und ist **grau**, wenn
  ausgeschaltet — das ist eine Entscheidung, kein Fehler. Anlass: derselbe
  Befund an BatterieBMS 0.9.17, dort am Gerät gemessen (`Regeln/04`).

Ein Wort in der erzeugten Loxone-Vorlage: „muessen" heißt jetzt „müssen".
Sichtbar war es in Loxone Config als Anzeigename.

### Der Dienst konnte sein Protokoll verlieren, ohne dass es auffiel

`log/plugins` liegt auf einer Ramdisk (`/dev/zram0`). Wird sie geleert — beim
Neustart, durch LoxBerrys `log_maint`, oder von Hand —, ist die Datei fort. Ein
`RotatingFileHandler`, der sie beim Start **einmal** geöffnet hat, schreibt
danach bis zum nächsten Neustart in einen gelöschten Inode: keine
Fehlermeldung, keine Datei, kein Hinweis. Auch die Rotation greift dann nicht
mehr.

Diese Fassung benutzt deshalb `WachsameRotation` in `bin/matter_dienst.py` — einen
umlaufenden Handler, der vor jeder Zeile Gerätenummer und Inode vergleicht und
nötigenfalls neu öffnet. Die Standardbibliothek hat für den einen Fall den
`WatchedFileHandler` und für den anderen den `RotatingFileHandler`, aber
nichts, was beides kann; deshalb die eigene Klasse.

Auf dem LoxBerry geeicht, vier Prüfungen und in beide Richtungen: schreiben,
nach dem Löschen weiterschreiben, Umlauf bei Überlänge, nach dem Umlauf erneut
löschen. Mit dem alten Handler ist die Zeile nach dem Löschen verloren und
bleibt es, mit dem neuen steht sie in der wieder angelegten Datei. Auf einem
Windows-Arbeitsplatz lässt sich das nicht messen — dort kann eine offene Datei
gar nicht gelöscht werden.

Aufgefallen ist die Bauart am Heimkino-Plugin, dessen Dienst sieben Stunden
ohne Protokolldatei lief, und am laufenden Gerät belegt: der
Midea2Lox-Dienst hielt `midea2lox.log (deleted)` offen, während unter
demselben Namen längst eine neue Datei fortgeschrieben wurde — von außen sah
das Plugin gesund aus. Elf Linien tragen dieselbe Bauart; alle elf sind am
06.09.2026 nachgezogen worden.


## Neu in 0.9.19

**Eine Prüfzeile im Reiter *Test*: „Antwortet der Border-Router?"** Sie fragt
dieselbe Adresse ab wie der Knopf im Reiter *Geräte anlernen* — und
**speichert nichts**. Das ist ihr ganzer Zweck: der Vorbehalt aus 0.9.18 („an
einem laufenden Border-Router hat den Abruf niemand gemessen") lässt sich
damit ausräumen, ohne dass ein Prüflauf die hinterlegten Netzdaten anfasst.

Drei Ausgänge, und der Strich ist einer davon:

| Lage | Zeile |
|---|---|
| keine Adresse eingetragen | Strich — die Zeile trifft nicht zu; das Dataset lässt sich auch von Hand eintragen |
| Dataset geliefert | Häkchen, mit der Länge und dem Hinweis, ob es zum gespeicherten passt, davon abweicht oder ob noch keines gespeichert ist |
| Adresse steht da, Abruf trägt nicht | Kreuz, mit der Meldung, woran es lag — abgewiesene Adresse, keine Antwort, HTTP-Code, kein Dataset |

Ein abweichendes Dataset ist ausdrücklich **kein** Kreuz: es heißt, dass am
Border-Router ein neues Thread-Netz angelegt wurde. Ob man es übernehmen will,
entscheidet der Bediener mit dem Knopf, nicht die Prüfzeile.

Das Dataset selbst erscheint **weder im Antworttext noch im
Zwischenspeicher** — es ist ein Netzschlüssel, und die Zeile merkt sich nur
seine Länge und ob es zum gespeicherten passt. Zwischengespeichert wird wie
bei den beiden anderen Netzzeilen (120 Sekunden, Schlüssel ist die Adresse),
und wie sie läuft sie nur, wenn der Reiter *Test* der offene ist.

## Neu in 0.9.18

- **Das Thread-Dataset lässt sich beim Border-Router abholen.** Im Reiter
  *Geräte anlernen* steht neben dem Feld ein Knopf: `mt_thread_dataset_holen()`
  fragt `GET /node/dataset/active` (Port 8081, `Accept: text/plain`) und legt
  die Hexkette in das vorhandene Feld. Bis 0.9.17 war sie abzutippen — sie ist
  über hundert Zeichen lang, und ein Tippfehler darin führt zu einem
  Anlernvorgang, der ohne erkennbaren Grund nicht durchläuft. Neuer
  Konfigschlüssel `thread_br` für die Adresse. **Übergeben** wird das Dataset
  an den Matter-Server weiter nur auf Knopfdruck; der Abruf schaltet nichts
  ein.
- Es antwortet nur ein **selbst betriebener** OpenThread-Border-Router (das
  Home-Assistant-Add-on oder `ot-br-posix` auf einem Pi mit 802.15.4-Funk).
  Apple, Google und Amazon sind zwar Border-Router, bieten diese Schnittstelle
  aber nicht an; mit ihnen bleibt das Feld von Hand zu füllen, und ihr
  Thread-Netz ist für einen eigenen `python-matter-server` ohnehin nicht
  nutzbar.

## Neu in 0.9.17

**Die Matter-Fabric überlebte kein Plugin-Update.** Der Container bekam
`data/plugins/matter2lox/matter` als `/data` eingehängt — und genau diesen
Baum räumt der LoxBerry-Installer bei jedem Upgrade vollständig ab. Am
`plugininstall.pl` nachgemessen (Zweig `master`, 03.09.2026): der
Upgrade-Zweig ruft in Zeile 886 `purge_installation`, und die löscht in Zeile
1631 `data/plugins/<ordner>/` ohne jede Bedingung — anders als den Log-Ordner,
der an `"all"` hängt und ein Upgrade übersteht. `preupgrade.sh` sicherte davon
nichts. Weil `AUTOMATIC_UPDATES` an ist, wäre das ohne Zutun des Anwenders
passiert: **jedes angelernte Gerät hätte nach jedem Update neu angelernt
werden müssen.** Drei Texte im Plugin behaupteten dabei das Gegenteil, unter
anderem der Warnkasten „Der Datenordner wird nie mitgelöscht".

Fabric und Zertifikate liegen jetzt **neben** dem Datenordner
(`data/plugins/matter2lox.matter`). Was neben dem Ordner liegt, überlebt —
dieselbe Bauart hat die Zweitschrift der Konfiguration seit jeher.
`preupgrade.sh` zieht einen vorhandenen Bestand einmalig um.

> **Nach dem Update auf 0.9.17 einmal Hand anlegen:** Der laufende Container
> zeigt noch auf den alten Pfad. Im Reiter *Einstellungen* einmal
> *Container entfernen* und dann *Container anlegen* drücken. Die angelernten
> Geräte bleiben dabei erhalten — die Fabric ist ja umgezogen, nicht gelöscht.
> Der Reiter *Test* sagt in der Zeile „Liegt die Matter-Fabric an der
> richtigen Stelle?", ob das noch aussteht.

**Dieselbe Falle traf die Gerätenummern.** `nummern.json` lag im selben
gelöschten Baum. Nach jedem Update entstanden die Nummern neu aus der
sortierten Knotenliste — und war zwischenzeitlich ein Gerät aus der Fabric
gefallen, zeigten `MATTER_3_…`, `geraet3/…` und `&geraet=3` danach still auf
ein anderes Gerät. Genau der Fehler, den 0.9.10 behoben hat, kehrte bei jedem
Update zurück. Auch diese Datei liegt jetzt neben dem Ordner.

**Eine unvollständige Sicherungsdatei setzte alles zurück.** Beim
Zurückspielen wurden nur *unbekannte* Schlüssel beanstandet; ein *fehlender*
wurde lautlos durch die Werkseinstellung ersetzt. Eine Datei mit einem
einzigen bekannten Schlüssel wurde angenommen („1 Wert übernommen") und
räumte dabei Aktionstoken, WLAN-Passwort, Thread-Dataset und beide Freigaben
ab. Beim nächsten Seitenaufruf wurde der Werkszustand dann auch noch über die
Zweitschrift geschrieben. Jetzt gilt die eigene Regel auch hier: **eine halb
gültige Datei ändert gar nichts.**

**Beim Zurückspielen wurde kein einziger Wert geprüft.** Nur die Schlüssel.
Ein Feld statt einer Zeichenkette im `aktionstoken` machte aus dem Vergleich
im Endpunkt die Zeichenkette `Array` — der Endpunkt war damit mit
`?token=Array` bedienbar, samt allen schaltenden Befehlen. Eine Zeichenkette
statt einer Zahl im `server_port` ließ den Dienst bei jedem Start mit
`ValueError` sterben, und der minütliche Wächter startete ihn endlos neu.
Jetzt läuft jeder Wert durch dieselbe Prüfung wie im Formular.

**Der unangemeldete Endpunkt legte Dateien an, bevor das Token geprüft war.**
Gemessen: ein Aufruf ohne Token hinterließ bei beschädigter Konfiguration drei
neue Dateien und schrieb die Konfiguration aus der Zweitschrift zurück. Die
Lesefunktion hat jetzt einen Schalter; der Endpunkt ruft sie nur lesend auf.

**Die Rohdurchreichung ließ sich nicht einschalten.** Ihr Haken steht im
Reiter *MQTT*, gelesen wurde er im Handler des Reiters *Einstellungen* — der
ihn nie mitgeschickt bekommt. Folge: jedes Speichern der Einstellungen
schaltete sie ab, und der Haken selbst tat nichts.

**Zustände gehen jetzt retained hinaus.** Bis 0.9.16 wurde gar nichts
retained veröffentlicht: nach einem Neustart des Brokers, des Gateways oder
des Miniservers war ein Fensterkontakt, der sich zwei Tage nicht bewegt, zwei
Tage lang unbekannt. Zustände (Schalter, Kontakt, Schloss, Erreichbarkeit)
sind jetzt retained, Messwerte mit Zeitbezug nicht, und das Lebenszeichen
bleibt es nie — retained zeigte es immer „lebt".

Dazu, kürzer:

* Der Dienst wird nach einem Update wieder gestartet, wenn er vorher lief;
  `preupgrade.sh` hält ihn sauber an (erst der Sollmerker, dann der Prozess) —
  bis 0.9.16 startete ihn der Wächter mitten ins Update hinein, und danach
  lief er gar nicht wieder an.
* `?selftest=1&token=…` am Endpunkt, mit den drei festgelegten Antworten.
* Vier Pflichtzeilen im Reiter *Test*: Konfigurationslage, Formularmerkmal,
  Themenliste gegen Sendecode, Eindeutigkeit der Suchmuster. Dazu die Zeile
  zur Fabric.
* Die Selbstprüfung läuft nur noch, wenn der Reiter *Test* der offene ist.
  Bis 0.9.16 liefen ihre Netzabrufe bei **jedem** Seitenaufruf.
* Der Merker „zuletzt gesendet" wird erst nach dem Senden fortgeschrieben und
  nur für das, was wirklich hinausging.
* Ein Verbindungsabriss bleibt nicht mehr stumm: der Lauschauftrag wird
  ausgewertet. Ein Fehler im eigenen Code wird nicht mehr als
  Verbindungsstörung etikettiert.
* Die Warteschlange trägt einen Zeitstempel; ein Stellbefehl verfällt nach
  fünf Minuten, statt Tage später überraschend zu wirken. Ihre Dateien
  bekommen `0600` — sie tragen WLAN-Passwort und Anlerncode.
* Die Wartezeit wird nicht mehr still auf 20 s gekappt; das Anlernen darf
  seine zwei Minuten haben, wie Hilfe und Knopftext es sagen.
* Prozesserkennung argumentweise statt als Teilzeichenkette.
* Der Farbton kommt zusätzlich in Grad (`farbton_grad`), passend zum
  schreibenden Befehl — wie schon die Farbtemperatur in Kelvin.
* Die Knopffarben stimmen wieder mit der Legende überein; „Log leeren" räumt
  auch die rotierte Hälfte.

## Neu in 0.9.16

Der Abo-Satz im Reiter *MQTT* und im Reiter *Einbindung in Loxone* greift der
Gateway-Fassung nicht mehr vor: unter V2 steht dort, dass nichts einzutragen
ist. Dazu der Abstieg auf den Benutzer `loxberry` in `bin/dienst.sh`.
(0.9.17 hat die Ortsangabe nachgetragen, die dabei im Fall „Fassung nicht
feststellbar" verlorengegangen war.)

## Neu in 0.9.15

`clearstatcache()` vor der Log-Kappung. In einem langlebigen Prozess hält PHP
die Antwort von `stat()` zwischen, und die Kappung öffnet dann nie. Folgen
hatte das hier nicht — die PHP-Aufrufer dieses Plugins sind alle kurzlebig,
und der Dauerläufer ist Python und rotiert selbst.

## Neu in 0.9.14

Ein Wachposten gegen fremde Formulare: jedes der Formulare trägt ein Merkmal,
das aus einem Merkwort abgeleitet wird, und eine zentrale Prüfung steht vor
allen Handlern. Ohne sie genügte ein einziger fremder POST im Browser eines
angemeldeten Bedieners, um das Aktionstoken neu zu würfeln — danach
beantwortet der Endpunkt jeden virtuellen Eingang mit 403, und ein virtueller
Eingang wertet die Antwort nicht aus. Der Ausfall bliebe still.

## Neu in 0.9.13

Die Handler der Sicherungsknöpfe stehen vor `LBWeb::lbheader()`. Dahinter ist
der Seitenkopf geschrieben, `header()` kommt zu spät, und der Knopf lieferte
eine HTML-Seite mit angehängtem JSON statt einer Datei.

## Neu in 0.9.12

Die Knöpfe *Einstellungen sichern* und *Einstellungen zurückspielen*. Zweck
ist der Umzug auf einen zweiten LoxBerry; die Datei trägt deshalb das
Aktionstoken und alle Zugangsdaten, und der Hinweis am Knopf sagt das.

## Neu in 0.9.11

**Eine Korrektur, und sie betrifft die Anleitung, nicht den Code.**

In 0.9.10 trug die Baustein-Liste im Reiter *Einbindung in Loxone* noch das
alte Suchmuster — `\iALTER=\i\v` statt `\i;ALTER=\i\v`, und ebenso bei
`1_SCHALTER` und `1_HELLIGKEIT`. Die erzeugte XML-Vorlage war seit 0.9.10
richtig; die Tabelle daneben, die man **von Hand** in Loxone Config nachbaut,
war es nicht. Zwei Anleitungen desselben Plugins, die sich widersprachen — und
wer der Tabelle folgte, baute genau die Verwechslung ein, gegen die die Vorlage
absichert: `1_TEMPERATUR=` steckt wörtlich in `11_TEMPERATUR=`, und Loxone
nimmt den ersten Treffer.

Ursache war eine Suche über den halben Ordner: Die Korrektur in 0.9.10 hatte
nur `webfrontend/` durchsucht, das Muster steht aber auch in den Sprachdateien.

**Berichtigt und zusammengeführt.** Die fünf Texte sind jetzt
Formatzeichenketten, und die Baustein-Liste füllt sie aus derselben Funktion,
aus der auch die XML-Vorlage ihr Muster holt. Das Muster steht damit an genau
einer Stelle im Plugin; eine Suche über den ganzen Ordner findet es nirgends
mehr wörtlich.

> **Wer 0.9.10 von Hand nachgebaut hat, prüft die fünf Befehlserkennungen der
> virtuellen Eingänge.** Vor jedem Namen gehört ein Semikolon. Wer die Vorlage
> importiert hat, ist nicht betroffen — dort war sie schon richtig.

## Neu in 0.9.10

Aus einer Durchsicht Zeile für Zeile am 17.08.2026. Fünf der sechs Punkte
erzeugten still falsche Werte oder Datenverlust — nichts davon hat sich je
gemeldet.

**Die Spannung war der Strom.** In der Cluster-Tabelle stand
`ElectricalPowerMeasurement` (0x0090) mit der Spannung auf Attribut 5 und dem
Strom auf 6. Attribut 5 ist aber `ActiveCurrent` und 6 `ReactiveCurrent`; die
Spannung ist Attribut 4. Eine Steckdose an 230 V mit 0,43 A hat als „Spannung"
den Wert **0,4** veröffentlicht, und der Strom fehlte meist ganz, weil der
Blindstrom selten vorhanden ist. Gemessen mit der echten Übersetzungsfunktion:
alt `spannung 0.435`, neu `spannung 230.1, strom 0.435, leistung 100.05`.
Nachgeprüft an den zap-templates von `project-chip/connectedhomeip`.
**Wer diesen Cluster benutzt, muss die Loxone-Vorlage neu einlesen.**

**Die Gerätenummer verschob sich.** Sie entstand aus dem Platz in der
sortierten Knotenliste. Fiel ein Gerät aus der Fabric, rückte jedes
nachfolgende um eins vor — und `MATTER_3_…`, `geraet3/…` und `&geraet=3`
zeigten danach auf ein anderes Gerät. Die Zuordnung steht jetzt in
`data/plugins/matter2lox.nummern.json` — seit 0.9.17 **neben** dem
Datenordner, weil der Installer den Ordner bei jedem Upgrade abräumt (bis
0.9.16 lag sie darin und ging bei jedem Update verloren). Sie wird nie
verändert und auch nach dem Entfernen eines Geräts nicht neu vergeben. Bestehende Anlagen behalten ihre
Nummern: beim ersten Lauf entsteht die Datei genau so, wie die Zählung bisher
ausfiel. Dazu ist jedes Gerät jetzt auch über `&knoten=<Knotennummer>`
erreichbar — die vergibt der Matter-Server, sie hängt an keiner Zählung des
Plugins.

**Das Suchmuster traf die falsche Stelle.** Loxone sucht die Zeichenkette
wörtlich und nimmt den ersten Treffer; `1_TEMPERATUR=` steckt in
`11_TEMPERATUR=`. Bei einer Bridge mit beiden Endpunkten las der Eingang für
Endpunkt 1 den Wert von 11 — ohne Fehlermeldung. Nachgestellt und gemessen:
`MATTER_1_1_TEMPERATUR` lieferte 22 statt 21. Das Muster trägt jetzt das
Semikolon (`\i;1_TEMPERATUR=\i\v`). **Auch dafür muss die Vorlage neu
eingelesen werden**; bestehende Eingänge laufen unverändert weiter, nur eben
mit dem alten Muster.

**Eine beschädigte Konfiguration vernichtete die Sicherung.** War
`matter2lox.json` vorhanden, aber kein gültiges JSON, fiel alles auf die
Werkseinstellung zurück; das leere Aktionstoken löste die Erzeugung eines
neuen aus, und das Speichern schrieb die Werkseinstellung auch über die
Zweitschrift. In einem Zug fort waren: Token (womit jede Loxone-Adresse
ungültig wurde), Steuerungsfreigabe, MQTT-Präfix, WLAN-Passwort und
Thread-Dataset. Jetzt bleibt die beschädigte Datei einmalig als `.kaputt`
liegen, die Zweitschrift wird gelesen und die Konfiguration daraus
wiederhergestellt, und die Sicherung wird nur noch überschrieben, wenn wirklich
eine Konfiguration mit Token gespeichert wird.

**`abruf` hat nichts abgerufen.** Der Befehl gab „Sofortabruf eingeplant"
zurück und schickte dem Matter-Server nichts; das Abbild wurde nur aus dem
Speicher neu geschrieben — war der leer, entstand ein leeres Abbild, also genau
in der Lage, für die der Befehl gedacht ist. Jetzt: ohne Geräteangabe
`get_nodes`, mit `&geraet=` oder `&knoten=` ein `interview_node` für diesen
einen Knoten. Gemeldet wird, was geschah, nicht was geplant war.

**Und der Dienst sendet nicht mehr bei jeder Regung alles.** Bis 0.9.9 löste
jedes einzelne `attribute_updated` zwei Dateischreibvorgänge und das
vollständige Neusenden aller Themen aller Geräte aus; ein bewegter Dimmer
erzeugte damit hunderte Telegramme je Sekunde. Neu:

* **Sendetakt** (Vorgabe 2 s): Änderungen werden gesammelt und dann in einem
  Zug gesendet — und nur die, die sich wirklich geändert haben. `0` stellt das
  alte Verhalten wieder her.
* **Herzschlag** (Vorgabe 60 s): `matter/online` und `matter/ts` kommen auch
  dann, wenn sich nichts geändert hat — und während einer Störung mit `ok=0`.
  Ohne dieses Lebenszeichen sieht ein toter Dienst in Loxone genauso aus wie
  ein ruhiges Haus, weil die zuletzt gesendeten Werte einfach stehen bleiben.
* `matter/geraetN/knoten` nennt die Knotennummer.
* Die `cache.json` entfällt. Sie wurde bei jedem Ereignis geschrieben und von
  niemandem gelesen; eine vorhandene wird beim Start weggeräumt.
* Der Ereignispfad liest keine Dateien mehr. Bisher wurden je Ereignis die
  Plugin-Konfiguration und die `general.json` des LoxBerry neu eingelesen.

**Die Oberfläche prüft sich jetzt selbst.** Vier Stellen in `index.php` müssen
dieselben sechs Reiternamen führen: die Positivliste, die Reiterleiste, die
`id` der Flächen und die Verweise. Fehlt ein Name in der Positivliste, ist der
Reiter anklickbar, aber nach jedem Absenden springt die Seite zurück auf
Einstellungen. Bisher stand darüber nur ein Kommentar, der das zusicherte — ein
Kommentar ist kein Beleg. Ebenso wird jetzt nachgesehen, ob `mt_vorgaben()` und
`VORGABEN` in `bin/matter_dienst.py` dieselben Schlüssel führen; auch das
verlangte die Datei bisher nur im Kommentar. Dazu zwei Zeilen zum Betrieb: ob
der Dienst noch **lebt** (der Herzschlag hinterlegt seinen Zeitstempel, eine
Prozessnummer allein sagt nichts) und welche Schemafassung der Matter-Server
spricht.

Die Reiterleiste steht dafür wieder ausgeschrieben statt als Schleife.
`hausstandard_pruefen.py` sucht die Reiter wörtlich im Quelltext und konnte sie
bis 0.9.9 **gar nicht messen** — es meldete „nicht gemessen", was leicht wie
„in Ordnung" aussieht. Jetzt misst es sie, und die Übereinstimmung prüft
zusätzlich der Reiter *Test* nach.

**„Keine Geräte" ist kein Fehler mehr, solange nie verbunden wurde.** Die Zeile
stand bisher auch auf einer frisch installierten Anlage auf Rot, an der noch
gar nichts angelernt sein kann. Ein Kreuz, das nichts bedeutet, ist schlimmer
als keine Prüfung — man sucht dann dort.

**Die Oberfläche wartet nicht mehr bei jedem Aufruf auf den Matter-Server.**
Der Verbindungsversuch der Selbstprüfung lief bei *jedem* Seitenaufruf, mit
drei Sekunden Zeitüberlauf — auch wenn nur das Protokoll gefragt war. Das
Ergebnis wird jetzt 30 Sekunden zwischengespeichert, sein Alter steht dabei,
und nach jedem Eingriff an Dienst oder Container wird es verworfen.

**Der Wurzelordner wird geprüft, bevor er gilt.** Die Ableitung `zwei Ebenen
über bin/plugins/<ordner>` stimmt installiert, aber nicht im entpackten Archiv;
der Rückfall darunter griff praktisch nie. Gemessen wurde dort ein Pluginname
`bin` und Ordner an einer Stelle, an der kein LoxBerry liegt — der Dienst hätte
in fremde Verzeichnisse geschrieben und trotzdem Erfolg gemeldet. Jetzt muss
die abgeleitete Wurzel wirklich ein `config/plugins` und ein `webfrontend`
enthalten, sonst greifen `LBHOMEDIR` und die Suche; der Selbsttest sagt es
deutlich, wenn nichts passt.

**Szenentaster — und warum sie vorher nicht gehen konnten.** Ein Tastendruck
kommt bei Matter **ausschließlich als Ereignis** (`node_event`); ein Attribut,
das man abfragen könnte, gibt es nicht. `_ereignis()` hat `node_event` bis 0.9.9
stillschweigend verworfen — damit war jeder Szenentaster für dieses Plugin
unerreichbar, ganz gleich was in der Cluster-Tabelle stand. Jetzt merkt sich der
Dienst je Endpunkt das letzte Ereignis und veröffentlicht vier Themen:

| Thema | Bedeutung |
|---|---|
| `taste` | 0 eingerastet, 1 gedrückt, 2 lang gedrückt, 3 kurz losgelassen, 4 lang losgelassen, 5 Mehrfachdruck läuft, 6 Mehrfachdruck fertig |
| `taste_zaehler` | zählt jedes Ereignis hoch |
| `taste_position` | Stellung, auf die sich das Ereignis bezieht — leer, wenn das Gerät keine mitschickt |
| `taste_zeit` | Unix-Zeit |

**Auf `taste_zaehler` triggert man in Loxone**, nicht auf `taste`: wer zweimal
dieselbe Taste drückt, erzeugt zweimal denselben Code, und ein Eingang, der auf
Wertänderung reagiert, sähe den zweiten Druck nicht. Gemessen mit drei
Ereignissen hintereinander: `taste` bleibt 1, der Zähler geht auf 2.
Ebenfalls neu behandelt: `endpoint_added` und `endpoint_removed`, die Bridges
zur Laufzeit schicken.

**Elf neue Cluster.** Alle Nummern am 17.08.2026 einzeln gegen die
zap-templates von `project-chip/connectedhomeip` geprüft, alle als
`_ungeprueft` gekennzeichnet — an einem Gerät hat sie niemand gemessen.

| Cluster | Nummer | Wofür |
|---|---|---|
| `Switch` | 0x003B | Szenentaster, siehe oben |
| `SmokeCoAlarm` | 0x005C | Rauch, Kohlenmonoxid, Batterie, Lebensende, Verschmutzung |
| `CarbonDioxideConcentrationMeasurement` | 0x040D | CO₂ |
| `Pm25ConcentrationMeasurement` | 0x042A | Feinstaub |
| `TotalVolatileOrganicCompounds…` | 0x042E | VOC, samt Stufe |
| `RvcRunMode` | 0x0054 | Saugroboter, Betriebsart |
| `RvcOperationalState` | 0x0061 | Saugroboter, Zustand und Restzeit |
| `ValveConfigurationAndControl` | 0x0081 | Ventile, Bewässerung, Wasserstopp |
| `TemperatureControl` | 0x0056 | Sollwert und Stufe, etwa am Backofen |
| `ThermostatUserInterfaceConfiguration` | 0x0204 | Tastensperre am Thermostat |
| `WaterHeaterMode` | 0x009E | Warmwasser-Betriebsart |

Zwei Fallen, die dabei umgangen sind: Bei den Luftgüte-Clustern ist der
Messwert ein **Gleitkommawert**, keine Ganzzahl — dafür gibt es den neuen Typ
`gleitkomma`; und die **Einheit** steht in Attribut 8 und wird deshalb **nicht
angenommen**, sondern als eigenes Thema (`co2_einheit` und so weiter)
mitveröffentlicht. Bei `RvcOperationalState` gilt die Grenze `max 3` von
`OperationalState` ausdrücklich **nicht**: das Datenmodell benutzt dort `enum8`,
damit die gerätespezifischen Werte ab 64 durchkommen.

**Geräte lassen sich umbenennen.** Der Name geht in das **Gerät**, nicht in eine
Liste des Plugins: `BasicInformation.NodeLabel` (Cluster 40, Attribut 5) ist
laut Datenmodell beschreibbar, `char_string` mit Länge 32. Das Gerät heißt
danach auch in Apple Home oder Google Home so, und das Plugin muss keine
Zuordnung pflegen, die auseinanderlaufen kann. Zu finden im Reiter *Geräte
anlernen* unter *Angelernte Geräte verwalten*; setzt die Freigabe schreibender
Befehle voraus.

**Eine Störung löscht die Werte nicht mehr.** Scheiterte schon der
Verbindungsaufbau — der Container steht —, wurde `loxone.json` mit einer
**leeren** Geräteliste überschrieben, und weil dabei auch der Zeitstempel neu
gesetzt wurde, sprang `ALTER` auf 0. Die Oberfläche zeigte 0 Geräte, der
Endpunkt antwortete `GERAET_UNBEKANNT`, und beides sah taufrisch aus, während
die Geräte die ganze Zeit in der Fabric standen. Jetzt bleiben die zuletzt
bekannten Werte stehen und `ALTER` wächst weiter: die Werte sind **alt, nicht
weg**. Gemessen — Störung nach einer Stunde: alt `0 Geräte, ALTER 0`, neu
`2 Geräte, ALTER 3600, OK=0`.

**Farbe.** Neu sind `farbton` (0–360 Grad), `saettigung` (0–100 %) und `farbe`
(beides in einem). Umgerechnet wird im Plugin — Matter zählt 0–254. Dazu
veröffentlicht das Plugin `farbtemperatur_kelvin` **zusätzlich** zum
Mired-Wert: Loxone rechnet in Kelvin, Matter in Mired, und wer beides
nebeneinander sah, hielt es für einen Fehler. Ein zusammengesetztes
Loxone-Farbformat wird bewusst **nicht** angenommen: wie es an einem virtuellen
Ausgang ankäme, ist hier nicht gemessen, und geraten wird nicht.

**Türschloss, mit eigenem Haken.** `sperren` und `entsperren` brauchen die
Freigabe *Schlösser schalten zulassen* — zusätzlich zur allgemeinen. Wer Lampen
aus Loxone schalten lässt, will damit nicht die Haustür freigeben. Beide
Befehle gehen als *timed invoke* hinaus; das Datenmodell verlangt es, und ohne
weist das Gerät ab.

**Weitere Befehle:** `identify` (das Gerät macht sich bemerkbar — die Antwort
auf „welches ist Knoten 7?"), `luefter` (Sollwert). Der Lüfter-Istwert wird neu
gelesen: `514/2` ist der **Soll**wert, der Istwert ist `514/3`. Das Thema heißt
deshalb jetzt `luefter_soll` statt `luefter_prozent`.

**Betrieb:**

* **Matter-Server aktualisieren** — „Abbild holen" allein wirkt nicht, der
  laufende Container hängt an seiner Kennung. Der neue Knopf zieht, entfernt,
  legt neu an und nennt die Kennung **vorher und nachher**. Gibt es nichts
  Neues, wird der Container *nicht* angehalten und das steht ausdrücklich da.
  Die Kachel zeigt jetzt auch, welches Abbild wirklich läuft.
* **Fabric sichern** — der Datenordner als `tar.gz` zum Herunterladen. Kein
  Archiv liefert ihn mit, und wer ihn verliert, muss jedes Gerät neu anlernen.
  Zurückspielen geht bewusst **nicht** über die Oberfläche: ein Endpunkt, der
  ein beliebiges Archiv auspackt, wäre eine Hintertür. Der Befehl dafür steht
  im Reiter.
* **MQTT-Probewert** — prüft die ganze Kette ohne ein einziges Matter-Gerät.
* **Nur diese Gerätenummern veröffentlichen** — bei einer Bridge mit fünfzig
  Endpunkten der Unterschied zwischen benutzbar und unbenutzbar.
* Die Selbstprüfung **ruft den eigenen Endpunkt jetzt wirklich über HTTP auf.**
  `html/` und `htmlauth/` liegen installiert in getrennten Bäumen, und keine
  Leseprüfung sieht das.

**Kleineres:** Die Einheit steht jetzt **am virtuellen Eingang**
(`Unit="<v.1> °C"`) statt nur im Kommentar — Loxone zeigt sie damit am Wert an.
Der Gerätetyp steht in der Gerätetabelle (dreizehn übersetzte Namen lagen
ungenutzt da). Das Kopplungsfenster gibt jetzt auch den **QR-Text** aus, nicht
nur den manuellen Code. Der Reiter *Geräte anlernen* sagt, dass seine Knöpfe
ohne die Steuerungsfreigabe nicht wirken — sie ist ab Werk aus. Eine
Ausgangsvorlage ohne einen einzigen schaltbaren Wert wird nicht mehr
ausgeliefert, sondern erklärt. `mt_mqtt_senden()` benutzt `stream_socket_client()`
statt `socket_create()` (eine fehlende Erweiterung wäre dort kein abfangbarer,
sondern ein fataler Fehler), `mt_cache()` ist entfallen, und es gibt ein
`dpkg/apt`. `ColorTemperatureMireds` beginnt laut Spezifikation bei 1, nicht 0.

Dazu: `UMR.MWH` und `UMR.ENERGIE_STRUCT` fehlten in beiden Sprachdateien — in
der Übersetzungstabelle des Reiters MQTT standen dort in drei Zeilen wörtlich
die Schlüsselnamen. Und die Ereignisthemen kämen in derselben Tabelle gar nicht
vor, weil sie nicht unter `cluster` stehen; sie haben jetzt eigene Zeilen. 533
Sprachschlüssel, deutsch und englisch deckungsgleich.

> **Zwei Themen sind umbenannt** (`luefter_prozent` → `luefter_soll`), und die
> Suchmuster tragen jetzt ein Semikolon. Wer diese Werte benutzt, erzeugt die
> Loxone-Vorlage neu und liest sie ein; die alten Eingänge laufen unverändert
> weiter, behalten aber den alten Stand.

## Neu in 0.9.2

**`abruf` scheiterte, wenn kein Gerät im Zwischenspeicher stand.**
Gemeldet von einem Mitleser als „Edge-Case, in der Praxis fast irrelevant" —
nachgestellt ist er es nicht. `&geraet=` steht ohne Angabe auf 1, und die
Prüfung auf ein unbekanntes Gerät stand **vor** der Auswertung der Aktion:

```
ohne Abbild (frisch installiert):
  MATTER;OK=0;GRUND=GERAET_UNBEKANNT;N=0;ALTER=-1
Dienst läuft, Verbindung zum Matter-Server verloren, geraete leer:
  MATTER;OK=0;GRUND=GERAET_UNBEKANNT;N=0;ALTER=…
```

Der zweite Fall ist der wunde Punkt: Die Geräte stehen in der Fabric, nur der
Zwischenspeicher ist leer — also genau die Lage, in der man `abruf` aufruft.
Der Befehl, der sie beheben soll, war dann gesperrt, und die Begründung
(„Gerät unbekannt") führte auf die falsche Fährte.

Dass es ein Versehen war und keine Absicht, steht im selben Skript: Von der
Steuerungsfreigabe war `abruf` seit jeher ausgenommen (`$mt_aktion !== 'abruf'`)
— an einer Stelle also gerätunabhängig behandelt, an der anderen nicht.
Gerätunabhängige Aktionen werden jetzt vor der Geräteprüfung abgefangen; der
Befehl landet in beiden Fällen in der Warteschlange. Gerätegebundene Aktionen
(`ein`, `helligkeit`, …) bleiben unverändert geschützt.

**Ohne JavaScript war die Oberfläche leer.**
`.sm-seite` steht auf `display:none`, sichtbar wird eine Fläche erst durch
`.sm-active` — und diese Klasse setzte ausschließlich das JavaScript am
Seitenende. Im ausgelieferten HTML kam `sm-active` gar nicht vor, nur in den
zwei CSS-Regeln. Kacheln und Reiterleiste standen da, darunter nichts.
`$mt_tab` wurde serverseitig längst ermittelt, aber nur ans JavaScript
weitergereicht. Jetzt setzt der Server die Klasse selbst; alle sechs Reiter
sind über `?form=…` auch ohne JavaScript erreichbar.

**Sechs PHP-8-Warnungen mitten in der Seite.**
Zugriffe wie `$mt_g['hersteller']` und `$srv['schema_version']` gingen davon
aus, dass `loxone.json` alle Schlüssel enthält. Die Datei kann aus einer älteren Fassung des Dienstes stammen, der im selben
Lauf noch geschrieben hat. Ein Plugin-Update übersteht sie **nicht** — sie
liegt im Datenordner, den der Installer abräumt; der Dienst schreibt sie beim
nächsten Lauf neu. Fehlt dann ein
Schlüssel, ist das unter PHP 7.4 eine Notice, die das `error_reporting`
verschluckt — unter PHP 8 eine Warning, und die steht im Seitenkörper, einmal
je Gerät und Spalte. Beide Fassungen liefern jetzt zeichengleiche Ausgabe ohne
eine einzige Meldung.

**`uninstall` ergänzt — vor allem wegen des Containers.**
Der Matter-Server-Container wird mit `--restart=unless-stopped` angelegt.
Docker startet ihn damit bei jedem Systemstart wieder, auch lange nachdem das
Plugin entfernt wurde: Port 5580 belegt, Fabric gehalten, in keiner
LoxBerry-Übersicht mehr sichtbar. Dazu entfernt die Datei die
Konfigurationssicherung außerhalb des Plugin-Ordners (darin stehen
WLAN-Passwort, Thread-Dataset und Aktionstoken) und weist darauf hin, dass mit
dem Datenordner die Fabric verschwindet.

Außerdem: `statusalle` und `abruf` waren im Kopfkommentar des Endpunkts und in
dieser Tabelle nicht aufgeführt, obwohl beide seit 0.9.1 vorhanden sind.
`bin/__pycache__/` entfernt. 409 Sprachschlüssel, deutsch und englisch
deckungsgleich, keiner verwaist.

## Neu in 0.9.1

**Fünf weitere Cluster** — damit sind es 22 statt 17:

| Cluster | Nummer | Wofür |
|---|---|---|
| `OperationalState` | 0x0060 | Betriebszustand, laufende Phase, Restzeit |
| `LaundryWasherMode` | 0x0051 | Waschprogramm |
| `ElectricalEnergyMeasurement` | 0x0091 | Energie, Bezug und Einspeisung getrennt |
| `WaterHeaterManagement` | 0x0094 | Warmwasser: Heizanforderung, Füllstand, Boost |
| `EnergyEvse` | 0x0099 | Wallbox: Zustand, Fehler, Ladestand, Strom, Dauer, Energie |

**Bessere Grenzen im Virtuellen Eingang.** Bis 0.9.0 bekam *jeder* Wert
`Analog="true"` und `MinVal`/`MaxVal` auf Anschlag (±2 147 483 647). Loxone
zieht aus diesen Grenzen aber die Reglerbereiche und die
Plausibilitätsprüfung — wer alles offen lässt, verschenkt beides, und ein
Schalter wird zum Analogwert über vier Milliarden Stufen. Jetzt leiten sich
Analog/Digital und die Grenzen aus dem Attributtyp ab; die Cluster-Tabelle darf
je Attribut genauere mitgeben.

**Eine Vorlage für den Virtuellen Ausgang.** Bis 0.9.0 gab es dafür keine — der
Anwender baute jeden Ausgang samt Adresse von Hand, und das ist die
aufwendigere Hälfte der Arbeit.

**Ehrlich bei der Energiestruktur.** `ElectricalEnergyMeasurement` liefert
keine blanke Zahl, sondern eine Struktur. Wie der Matter-Server sie über die
WebSocket-Schnittstelle benennt, ließ sich ohne ein solches Gerät nicht
nachmessen. Das Plugin nimmt deshalb beide gängigen Formen an — Feldname und
Feldnummer aus der Spezifikation — und gibt **nichts** zurück, wenn keine
passt, statt eine erfundene Zahl.

## Das Plugin ist die Brücke, nicht der Controller

Matter verlangt einen zertifizierten Controller mit eigener Fabric,
Zertifikaten, Bluetooth-Inbetriebnahme und IPv6-Multicast. Den gibt es fertig:
den **Matter-Server der Open Home Foundation** — dasselbe Stück, das Home
Assistant benutzt, CSA-zertifiziert. Er läuft in einem Container; dieses Plugin
spricht seine WebSocket-Schnittstelle an.

Das ist kein Umweg, sondern die einzige seriöse Bauweise. Der Unterschied zum
heutigen Zustand ist, dass **kein Home Assistant und kein Node-RED mehr nötig
sind**: Container, Brücke und Loxone-Anbindung liegen in einem Plugin.

    Matter-Gerät ──Thread/WLAN──> Matter-Server (Container)
                                        │ WebSocket
                                  Brückendienst (dieses Plugin)
                                        │ MQTT / HTTP
                                     Miniserver

## Drei Voraussetzungen, die das Plugin nicht herstellen kann

| | |
|---|---|
| **IPv6** | Matter beruht auf IPv6-Link-Local-Multicast. Ohne IPv6 läuft gar nichts. |
| **Flaches Netz** | Multicast-Filter (bei Unifi/Omada „Multicast Optimization"), mDNS-Weiterleitungen und VLAN-Trennung machen Matter kaputt — und zwar so, dass alles richtig eingerichtet aussieht. |
| **64 Bit** | Der Matter-Server unterstützt ausdrücklich nur 64-Bit-Systeme. |

Thread-Geräte brauchen zusätzlich einen Thread-Border-Router im Haus (Apple TV,
HomePod, Google Nest Hub, eigener Router). Der LoxBerry ist keiner.

**Docker** braucht es nur, wenn das Plugin den Matter-Server selbst betreibt. Es
kommt mit dem LoxBerry-Plugin **Docker NG**
([github.com/timanders22/LoxBerry-Plugin-Docker-NG](https://github.com/timanders22/LoxBerry-Plugin-Docker-NG));
das ältere Plugin Docker geht auch. Danach genügt im Reiter *Einstellungen* ein
Knopf: **Matter-Server einrichten** holt das Abbild, falls es fehlt, legt den
Container mit der Aufrufzeile unter *Für Fortgeschrittene* an und startet ihn –
im Hintergrund, höchstens 15 Minuten; die Seite zeigt „läuft … seit N s“ und
lädt sich selbst neu. Eine Ampel darunter sagt, ob der Container läuft, ob der
Matter-Server antwortet und ob die Brücke verbunden ist. Ein eigener Container
wird nur gestartet, ein fremder mit demselben Namen nie angefasst. Die
Einzelschritte (starten, Abbild neu holen, neu starten, anhalten, entfernen)
stehen zugeklappt unter *Für Fortgeschrittene*. Wer den Matter-Server auf einem
anderen Rechner betreibt, nimmt den Haken „Den Matter-Server selbst betreiben“
ab und trägt nur dessen Adresse ein; Docker ist dann nicht nötig.

Was das Plugin seit 0.9.18 abnimmt, ist das Abschreiben des Datasets. Wer einen
eigenen Border-Router auf Grundlage von OpenThread betreibt (`ot-br-posix`, das
Abbild `openthread/otbr`, der Border-Router von Home Assistant), trägt im Reiter
*Anlernen* dessen Adresse ein und holt das aktive Dataset auf Knopfdruck: das
Plugin fragt dort den REST-Dienst (ab Werk Port 8081, `GET /node/dataset/active`
mit `Accept: text/plain`) und legt die zurückgegebene Hexkette in das Feld
darüber. **Apple und Google geben ihr Dataset auf diesem Weg nicht heraus** —
dort bleibt es beim Abschreiben von Hand. An den Matter-Server übergeben wird
das Dataset auch danach erst auf Knopfdruck; der Abruf schaltet nichts ein.

## Aufbau

    bin/matter_dienst.py      Brückendienst: WebSocket, Übersetzung,
                              MQTT-Veröffentlichung, Befehlswarteschlange
    bin/dienst.sh             Start, Stopp, Wächter
    cron/cron.01min           minütlicher Wächter
    templates/matter_cluster.json   die Übersetzungstabelle — EINE Datei
                              für Dienst und Oberfläche
    webfrontend/htmlauth/     Oberfläche (sechs Reiter)
    bin/qr_svg.py             QR-Bild (SVG) für das Kopplungsfenster, Text
                              über die Standardeingabe (seit 0.9.39)
    webfrontend/html/         Endpunkt für den Miniserver + Bibliothek

Im venv liegt genau **ein** Paket: `websockets` (reines Python, keine
Übersetzung nötig, ab Python 3.9). Seit 0.9.35 bringt das Plugin es selbst mit
(`bin/vendor/websockets-15.0.1-py3-none-any.whl`, Prüfsumme in
`postinstall.sh`); eine Aktualisierung braucht kein Internet mehr.
Seit 0.9.39 liegt daneben `qrcodegen-1.8.0-py3-none-any.whl` für das QR-Bild.
Es wird nicht installiert: `bin/qr_svg.py` prüft die Prüfsumme und lädt die
Bibliothek direkt aus dem Wheel.

## Was übersetzt wird

Matter liefert Zahlen ohne Einheit. Das Plugin rechnet um, nach der
Matter-Spezifikation:

| Cluster | wird zu | Umrechnung |
|---|---|---|
| OnOff | `schalter` | 0/1 |
| LevelControl | `helligkeit` | 0–254 → 0–100 % |
| ColorControl | `farbtemperatur_mired`, `farbtemperatur_kelvin`, `farbton_roh`, `saettigung`, `farbe_x`, `farbe_y` | Kelvin = 1000000 ÷ Mired; x/y ÷65536 |
| TemperatureMeasurement | `temperatur` | ÷100 |
| RelativeHumidityMeasurement | `feuchte` | ÷100 |
| IlluminanceMeasurement | `helligkeit_lux` | 10^((v−1)/10000) |
| OccupancySensing | `bewegung` | unterstes Bit |
| BooleanState | `kontakt` | 0/1 |
| Thermostat | `ist_temperatur`, `soll_heizen`, `soll_kuehlen`, `betriebsart`, `thermostat_betrieb` | ÷100 |
| DoorLock | `schloss`, `tuerzustand` | — |
| PressureMeasurement | `luftdruck` (kPa), `luftdruck_hpa` | ÷10 bzw. unverändert |
| WindowCovering | `position`, `position_ziel`, `lamelle` | ÷100, 0 = ganz offen |
| PowerSource | `batterie` | ÷2 (halbe Prozent) |
| ElectricalPowerMeasurement | `leistung`, `spannung`, `strom` | ÷1000 |
| Switch *(Ereignis)* | `taste`, `taste_zaehler`, `taste_position`, `taste_zeit`, `taste_anzahl` (Doppelklick = 2), Impulse `taste_kurz`, `taste_lang`, `taste_doppelt`, `taste_dreifach` | — |
| OperationalState · RvcOperationalState | `betrieb_fehler`, `rvc_fehler` | Feld 0 der Fehlerstruktur |
| SmokeCoAlarm | `rauch_alarm`, `co_alarm`, `rauch_batterie`, `rauch_lebensende` … | — |
| CO₂ · PM2,5 · VOC | `co2`, `pm25`, `voc` samt `…_einheit` | Gleitkomma, Einheit aus Attribut 8 |
| RvcRunMode · RvcOperationalState | `rvc_modus`, `rvc_zustand`, `rvc_restzeit` | — |
| ValveConfigurationAndControl | `ventil_zustand`, `ventil_stellung`, `ventil_rest` | — |
| FanControl | `luefter_modus`, `luefter_soll`, `luefter_ist` | — |
| TemperatureControl · ThermostatUI · WaterHeaterMode | `tc_soll`, `tastensperre`, `ww_modus` | ÷100 bzw. — |

**Alle 33 Cluster stehen im Reiter *MQTT*** — diese Tabelle ist eine Auswahl.
Unbekannte Attribute lassen sich auf Wunsch roh mitveröffentlichen; verloren
geht nichts.

## Türen und Schlösser unter dem Haus-Thema (`haus/tuer/`)

Einstellung im Reiter *MQTT*: **„Türen und Schlösser zusätzlich unter dem
Haus-Thema melden“**, ab Werk aus. Sie braucht „Werte per MQTT veröffentlichen“.
Angehakt sendet der Dienst zusätzlich zu den Themen unter dem Präfix:

| Thema | Wert | zurückbehalten | Quelle |
|---|---|---|---|
| `haus/tuer/<name>/offen` | 1 offen, 0 zu, `-` ohne Aussage | ja | BooleanState (`kontakt`) an einem Endpunkt vom Gerätetyp Kontaktsensor (21); offen = 1 − Kontakt, denn Matter meldet `true` für „Kontakt geschlossen“ |
| `haus/tuer/<name>/verriegelt` | 1 verriegelt, 0 nicht, `-` ohne Aussage | ja | DoorLock `LockState` (`schloss`): 1 → 1; 0, 2, 3 → 0 |

Das ist die **Hausvereinbarung** für Funkwacht und Beschattungswächter: sie
lesen Türen in dieser Form, gleich von welchem Plugin.

* `<name>` ist die Gerätebezeichnung (NodeLabel, sonst Produkt), klein
  geschrieben, Umlaute als `ae`/`oe`/`ue`/`ss`, jedes andere Zeichen außer
  `a-z 0-9 _ -` als `_`, höchstens 40 Zeichen: „Haustür“ → `haustuer`. So
  bleibt `<name>` eine Themenebene, und das MQTT-Gateway macht daraus
  `haus_tuer_haustuer_offen`.
* Trägt ein Gerät mehrere Kontakte oder Schlösser, heißt jedes
  `<name>_<endpunkt>`. Tragen zwei Geräte denselben Namen, bekommt das mit
  der höheren Gerätenummer `_<gerätenummer>` angehängt.
* **Seit 0.9.35 bleibt `<name>` fest**, auch wenn das Gerät umbenannt wird
  (`config/plugins/matter2lox.haus_namen.json`). Neu vergeben wird er nach
  „Themen dieses Geräts abräumen“.
* **Seit 0.9.35 überschreibt das Plugin keinen fremden Wert:** steht unter
  einem Thema, das es noch nie gesendet hat, schon ein zurückbehaltener Wert
  eines anderen Anbieters, sendet es dort nicht und meldet das im Protokoll.
* **Seit 0.9.59 weist das Plugin reservierte Namen ab:** `zaehler` und
  `anbieter` trägt unter `haus/tuer/` kein Gerät, denn auf derselben Ebene
  senden die Anbieter ihr Lebenszeichen (`haus/tuer/zaehler/<anbieter>`) und
  ihre Kennung (`haus/tuer/<name>/anbieter`). Fiele ein Thema eines Geräts
  darauf, geht von diesem Gerät dort nichts hinaus; das Protokoll nennt es,
  der Reiter *Test* zeigt es rot. Umbenennen hilft, der neue Name gilt
  sofort. Themen, die eine frühere Fassung unter einem solchen Namen gesendet
  hat, räumt der Dienst ab.
* Wasser- und Regenmelder (ebenfalls BooleanState) gehen nicht unter
  `haus/tuer/`.
* Fällt ein Wert weg oder wird ein Gerät entfernt, geht einmal `-` hinaus
  (Entscheidung 5). Schweigt ein Gerät nur, bleibt der Zustand stehen.
* Abhaken räumt jedes je dort gesendete Thema ab und liest beim Broker nach;
  die Liste steht in `config/plugins/matter2lox.haus_themen.json`. Die
  Deinstallation räumt sie ebenso ab. Andere Themen unter `haus/` fasst das
  Plugin nie an.
* Der Reiter *Test* sagt, ob die Einstellung an ist und welche Themen
  hinausgingen.

## Fertig verbunden im Musterprojekt

Die Bausteine der drei Baustein-Listen im Reiter *Einbindung in Loxone* (Schritt 7) stehen fertig verbunden
auf den Seiten „Matter2Lox“ (läuft das Plugin, antworten die Geräte), „Matter2Lox Geräte“ (Matter-Geräte in
Loxone sehen und schalten) und „Matter2Lox Bridge“ (Loxone-Bausteine in Alexa, Google Home und Apple Home) im
[LoxBerry-Plugins Musterprojekt](https://github.com/timanders22/LoxBerry-Plugins-Musterprojekt), einer
gemeinsamen Projektdatei mit allen Plugin-Seiten und Vorlagen. Das Musterprojekt nutzt die Vorlagen je Gerät
(HTTP) und für Taster, Bewegungsmelder und Herzschlag das MQTT-Gateway.

## Endpunkte für Loxone

Alle Aufrufe brauchen das Token aus dem Reiter *Einbindung in Loxone*.

Ein zweites, **nur lesendes Token** (Reiter *Einbindung in Loxone*, seit
0.9.35) öffnet `status`, `statusalle`, `wert`, `liste`, `roh` und den
Selbsttest – schaltende Aufrufe damit bekommen 403 (`GRUND=NUR_LESETOKEN`). Die
Eingangsvorlagen benutzen es, wenn eines gesetzt ist.

**Schlossbremse (seit 0.9.35):** `sperren` geht **immer** hinaus – nie
`UNVERAENDERT`, nie 429; Sperren ist die sichere Richtung. `entsperren`
antwortet `SET;OK=1;AKTION=entsperren;UNVERAENDERT=1` nur, wenn derselbe Befehl
vor weniger als 60 s gelang **und** das Abbild das Schloss als entriegelt
meldet; innerhalb von 10 s nach einem `sperren` wird es mit HTTP 429
abgewiesen (`GRUND=BREMSE;WARTEN_S=n`). Lässt sich der Merker nicht öffnen,
antwortet `entsperren` 503 (`GRUND=BREMSE_MERKER`). Dieselbe Bremse gilt für den
Rohweg `befehl` auf Cluster 257. Schlösser – auch über den Rohweg – verlangen
den Haken *Schlösser schalten zulassen* (sonst 403 `GRUND=SCHLOSS_AUS`). Licht,
Dimmen und alle übrigen Befehle bekommen kein 429.

**Gleichwert-Unterdrückung:** Derselbe Sollwert für dasselbe Gerät (Knoten und
Endpunkt) geht innerhalb von 60 s nicht erneut hinaus
(`SET;OK=1;AKTION=…;UNVERAENDERT=1`). Das gilt für `ein`/`aus`, `helligkeit`,
`farbtemperatur`, `farbe`, `farbton`, `saettigung`, `loxfarbe`, `farbe_xy`,
`rollo`, `lamelle`, `soll_heizen`, `soll_kuehlen`, `betriebsart` und `luefter`. Ein anderer Wert geht sofort
hinaus; `20`, `20.0` und `20,0` gelten als gleich. `umschalten`,
`rollo_auf`/`_zu`/`_stopp`, `identify`, `attribut` und `befehl` gehen immer
hinaus; sie lassen aber die gemerkten Werte verfallen, die sie verändern
können (etwa `aus` nach `helligkeit`). Gemerkt wird nur, was der Dienst als
ausgeführt bestätigt hat, und nur das, was über den Endpunkt hinausging – was
in derselben Minute am Gerät, in einer App oder im Reiter *Test* geschieht,
sieht der Merker nicht. Lässt sich der Merker
(`data/plugins/matter2lox/befehl_gleichwert.json`) nicht öffnen, antwortet ein
Sollwert-Befehl 503 (`GRUND=GLEICHWERT_MERKER`) und sendet nichts. Gesperrt
wird je Gerät; hält ein anderer Aufruf dasselbe Gerät länger als etwa 2 s,
antwortet er 503 (`GRUND=BESCHAEFTIGT`).

**Antwort:** `SET;OK=<0|1|2>;AKTION=…[;IST=<wert>];MELDUNG=…`. `OK=0` heißt
sicher nicht ausgeführt (auch: der Dienst hat den Befehl innerhalb der
Wartezeit gar nicht angenommen), `OK=2` ohne Ergebnis – eingereiht, noch in
Arbeit oder von einem neueren Befehl desselben Geräts überholt. `IST` steht
nach `ein`/`aus`/`umschalten`/`sperren`/`entsperren` da und ist der Wert, den
das Gerät spätestens 3 s nach dem Befehl meldet.

Jedes Gerät ist auf zwei Wegen ansprechbar: über `&geraet=N`, die Gerätenummer
des Plugins, oder über `&knoten=M`, die Knotennummer des Matter-Servers. Die
Gerätenummer ist seit 0.9.10 fest; die Knotennummer hängt an keiner Zählung des
Plugins. Ist beides angegeben, gewinnt `&knoten=`.

| Aufruf | Zweck |
|---|---|
| `?token=T&aktion=status&geraet=N` | alle Werte eines Geräts in einer Zeile |
| `?token=T&aktion=statusalle` | **alle** Geräte in einer Zeile, Marken mit Gerätenummer (`MATTER_3_1_TEMPERATUR`) — das ist der Endpunkt der Sammelvorlage |
| `?token=T&aktion=wert&geraet=N&endpunkt=E&thema=X` | **nur die Zahl** — ein virtueller HTTP-Eingang braucht dann keine Befehlserkennung |
| `?token=T&aktion=liste` | alle Geräte |
| `?token=T&aktion=roh` | vollständiges Abbild als JSON |
| `?token=T&aktion=abruf` | ohne Geräteangabe: Bestand neu holen. Mit `&geraet=` oder `&knoten=`: diesen Knoten neu auslesen. Braucht keine Steuerungsfreigabe |
| `?token=T&aktion=ein\|aus\|umschalten&geraet=N&endpunkt=E` | schalten |
| `?token=T&aktion=helligkeit&wert=0..100` | dimmen |
| `?token=T&aktion=farbtemperatur&wert=<Kelvin>` | Farbtemperatur |
| `?token=T&aktion=loxfarbe&wert=<Zahl>` | Ausgang des Loxone-Lichtbausteins: RGB `BBBGGGRRR` (je 0–100) oder Lumitech `20bbbtttt` (Helligkeit, Kelvin); wählt XY oder Farbton/Sättigung nach den Fähigkeiten der Lampe |
| `?token=T&aktion=farbe_xy&x=0..1&y=0..1` | Farbort (CIE xy) |
| `?token=T&aktion=rollo&wert=0..100` | Behang (0 = ganz offen) |
| `?token=T&aktion=lamelle&wert=0..100` | Lamellenstellung (0 = ganz offen) |
| `?token=T&aktion=rollo_auf\|rollo_zu\|rollo_stopp` | Behang fahren und anhalten |
| `?token=T&aktion=soll_heizen\|soll_kuehlen&wert=<Grad>` | Thermostat-Sollwerte |
| `?token=T&aktion=betriebsart&wert=0..9` | Thermostat-Betriebsart |
| `?token=T&aktion=attribut&pfad=E/C/A&wert=…` | **Rohzugriff**: beliebiges Attribut schreiben |
| `?token=T&aktion=befehl&cluster=N&name=X&nutzlast=<JSON-Objekt>` | **Rohzugriff**: beliebiger Cluster-Befehl |

Im Rohzugriff gesperrt sind die Cluster 31, 48, 49, 60, 62 und 63
(Zugriffsrechte, Inbetriebnahme, Netzzugang, Anlernfenster, Fabrics,
Gruppenschlüssel): 403 `GRUND=CLUSTER_GESPERRT`. Kopplungsfenster und
gekoppelte Systeme gibt es nur in der angemeldeten Oberfläche, nie am
Endpunkt. Seit 0.9.39 reicht auch die Rohdurchreichung die Cluster 31, 60, 62
und 63 nicht mehr weiter, weder auf den Broker noch in `aktion=roh`.

**Ein Strich als Wert** heißt: dieses Feld gibt es bei diesem Gerät nicht. Es
wird bewusst keine 0 gesendet — eine 0 wäre eine stille Falschaussage.

## Anlernen

Im Reiter *Geräte anlernen*: WLAN-Zugangsdaten hinterlegen und an den Server
übergeben, dann den Code vom Gerät eintippen (QR-Text `MT:…` oder elfstelliger
Kopplungscode, Striche und Leerzeichen dürfen mit). Das dauert bis zu drei
Minuten. Ist das Gerät schon im Netz und findet die Suche es nicht, lässt sich
seit 0.9.35 seine **IP-Adresse** dazu angeben – dann nur mit dem Ziffern-Code.

Ein Gerät kann **in mehreren Fabrics gleichzeitig** sein: wer es schon in Apple
Home oder Google Home hat, lässt dort ein Kopplungsfenster öffnen und benutzt
den angezeigten Code hier. Umgekehrt geht es genauso: *Kopplungsfenster öffnen*
im Abschnitt *Angelernte Geräte verwalten* zeigt seit 0.9.39 ein QR-Bild mit
Restzeit, *Gekoppelte Systeme anzeigen* die Systeme, die das Gerät kennen.

## Der Datenordner ist heilig

In `data/plugins/matter2lox.matter` (neben dem Datenordner, seit 0.9.17)
liegen Fabric und Zertifikate. *Container entfernen* löscht nur den Container;
die angelernten Geräte überleben. Wer die Fabric löscht, muss jedes Gerät
zurücksetzen und neu anlernen. Seit 0.9.35 legt das Plugin vor jedem
Neuanlegen des Containers eine Sicherung nach
`data/plugins/matter2lox.fabric_sicherungen/` (höchstens drei), und die
Deinstallation lässt dort eine letzte liegen. Zurückspielen: Reiter
*Einstellungen*, *Fabric wiederherstellen*.

## Fassung 0.9.15 — der Stat-Zwischenspeicher
Die Protokollkappung (512 000 Byte) stand in
`webfrontend/html/mt_lib.php:342`. PHP merkt sich aber die Antworten von
`stat()`: innerhalb **eines** Prozesses sieht `filesize()` die erste Größe
und danach nie wieder eine neue — `file_put_contents(…, FILE_APPEND)` macht
den Eintrag nicht ungültig. Die Kappung fällt dann still aus.

Gemessen am 29.08.2026, 20 000 Zeilen im selben Prozess:

| | ohne `clearstatcache` | mit |
|---|---|---|
| PHP 7.4.33 | 1 220 000 Byte, **nicht gekappt** | 220 332 Byte, gekappt |
| PHP 8.4.24 | 220 332 Byte, gekappt | 220 332 Byte, gekappt |

Die beiden PHP-Fassungen verhalten sich also verschieden — und LoxBerry 3.x
fährt 7.4. Wer nur unter 8.4 misst, sieht den Fehler nie. Folgen hatte das
hier nicht: die Aufrufer sind kurzlebig, und ein **frischer** Prozess kappt
richtig. Eine Funktion darf aber nicht davon abhängen, wer sie wie oft ruft.

Abhilfe: `clearstatcache(true, …)` **vor** dem Tor. Der zweite Parameter
räumt zusätzlich den `realpath`-Eintrag dieser einen Datei; der
`stat`-Zwischenspeicher wird ohnehin vollständig verworfen (unter PHP 7.4.33
nachgemessen — ein `clearstatcache(true, $a)` verwarf auch den Wert einer
Datei `$b`). Dasselbe Muster tragen Robonect,
Saugroboter, SignalBot, Octopus, Sprachsteuerung und WärmepumpeCloud schon
länger — es ist am 29.08.2026 im ganzen Bestand nachgezogen worden.

## Lizenz

MIT — siehe [LICENSE](LICENSE). Alle Protokollangaben stammen aus
[python-matter-server](https://github.com/matter-js/python-matter-server)
(Apache 2.0).

Fremdbestandteile unter `bin/vendor/`, unverändert von PyPI, je mit eigener
Lizenz im Wheel: `websockets` 15.0.1 (BSD-3-Clause) und `qrcodegen` 1.8.0 von
Project Nayuki (MIT License, https://www.nayuki.io/page/qr-code-generator-library).

## Der Matter-Server ist archiviert — was das heißt

Nachgesehen am 06.08.2026, und der Befund ist deutlicher als erwartet:

* Das Projekt ist von `home-assistant-libs` in die Organisation `matter-js`
  umgezogen. Der alte Verweis leitet weiter.
* Das Repository wurde am **23.06.2026 vom Eigentümer archiviert** und ist
  seither schreibgeschützt.
* Das Container-Abbild `ghcr.io/matter-js/python-matter-server:stable` **gibt
  es weiterhin** — Fassung 8.1.2, veröffentlicht vor rund acht Monaten, über
  1,1 Millionen Abrufe. Das Plugin läuft also.
* Nachfolger derselben Organisation ist
  [matterjs-server](https://github.com/matter-js/matterjs-server), in
  TypeScript neu gebaut und aktiv gepflegt.

**Was das praktisch bedeutet:** Es kommen keine neuen Fassungen des Servers
mehr; neue Gerätetypen und Fehlerbehebungen entstehen im Nachfolger. Bestehende
Installationen laufen weiter, solange das Abbild abrufbar bleibt.

**Zum Nachfolger, nachgesehen am 17.08.2026:** `matterjs-server` beschreibt
sich selbst als „drop-in replacement" für den Python Matter Server mit einer
kompatiblen WebSocket-Schnittstelle und führt fünf ausdrücklich gewollte
Abweichungen auf (Test-Knotennummern, Verhalten beim Zurücksetzen des
Fabric-Labels, Speicherformat, `attribute_subscriptions`, Einspielen eigener
OTA-Dateien). Keine davon berührt einen Pfad, den dieses Plugin benutzt. Ein
Praxistest ist das nicht — nur die Auskunft des Projekts, und die war bisher
nicht nachgesehen worden.

## Was nicht geprüft ist

Damit niemand mehr Verlass in diese Zeilen legt, als sie tragen:

* **Alles, was einen laufenden Matter-Server braucht.** Die Anmeldung, das
  Anlernen eines Geräts, die Wirkung der Cluster-Befehle am Gerät, das
  Verhalten unter Last. Geprüft ist gegen eine Attrappe des dokumentierten
  Protokolls, nicht gegen Hardware.
* **Die Container-Verwaltung**, weil dafür ein Docker auf einem 64-Bit-LoxBerry
  nötig ist.
* **Der Abruf des Thread-Datasets beim Border-Router.** Gebaut nach der
  Schnittstellenbeschreibung von `ot-br-posix` (`GET /node/dataset/active`,
  Port 8081, TLV-Hexkette bei `Accept: text/plain`); an einem laufenden
  Border-Router hat ihn niemand gemessen. Gemessen sind die Wege daneben: eine
  abgewiesene Adresse, eine ausbleibende Antwort und eine Antwort, die kein
  Dataset ist, führen jeweils zu ihrer eigenen Meldung und ändern nichts an der
  Konfiguration.

  Seit 0.9.19 lässt sich das ohne Risiko nachholen: die Zeile *Antwortet der
  Border-Router?* im Reiter *Test* fragt ab, ohne zu speichern. Zu beachten
  ist, dass **fertige Border-Router aus dem Handel diese Schnittstelle nicht
  anbieten** — Apple, Google und Amazon halten das Dataset hinter Konto und
  Schlüsselbund. Es antwortet nur ein selbst betriebener OpenThread-Border-
  Router, etwa das Add-on von Home Assistant oder `ot-br-posix` auf einem
  Raspberry Pi mit 802.15.4-Funkmodul. Dessen Abrufdienst ist unangemeldet und
  gehört deshalb ins lokale Netz.
* **Die MQTT-Weiterleitung an den Miniserver.** Der Sendeweg über den
  UDP-Eingang des Gateways ist gebaut und gelesen, aber nicht an einer Anlage
  gemessen.
* **Wie der Matter-Server die `EnergyMeasurementStruct` über die
  WebSocket-Schnittstelle benennt.** Belegt ist nur die Spezifikationsseite:
  Feldname `Energy`, Feldnummer 0, Einheit mWh. Das Plugin nimmt beide Formen
  an und gibt lieber nichts zurück als eine erfundene Zahl.
* **Kopplungsfenster und gekoppelte Systeme (seit 0.9.39)** – gebaut nach dem
  Quelltext beider Matter-Server und gegen eine Attrappe gemessen; am
  15.10.2026 mit dem python-matter-server an einem Shelly 2PM Gen3 und Alexa
  geprüft (QR-Kopplung, Liste, *Fenster schließen*, *System trennen*). Nicht
  gemessen: ob Apple oder Google den Code annehmen und das QR-Bild vom
  Bildschirm lesen; welche Fehlermeldung ein Gerät auf „Fenster schließen“
  gibt, wenn kein Fenster offen ist; wie der matterjs-server ein schon offenes
  Fenster behandelt und ein System trennt; ob `0/62/1` im Bestand des
  python-matter-server vollständig steht.
* **Die Matter-Bridge (Beta, seit 0.9.42)** – nur gegen Attrappen für Docker,
  die matterbridge-Schnittstelle und den Miniserver gemessen. Am Gerät offen:
  ob `npm link` beim lokalen Plugin ohne Netz gelingt, ob `--bind 127.0.0.1`
  auch den WebSocket bindet, die genauen Protokollzeilen bei falschem Kennwort
  und gesperrtem Benutzer (Muster in `bin/bridge_muster.json`), ab wie vielen
  Fehlversuchen der Miniserver sperrt, ob Alexa und Google die Bridge über das
  Kopplungsfenster gemeinsam annehmen und ob eine zurückgespielte Sicherung
  ohne neue Kopplung trägt. Messplan: Entwurf 0.9.42, Abschnitte 5.3 und 5.4.
* Die Cluster mit `_ungeprueft` in `templates/matter_cluster.json`
  — zurzeit **16 Cluster**. Ihre Nummern stammen aus der Spezifikation,
  gemessen hat sie an einem Gerät niemand. Aufgezählt werden sie nicht hier,
  sondern im Reiter *Test*: eine zweite Liste läuft auseinander, und genau das
  war bis 0.9.16 der Fall (die README nannte fünf, die Datei führte sechzehn).

Geprüft ist dagegen: PHP-Syntax unter 7.4 und 8.4, die Oberfläche gerendert
unter beiden Fassungen und im Aktualisierungsfall, die erzeugten
Loxone-Vorlagen auf Wohlgeformtheit, die Formulare auf Vollständigkeit, alle
Sprachschlüssel in beiden Sprachen, und die Lage im installierten Aufbau mit
getrennten Bäumen für `html/` und `htmlauth/`.
