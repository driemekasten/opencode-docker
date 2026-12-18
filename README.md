# opencode-docker

opencode als Container (Debian 13 "trixie"), Weboberflaeche per `opencode serve`.
Laeuft als User `opencode` (UID/GID 1000), nicht als root.

## Start

Vorbereitung (`OPENCODE_PASSWORD` in `.env` setzen):

```sh
cp .env.example .env
mkdir -p data/home data/work
sudo chown -R 1000:1000 data
```

Starten:

```sh
docker compose up -d
```

Aufruf: http://127.0.0.1:4096, Benutzer `opencode`, Passwort aus `.env`.

## Volumes

Es werden ausschliesslich Bind-Mounts verwendet.

| Container | Host (Standard) | Inhalt |
|---|---|---|
| `/home/opencode` | `./data/home` | Config, Login, Sessions von opencode |
| `/work` | `./data/work` | Projekte / Arbeitsverzeichnis |

Pfade aenderbar in `.env` (`OPENCODE_HOME_DIR`, `OPENCODE_WORK_DIR`, relativ oder absolut).
Die Host-Ordner muessen UID/GID 1000 gehoeren (`sudo chown -R 1000:1000 ./data`),
sonst kann der Container-User nicht schreiben.

## Config

Beim Containerstart legt `docker-entrypoint.sh` zwei Start-Configs an, **falls noch keine
`opencode.json`/`opencode.jsonc` im jeweiligen Ordner liegt**. Vorhandene Dateien werden nie
ueberschrieben.

| Datei im Container | Host (Standard) | Inhalt |
|---|---|---|
| `/home/opencode/.config/opencode/opencode.jsonc` (global) | `./data/home/.config/opencode/` | schaltet die eingebauten OpenCode-Modelle ab (`policies`, Provider `opencode`) |
| `/work/opencode.jsonc` (work) | `./data/work/` | auskommentiertes Template fuer ein eigenes Modell |

Die Vorlagen liegen in `config/`. Aenderungen an den Dateien unter `data/` gelten ab dem
naechsten Start (`docker compose restart`).

API-Keys gehoeren weder in `.env` noch in die Container-Umgebung (es gibt kein `env_file`);
das Template liest den Key aus einer Datei.

### Eigenes Modell einrichten (Beispiel DeutschlandGPT)

1. Volume-Ordner auf dem Host anlegen und dem Container-User geben (einmalig, vor dem
   ersten Start; entfaellt, wenn schon unter "Start" erledigt):

   ```sh
   mkdir -p data/home/.secrets data/work
   sudo chown -R 1000:1000 data
   ```

2. Key-Datei anlegen. Sie enthaelt nur den Key, eine Zeile, ohne Anfuehrungszeichen und ohne
   Zeilenumbruch am Ende:

   ```sh
   printf '%s' 'DEIN_KEY' | sudo tee data/home/.secrets/deutschlandgpt-key >/dev/null
   sudo chown 1000:1000 data/home/.secrets/deutschlandgpt-key
   sudo chmod 600 data/home/.secrets/deutschlandgpt-key
   ```

   Im Container liegt sie unter `/home/opencode/.secrets/deutschlandgpt-key`
   (`~/.secrets/...` in der Config). Ein falscher Pfad ergibt laut Doku einen leeren Key,
   keine Fehlermeldung.

3. `data/work/opencode.jsonc` (entsteht beim ersten Start) oeffnen: den Block `"providers"` und die Zeile `"model"`
   einkommentieren, hinter der `$schema`-Zeile ein Komma setzen, Modell-IDs und `limit`
   anpassen und den nicht benoetigten Provider (OpenAI- oder Anthropic-kompatibel) loeschen.
   Immer `context` und `output` zusammen setzen.
4. `docker compose restart`.

Existiert `data/work/opencode.jsonc` schon aus einem frueheren Start, wird sie nicht
ueberschrieben. Zum Zuruecksetzen auf die aktuelle Vorlage Datei loeschen und neu starten.

## Aufraeumen (manuell)

Im Image liegt `opencode-cleanup`. Es laeuft nie automatisch. Es loescht die
Session-Datenbank, Logs und Cache; Config, Login und State bleiben erhalten.
Pfade fragt das Script bei `opencode debug paths` ab.

1. opencode stoppen (muss gestoppt sein):

   ```sh
   docker compose stop
   ```

2. Nur anzeigen, was geloescht wuerde:

   ```sh
   docker compose run --rm --entrypoint opencode-cleanup opencode --dry-run
   ```

3. Loeschen (mit Rueckfrage):

   ```sh
   docker compose run --rm --entrypoint opencode-cleanup opencode
   ```

4. Wieder starten:

   ```sh
   docker compose up -d
   ```

## Image

Das GitHub-Actions-Workflow baut das Image und schreibt es nach
`ghcr.io/driemekasten/opencode-docker` (`latest` und Versions-Tag). Lokal bauen:
`docker compose build`. Andere UID/GID: `--build-arg OPENCODE_UID=... --build-arg OPENCODE_GID=...`.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
