# opencode-docker

opencode als Container (Debian 13 "trixie"), Weboberflaeche per `opencode serve`.
Laeuft als User `opencode` (UID/GID 1000), nicht als root.

## Start

```sh
cp .env.example .env     # OPENCODE_PASSWORD setzen
mkdir -p data/home data/work && sudo chown -R 1000:1000 data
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

## Aufraeumen (manuell)

Im Image liegt `opencode-cleanup`. Es laeuft nie automatisch. Es loescht die
Session-Datenbank, Logs und Cache; Config, Login und State bleiben erhalten.
Pfade fragt das Script bei `opencode debug paths` ab.

```sh
docker compose stop                     # opencode muss gestoppt sein
docker compose run --rm --entrypoint opencode-cleanup opencode --dry-run   # nur anzeigen
docker compose run --rm --entrypoint opencode-cleanup opencode             # loeschen (mit Rueckfrage)
docker compose up -d
```

## Image

Das GitHub-Actions-Workflow baut das Image und schreibt es nach
`ghcr.io/driemekasten/opencode-docker` (`latest` und Versions-Tag). Lokal bauen:
`docker compose build`. Andere UID/GID: `--build-arg OPENCODE_UID=... --build-arg OPENCODE_GID=...`.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
