# Die zwei fehlgeschlagenen Tabellen wiederherstellen

## Bestätigte Ursachen

- `public.interview_appointments` ist noch leer. Die Sicherung enthält 2.007 Gespräche, darunter 508 Gruppen mit gleicher Uhrzeit am selben Datum. Die aktuelle Regel `unique_timeslot` verbietet diese Kombination global – ohne Branding oder Slot zu berücksichtigen. Die ursprüngliche Migration vom 08.06.2026 hatte diese Regel bereits entfernt; beim Wiederaufbau wurde sie wieder angelegt.
- `public.sms_templates` enthält acht neu angelegte Standardvorlagen. Die Sicherung enthält 14 Vorlagen mit eindeutigen Ereignistypen, aber anderen IDs. Dadurch kollidieren die Sicherungsvorlagen mit den vorhandenen Ereignistypen. Der Importmodus „Überschreiben“ behandelt bisher nur gleiche IDs, nicht diesen Konflikt.
- Der Import ist teilweise erfolgt: Die Datenbank enthält inzwischen elf Brandings und 5.786 Bewerbungen. Diese vorhandenen Daten bleiben unangetastet.

## Vorgehen

1. Vor dem Nachimport prüfen, ob alle Bewerbungen der 2.007 Gespräche vorhanden sind, und den aktuellen Stand der beiden betroffenen Tabellen sichern.
2. Nur die veraltete globale Regel `unique_timeslot` entfernen. Die Regel für einen Termin je Bewerbung und die bestehende Branding-/Slot-Prüfung bei öffentlichen Buchungen bleiben erhalten. Historische Termine weder verschieben noch aussortieren.
3. Die 2.007 Gespräche gezielt aus der bereits geprüften Sicherung ergänzen. IDs, Bewerbungszuordnung, Datum, Uhrzeit, Status und Slot bleiben exakt erhalten. Den Import ohne Benachrichtigungen und ohne nachträgliche Onboarding-Automatik durchführen.
4. Die SMS-Vorlagen nach `event_type` zusammenführen: Bei den acht vorhandenen Ereignistypen die Texte und Bezeichnungen aus der Sicherung wiederherstellen, dabei ihre aktuellen IDs behalten. Die sechs fehlenden Ereignistypen ergänzen. Die Eindeutigkeitsregel für Ereignistypen bleibt bestehen.
5. Den Backup-Import für SMS-Vorlagen so korrigieren, dass „Ergänzen“ vorhandene Ereignistypen unverändert lässt und „Überschreiben“ deren Inhalte gezielt ersetzt. Konflikte und übersprungene Einträge sollen nachvollziehbar gemeldet werden, statt eine ganze Tabellenportion scheitern zu lassen.
6. Die neue Konfliktbehandlung mit kleinen Tests für beide Modi prüfen. Danach Gesprächs-IDs und Beziehungen gegen die Sicherung vergleichen, alle 14 SMS-Ereignistypen und deren Inhalte prüfen und die Anzeige im Portal kontrollieren.

## Grenzen und Schutzmaßnahmen

- Kein erneuter Gesamtimport und keine Löschung bereits wiederhergestellter Bewerbungen oder Mitarbeiter.
- Keine SMS, E-Mails oder Telegram-Nachrichten versenden; automatische Verteilung ausgeschaltet lassen.
- Falls Bewerbungszuordnungen fehlen, nur diese fehlenden Abhängigkeiten aus der Sicherung ergänzen und anschließend erneut prüfen.

## Technische Details

- Schemaänderung ausschließlich über das Migrationstool: `ALTER TABLE public.interview_appointments DROP CONSTRAINT IF EXISTS unique_timeslot`.
- SMS-Zusammenführung auf dem fachlichen Schlüssel `event_type`, nicht ausschließlich auf `id`; bestehende IDs schützen mögliche Verknüpfungen.
- Wiederherstellung und Vergleich auf die zwei betroffenen Tabellen begrenzen. Fehlende Abhängigkeiten vor dem Schreiben ermitteln.
