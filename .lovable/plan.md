# Datenbank und Portal möglichst vollständig wiederherstellen

## Gesicherter Ausgangspunkt

- Die neu angebundene Supabase-Datenbank `gyybulqjpzkpgqzlntrj` ist vollständig leer: keine eigenen Tabellen, Funktionen, Trigger, Zugriffsregeln, Benutzer oder Speicher-Buckets.
- Im Projekt liegen noch **227 Migrationen** und der Quellcode aller **34 Edge Functions**. Der letzte vollständig geprüfte Aufbau umfasste 48 Tabellen, 47 Datenbankfunktionen und 228 Zugriffsregeln; die späteren Migrationen enthalten weitere Felder, Indizes und Regeln.
- Zusätzlich ist ein intaktes Backup vom **23.09.2026, 17:14 Uhr UTC** vorhanden. Es enthält unter anderem 10 Brandings, 3.721 Bewerbungen, 1.325 Verträge, 1.378 Aufträge, 12.001 Auftragszuweisungen, 11.783 Chatnachrichten sowie 1.041 Benutzerkonten mit ihren Identitäten.
- Die App ist noch nicht einheitlich verbunden: Die Projektverbindung und der normale Supabase-Client zeigen bereits auf `gyybulqjpzkpgqzlntrj`, während `.env` und der öffentliche Client noch alte Projekte als Rückfallwerte enthalten.

## Wiederherstellung

### 1. Verbindung und Sicherheitsbedingungen

- Die neue Projektverbindung und ihre Schlüssel prüfen; die `.env` über die Supabase-Verbindung auf die neue Projekt-Referenz regenerieren lassen, statt alte Werte weiterzuverwenden.
- Während des gesamten Aufbaus keine E-Mails, SMS oder Telegram-Nachrichten auslösen. Keine neuen Kurzlinks erzeugen.
- Keine alten Warteschlangen oder einmaligen Ankündigungsaktionen reaktivieren. Die automatische Auftragsverteilung bleibt zunächst deaktiviert, damit nach dem Import keine unbeabsichtigten Sammelnachrichten entstehen.

### 2. Komplette Datenbankstruktur aufbauen

- Die 227 Migrationen chronologisch auswerten und daraus kontrollierte, schema-bezogene Wiederherstellungspakete erstellen.
- Wiederherstellen: Tabellen, Spalten, Enum-Typen, Fremdschlüssel, Indizes, Standardwerte, GRANTs, RLS-Policies, Datenbankfunktionen, Trigger, Realtime-Publikationen und Replica-Identity-Einstellungen.
- Die späteren Erweiterungen ebenfalls übernehmen, darunter Branding-Iframe-Konfiguration, Doppelbuchungsschutz, Entwürfe für Bewertungen sowie die Performance-Indizes.
- Historische einmalige Datenmanipulationen nicht blind erneut ausführen. Notwendige Standarddaten wie SMS-Vorlagen und Grundeinstellungen bleiben erhalten; Lösch-, Umzugs- und Kopieraktionen auf Geschäftsdaten werden separat nach dem Backup-Import behandelt.
- Nach jeder Etappe auf Fehler prüfen und anschließend Objektnamen und Anzahl mit dem zuletzt bestätigten Stand vergleichen.

### 3. Dateiablagen wiederherstellen

- Die sechs bisherigen öffentlichen Buckets neu anlegen: `branding-logos`, `avatars`, `application-documents`, `contract-documents`, `chat-attachments` und `order-attachments`.
- Die zugehörigen Lese- und Schreibregeln für Admins, Mitarbeiter und öffentliche Uploads wiederherstellen und einen kleinen Upload-/Download-Test pro Zugriffsart durchführen.
- Vorhandene Logo-Dateien aus Projekt oder Uploads nur dann erneut hochladen, wenn ihre Zuordnung zum Branding eindeutig ist.

### 4. Edge Functions und Zugangsschlüssel

- Alle 34 vorhandenen Edge Functions aus dem Projektquellcode bereitstellen, einschließlich Bewerbungen, Verträge, Kontoerstellung, Caller-API, Auftragsverteilung, Ident-Abläufe, Livechat-Unterstützung, SMS, E-Mail, Telegram und Backups.
- Die bereits konfigurierten Secret-Namen ohne Ausgabe ihrer Werte prüfen und die neue Service-Role-Verbindung bei Bedarf neu binden.
- Funktionen zunächst nur mit nicht versendenden Prüfungen testen. Keine echten Test-SMS, Test-E-Mails oder Telegram-Nachrichten verschicken.

### 5. Vorhandenes Backup importieren

