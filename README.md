# opencode-docker

opencode als Container (Debian 13 "trixie"), Weboberflaeche per `opencode serve`.

## Start

```sh
cp .env.example .env     # OPENCODE_PASSWORD setzen
docker compose up -d
```

Aufruf: http://127.0.0.1:4096, Benutzer `opencode`, Passwort aus `.env`.

## Volumes

| Container | Host (Standard) | Inhalt |
|---|---|---|
| `/root` | `./data/root` | Config, Login, Sessions von opencode |
| `/home` | `./data/home` | Projekte / Arbeitsverzeichnis |

Pfade lassen sich in `.env` aendern (`OPENCODE_ROOT_DIR`, `OPENCODE_HOME_DIR`).

## Image

Das GitHub-Actions-Workflow baut das Image und schreibt es nach
`ghcr.io/driemekasten/opencode-docker` (`latest` und Versions-Tag). Lokal bauen:
`docker compose build`.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
