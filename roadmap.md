# Roadmap

## Alte Supabase-Dateilinks

- [x] Vorher-Werte von 1.901 Feldern in 1.562 Datensätzen als CSV gesichert und rückgelesen
- [x] Nur die beiden alten Supabase-Hosts in 1.901 Feldern / 1.562 Datensätzen ausgetauscht; fehlende Bildlinks behalten
- [x] Alle 48 Tabellen ohne alte Hosts; Funktionen und aktiver Code geprüft; jeder geänderte Wert exakt gegen die Sicherung abgeglichen
- [x] Fehlende Dateien je Bereich gezählt (1.901 Verweise ohne Datei); PointView-Buchungsseite mit live geladenen Brandingdaten und umgeleiteter Domain-Abfrage im Browser geprüft, Logo sichtbar
- [ ] Geschützte Brandingseite mit echter Admin-Sitzung prüfen; wartet auf verfügbaren Login, öffentliche Buchungsseite geprüft

## PointView-Markenbilder

- [ ] PointView-Logo und Favicon unverändert in eigenen öffentlichen Markenbild-Bereich übernehmen, Bildadressen aktualisieren und künftige Logo-/Favicon-Uploads korrigieren. Wartet auf Workspace-Freigabe: Storage API verweigert öffentliche Bereiche mit `public_buckets_blocked`; keine privaten Dateien freigeben.
- [ ] Danach Bildauslieferung, PointView-Vorschauen und Browser-Symbol prüfen. Anzeigewege für Branding-Logos/Favicons verwenden die gespeicherten Bildadressen; das Problem liegt beim öffentlichen Zugriff auf den privaten Dateibereich.

- [x] Weiterleitung bei mehreren Rollen korrigiert; 13 Tests und Browserprüfung mit nachgestellten Antworten erfolgreich

- [x] TAN-Weiterleitung ausschließlich für Idents mit Status „Daten gesendet“ zulassen
- [x] Doppelversand durch parallele SMS-Prüfungen atomar verhindern

## Datenbank-Wiederherstellung

- [x] backup@backup.to registriert und Admin-Rechte vergeben
- [x] Backup teilweise importiert — Live-Daten vorhanden; zwei Tabellen meldeten Eindeutigkeitskonflikte
- [ ] Nach Import Datenzahlen und Beziehungen prüfen und dokumentierte spätere Änderungen nachziehen
- [ ] Zeitpläne erst nach Importprüfung vorbereiten; automatische Verteilung deaktiviert lassen
- [ ] Abschließende Struktur-, Funktions-, Zugriffs- und Portalprüfung durchführen

## Zwei fehlgeschlagene Backup-Tabellen

- [x] Veraltete globale Interview-Uhrzeitsperre entfernt; Bewerbungsregel und öffentliche Slotprüfung erhalten
- [x] 14 SMS-Vorlagen aus der geprüften Sicherung wiederhergestellt; bestehende IDs erhalten
- [x] SMS-Import nach Ereignistyp für Ergänzen/Überschreiben korrigiert; Bericht zählt Aktualisierungen und übersprungene Einträge
- [ ] Gesprächsdaten aus backup-2026-12-18-05-00-02.zip nachimportieren (Nutzer: /admin/backups → „Ergänzen“) und danach Anzahl/Zuordnungen prüfen; Datei liegt mir nicht vor
- [x] 19 Tests bestanden; Backup-Berichte für Ergänzen/Überschreiben und Fehlerfall im Browser mit nachgestellten Antworten geprüft
