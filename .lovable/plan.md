# Fix: pm2-Prozess "vic-automation" startet nicht (rollup/parseAst-Fehler)

## Ursache
Auf dem Server passen `vite` und `rollup` in `node_modules` nicht zusammen (kaputte/halbe Installation nach dem letzten Update). Dadurch stürzt Vite sofort ab, pm2 startet ihn endlos neu (201 Neustarts, Status "errored"). Am Projektcode muss nichts geändert werden.

## Schritte (auf dem Server ausführen)
```text
pm2 stop vic-automation
cd /root/vic-automation
git pull
rm -rf node_modules package-lock.json bun.lockb
npm cache clean --force
npm install
pm2 restart vic-automation --update-env
pm2 logs vic-automation --lines 20
```
Erfolg: In den Logs steht "VITE ... ready" und "Local: http://localhost:8081/"; `pm2 list` zeigt "online".

Falls der Fehler bleibt: `npm install rollup@^4 --save-dev` und danach erneut `pm2 restart vic-automation`.

## Hinweis
Der Dev-Server ist für den Live-Betrieb anfällig. Stabiler wäre: `npm run build` und `npx vite preview --host 0.0.0.0 --port 8081` als pm2-Befehl.
