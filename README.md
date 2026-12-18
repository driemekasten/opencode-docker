# opencode-docker

opencode als Container (Debian 13 "trixie"), Weboberflaeche per `opencode serve`.
Laeuft als User `opencode` (UID/GID 1000), nicht als root.

## Start

```sh
cp .env.example .env     # OPENCODE_PASSWORD setzen
docker compose up -d
```

Aufruf: http://127.0.0.1:4096, Benutzer `opencode`, Passwort aus `.env`.

## Volumes

| Container | Standard | Inhalt |
|---|---|---|
| `/home/opencode` | Volume `opencode-home` | Config, Login, Sessions von opencode |
| `/work` | Volume `opencode-work` | Projekte / Arbeitsverzeichnis |

Host-Ordner statt benannter Volumes: in `.env` `OPENCODE_HOME_DIR` bzw.
`OPENCODE_WORK_DIR` auf einen Pfad setzen (`./data/...` oder absolut) und die Ordner
auf UID/GID 1000 setzen: `sudo chown -R 1000:1000 ./data`.

## Image

Das GitHub-Actions-Workflow baut das Image und schreibt es nach
`ghcr.io/driemekasten/opencode-docker` (`latest` und Versions-Tag). Lokal bauen:
`docker compose build`. Andere UID/GID: `--build-arg OPENCODE_UID=... --build-arg OPENCODE_GID=...`.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
