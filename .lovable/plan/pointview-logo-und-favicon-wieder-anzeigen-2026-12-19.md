# PointView-Logo und Favicon wieder anzeigen

## Bestätigte Ursache
Die beiden PointView-Dateien sind als PNG-Bilder vorhanden und in den Branding-Einstellungen gespeichert. Die gespeicherten Adressen verwenden jedoch einen öffentlichen Zugriff auf `branding-logos`, während dieser Dateibereich privat ist. Beide Adressen liefern deshalb eine Fehlermeldung statt eines Bildes. Auch die aktuelle Upload-Funktion erzeugt solche öffentlichen Adressen, ohne die Freigabe zu berücksichtigen.

## Umsetzung
1. Einen eigenen öffentlichen Dateibereich ausschließlich für Branding-Logos und Favicons über die Storage API anlegen. Damit sind diese Markenbilder ohne Anmeldung sichtbar, wie für die Anmeldeseite und das Browser-Symbol benötigt. Die bestehenden privaten Dateibereiche und ihre anderen Inhalte bleiben unverändert.
2. Nur die zwei bereits hochgeladenen PointView-Dateien unverändert in diesen Bereich übernehmen und die beiden Bildadressen bei PointView aktualisieren. Kein erneutes Hochladen durch dich erforderlich; keine Änderungen an Bildinhalt, anderen Brandings oder Benachrichtigungen.
3. Den Upload von Logos und Favicons in den Branding-Einstellungen auf diesen dafür vorgesehenen Bereich umstellen. Andere Upload-Arten bleiben unverändert. Bei einem gescheiterten Upload keine erfolgreiche Speicherung melden.
4. Beide Bildadressen auf erfolgreiche Auslieferung als PNG prüfen. Danach Logo und Favicon-Vorschau in den PointView-Einstellungen sowie das Browser-Symbol mit ausgewähltem PointView im Browser prüfen. Verfügbare Tests und die Typenprüfung kontrollieren.

## Technische Details
- Betroffen: `src/pages/admin/AdminBrandingForm.tsx` sowie die beiden PointView-Felder `logo_url` und `favicon_url`.
- Die Anzeige verwendet bereits diese Felder; keine globale Ersetzung des App-Favicons oder fremder Branding-Bilder.
- Upload- und Schreibrechte im neuen Dateibereich auf berechtigte Branding-Verwalter beschränken; öffentliche Sichtbarkeit nur für die dort abgelegten Markenbilder.
- Falls die Umgebung öffentliche Dateibereiche blockiert, keine anderen Dateien freigeben und nicht fälschlich Erfolg melden. Dann die konkrete Sperre prüfen und die erforderliche Freigabe beziehungsweise eine ausschließlich für Branding-Bilder vorgesehene Auslieferung klären, bevor fortgefahren wird.
