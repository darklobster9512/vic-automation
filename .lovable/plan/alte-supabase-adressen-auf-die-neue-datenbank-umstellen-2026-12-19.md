# Alte Supabase-Adressen auf die neue Datenbank umstellen

## Ausgangslage (geprüft)
- App-Code, Buchungsseiten, Funktionen und Kurzlinks verwenden bereits die neue Adresse `gyybulqjpzkpgqzlntrj`. Alle 4.720 Kurzlinks (auch Terminbuchungen) zeigen auf die Portal-Domains, keiner auf Supabase. Dort ist nichts umzustellen.
- Alte Adressen stehen nur noch in gespeicherten Datei- und Bildlinks: rund 1.900 Vorkommen in 1.562 Datensätzen.
  - Brandings (9): Logo, Favicon, Chat-Avatar, Recruiter-Bild, Projektleiter-Bild, Unterschrift. Diese Bilder erscheinen u. a. auf den Terminbuchungsseiten.
  - Arbeitsverträge (313): Ausweis vorne/hinten, Adressnachweis
  - Chat (629): Anhänge und 2 Nachrichtentexte
  - Auftragsanhänge (534), Support-Anhänge (73), Profilbilder (4)
- Die alten Datenbanken sind nicht mehr erreichbar. In der neuen Datenbank liegen nur 6 neu hochgeladene Bilder. Nach dem Austausch zeigen die Links also auf die richtige Datenbank, die Dateien selbst fehlen dort aber weiterhin, bis sie mit demselben Namen neu hochgeladen werden.

## Umsetzung
1. Vorher-Stand sichern: Alle betroffenen Felder (ID, Spalte, alter Wert) als CSV in deinen Dateien ablegen, damit der Austausch umkehrbar ist.
2. In genau diesen Feldern nur den Adressteil `https://<alt>.supabase.co` durch `https://gyybulqjpzkpgqzlntrj.supabase.co` ersetzen. Dateipfad, Dateiname und Zusätze bleiben gleich. Betroffen sind beide alten Adressen (`dgkailowvrbugapykyan`, `laozvnaupdecerpvwzmh`).
3. Alle Links behalten, auch bei fehlenden Branding-Bildern. Nur die alte Datenbankadresse ersetzen; kein Bildfeld leeren und keine Ersatzbilder erstellen. Fehlende Bilder bleiben bis zur Wiederherstellung der Datei unter demselben Pfad nicht sichtbar. Ein erneuter Upload unter einem anderen Dateinamen erfordert zusätzlich die Zuordnung der neuen Bildadresse. Dokumente von Mitarbeitern werden ebenfalls nie geleert.
4. Kontrolle: erneute Suche über alle Tabellen und Datenbankfunktionen ergibt 0 alte Adressen; Zählung der fehlenden Dateien je Bereich; Terminbuchungsseite und Brandingseite im Browser ansehen.

Keine E-Mails, SMS oder Telegram-Nachrichten, keine neuen Kurzlinks, keine Code-Änderungen nötig.

## Technische Details
- `UPDATE <tabelle> SET <spalte> = regexp_replace(<spalte>, 'https://(dgkailowvrbugapykyan|laozvnaupdecerpvwzmh)\.supabase\.co', 'https://gyybulqjpzkpgqzlntrj.supabase.co', 'g') WHERE <spalte> ~ '(dgkailowvrbugapykyan|laozvnaupdecerpvwzmh)\.supabase\.co'` für: `brandings.logo_url/favicon_url/chat_avatar_url/recruiter_image_url/project_manager_image_url/signature_image_url`, `employment_contracts.id_front_url/id_back_url/proof_of_address_url`, `chat_messages.attachment_url/content`, `order_attachments.file_url`, `support_ticket_messages.attachment_url`, `profiles.avatar_url`.
- Nur die URL-Spalten werden geändert; vorhandene Trigger lösen dabei keine Benachrichtigungen aus. Chat-Updates erzeugen höchstens ein Live-Update im offenen Chatfenster.
- Fehlende Dateien: Abgleich der Pfade gegen `storage.objects` je Bucket.
