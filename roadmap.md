# Roadmap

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
- [ ] Gesprächsdaten gezielt nachimportieren und vergleichen — wartet auf die tatsächlich verwendete ZIP; geprüfte ältere Sicherung hat 74 fehlende Bewerbungszuordnungen (64 PointView, 10 weiteres Branding)
- [x] 19 Tests bestanden; Backup-Berichte für Ergänzen/Überschreiben und Fehlerfall im Browser mit nachgestellten Antworten geprüft
