# Weiterleitung nach der Anmeldung reparieren

## Bestätigte Ursache

Die Anmeldung von `backup@backup.to` ist erfolgreich. Die aufgezeichneten Anfragen und eine aktuelle Datenabfrage bestätigen zwei Rollen für das Konto: `user` und `admin`.

Die Rollenabfrage in `useUserRole` verwendet `maybeSingle()`, das höchstens einen Datensatz akzeptiert. Bei den zwei Rollen bleibt die ausgewählte Rolle leer. Die Anmeldeseite leitet aber nur weiter, wenn Benutzer und Rolle vorhanden sind. Deshalb erscheint die Erfolgsmeldung, ohne den Adminbereich zu öffnen.

`useAdminPermissions` verwendet dieselbe Einzeldatensatz-Annahme und muss ebenfalls korrigiert werden.

## Umsetzung

1. Alle Rollen des angemeldeten Kontos laden und die wirksame Rolle eindeutig auswählen: `admin` vor `kunde`, dann `caller`, dann `user`. Keine Rollen löschen und keine Rechte in der Datenbank verändern.
2. Während einer neuen Rollenprüfung den Ladestatus aktivieren, den vorherigen Zustand zurücksetzen und verspätete Antworten für ein inzwischen gewechseltes Konto ignorieren.
3. Dieselbe Rollenauswahl für die Admin-Zugriffsprüfung verwenden, damit zusätzliche Mitarbeiterrechte weder Admin- noch Caller-Zugänge falsch einordnen.
4. Die Anmeldeseite erst nach abgeschlossener Rollenprüfung weiterleiten. Bei einem Abfragefehler einen verständlichen Fehler mit Wiederholungsmöglichkeit zeigen, statt kommentarlos auf der Anmeldung zu bleiben.

## Technische Details

- Gemeinsame, testbare Rollenauswahl für `useUserRole` und `useAdminPermissions` verwenden.
- Die vorhandenen Ziele bleiben unverändert: Admin, Kunde und Caller nach `/admin`; Mitarbeiter nach `/mitarbeiter`.
- Bestehende serverseitige Berechtigungen bleiben maßgeblich und unverändert.
- Keine Änderungen am Backup-Import, an Brandings oder an Benachrichtigungen.

## Prüfung

- Tests für die Kombination `user` + `admin`, einzelne Rollen, Caller mit zusätzlicher Mitarbeiterrolle und die eindeutige Priorisierung ergänzen und ausführen.
- Ladezustände, Abfragefehler und Kontowechsel gezielt prüfen.
- Im Browser die Anmeldung und die anschließende Weiterleitung nach `/admin` prüfen. Falls keine nutzbare Testsitzung verfügbar ist, diesen letzten Schritt mit deiner angemeldeten Vorschau bestätigen lassen; kein Passwort im Chat anfordern.
- Abschließend die aktuelle Typenprüfung kontrollieren.

## Ergebnis

`backup@backup.to` wird nach erfolgreicher Anmeldung als Admin erkannt und öffnet den Adminbereich. Beide bestehenden Rollen bleiben erhalten.
