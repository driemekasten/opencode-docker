FROM debian:trixie-slim

# opencode-Version (npm-Paket @opencode/cli); CI uebergibt die aktuelle Version
ARG OPENCODE_VERSION=latest
# UID/GID des Users im Container (fuer Bind-Mounts muss der Host-Ordner dazu passen)
ARG OPENCODE_UID=1000
ARG OPENCODE_GID=1000

ENV DEBIAN_FRONTEND=noninteractive

# nodejs + npm: nur fuer die Installation (npm-Postinstall waehlt das native Binary)
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git nodejs npm openssh-client \
 && rm -rf /var/lib/apt/lists/*

# Global nach /usr/local, damit Volumes das Binary nicht ueberdecken
RUN npm install -g "@opencode/cli@${OPENCODE_VERSION}" \
 && npm cache clean --force

# Start-Configs (werden beim Containerstart angelegt, falls sie fehlen)
COPY config/global.opencode.jsonc config/work.opencode.jsonc /usr/share/opencode-docker/
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

# Aufraeum-Script (laeuft nie automatisch, nur manuell aufrufen)
COPY opencode-cleanup.sh /usr/local/bin/opencode-cleanup

# Unprivilegierter User; /work = Projekte
RUN groupadd --gid "${OPENCODE_GID}" opencode \
 && useradd --uid "${OPENCODE_UID}" --gid "${OPENCODE_GID}" \
      --create-home --home-dir /home/opencode --shell /bin/bash opencode \
 && mkdir /work \
 && chown opencode:opencode /work

USER opencode
ENV HOME=/home/opencode
WORKDIR /work

EXPOSE 4096

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["serve", "--hostname", "0.0.0.0", "--port", "4096"]