- Nach dem Strukturaufbau das ZIP vom 23.09.2026 im Modus **Ergänzen** einspielen, sodass Original-IDs und Beziehungen zwischen Brandings, Bewerbungen, Verträgen, Aufträgen, Mitarbeitern, Terminen, Idents, Chats und Tickets erhalten bleiben.
- Den neu registrierten und bestätigten Zugang **backup@backup.to** (Benutzer-ID `95e15862-b442-4690-bb6f-d621f12917ec`, aktuell Rolle `user`) für die Wiederherstellung verwenden und ihm im nächsten Umsetzungsschritt die Admin-Rolle zuweisen. Die zuvor genannte Adresse admin@admin.de wird nicht für den neuen Zugang verwendet. Anschließend den geschützten Backup-Import starten; das neue Konto und sein gewähltes Passwort dabei erhalten.
- Die 1.041 alten Auth-Konten und Identitäten aus dem Backup wiederherstellen. Ob die alten Passwörter unverändert funktionieren, wird mit einem wiederhergestellten Konto geprüft.
- Offene historische E-Mail-Warteschlangeneinträge nicht zur erneuten Zustellung freigeben. Bereits gesendete Nachrichten und Protokolle dürfen als historische Daten wiederhergestellt werden.
- Nach dem Import Zeilenzahlen und Stichproben der wichtigsten Beziehungen mit dem Backup-Manifest abgleichen.

### 6. Spätere Änderungen und alte Links

- Den Verlauf nach dem 23.09.2026 auswerten und eindeutig dokumentierte spätere Änderungen kontrolliert nachziehen, zum Beispiel neu angelegte Brandings, ausdrücklich gelöschte Shop-Aufträge und die spätere PointView-Löschung.
- Nur Operationen mit eindeutigem Umfang und eindeutig passenden IDs oder Datensätzen erneut anwenden. Fehlende spätere Daten nicht erfinden; am Ende getrennt auflisten, was wiederhergestellt, nachgezogen oder nicht mehr rekonstruierbar ist.
- Alle aktiven alten Supabase-Links auf **`https://gyybulqjpzkpgqzlntrj.supabase.co`** umstellen: `.env`, Rückfallwerte des öffentlichen Clients und zeitgesteuerte Funktionsaufrufe.
- In importierten Daten mindestens die gefundenen 831 Datei-Links mit den alten Hosts `gzgfyuftjvezqjkosntu` und `laozvnaupdecerpvwzmh` auf die neue Supabase-Adresse umstellen; Pfade und Dateinamen bleiben unverändert. Zusätzlich alle weiteren textuellen URL-Spalten auf alte Supabase-Hosts prüfen.
- Archivierte historische Plan Dokumente nicht umschreiben, da sie keine aktiven Verbindungen darstellen.

### 7. Zeitgesteuerte Abläufe kontrolliert einrichten

- Erst nach Import und Prüfung die vier bisherigen Zeitpläne mit der neuen Funktions-URL und dem neuen Publishable Key anlegen: stündliche Termin-Erinnerungen, SMS-Postfach-Überwachung sowie die zwei saisonalen Zeitpläne für die werktägliche Auftragsverteilung um 08:00 Uhr Berliner Zeit.
- Die SMS-Überwachung läuft einmal pro Minute, also **1.440 Aufrufe pro Tag**; die Termin-Erinnerungen laufen **24-mal pro Tag**.
- Die automatische Auftragsverteilung vorerst nicht aktivieren. Deren Funktion und Zeitpläne werden vorbereitet, die Aktivierung und damit mögliche regelmäßige E-Mails/SMS bleiben eine separate ausdrückliche Freigabe.

### 8. Gesamtprüfung

- Datenbank-Linter ausführen und neue sicherheitsrelevante Befunde beheben; bereits früher vorhandene, nicht verifizierte Hinweise separat ausweisen.
- Generierte Supabase-Typen aktualisieren und die Projektprüfung abwarten.
- Im laufenden Portal prüfen: Admin-Anmeldung, Branding-Übersicht und Branding-Isolation, Mitarbeiter- und Kundenzugriffe, öffentliche Bewerbung und Buchung ohne Sitzung, Vertragsdaten, Aufträge, Idents, Livechat und Datei-Uploads.
- Keine Benachrichtigungsfunktion als „geprüft“ bezeichnen, ohne sie tatsächlich ausgeführt zu haben; externe Versandwege werden nur auf Konfiguration und Fehlerfreiheit ohne echten Versand geprüft.

## Grenzen der Wiederherstellung

- Daten, die nach dem 23.09.2026 entstanden sind, fehlen, sofern sie nicht eindeutig im Verlauf oder in weiteren Exporten dokumentiert sind.
- Hochgeladene Ausweise, Vertrags-PDFs, Chat- und Auftragsanhänge sowie fehlende Logos sind nicht Bestandteil des Backups. Neue Speicher-URLs stellen die Dateien selbst nicht wieder her.
- Ein vollständig identischer Endstand des Portals ist daher nicht möglich; das Backup und die dokumentierten späteren Änderungen begrenzen den Verlust jedoch deutlich.

## Technische Details

- Schemaänderungen erfolgen ausschließlich über neue Migrationen; alte Migrationsdateien und generierte Typen werden nicht manuell überschrieben.
- Speicher-Buckets werden mit dem Storage-Werkzeug angelegt, ihre Policies über Migrationen.
- Der Backup-Import nutzt die vorhandene `admin-backup`-Funktion mit Abhängigkeitsreihenfolge, deaktivierten Triggern während des Imports und Konfliktmodus „nichts überschreiben“.
- Alte Cron-SQL mit früherer Projekt-URL und früherem Schlüssel wird nicht wiederverwendet; die Zeitjobs werden neu mit aktuellen Verbindungswerten erzeugt.
