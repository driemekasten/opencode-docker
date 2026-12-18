FROM debian:trixie-slim

# opencode-Version (npm-Paket @opencode/cli); CI uebergibt die aktuelle Version
ARG OPENCODE_VERSION=latest

ENV DEBIAN_FRONTEND=noninteractive

# nodejs + npm: nur fuer die Installation (npm-Postinstall waehlt das native Binary)
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git nodejs npm openssh-client \
 && rm -rf /var/lib/apt/lists/*

# Global nach /usr/local, damit ein Volume auf /root das Binary nicht ueberdeckt
RUN npm install -g "@opencode/cli@${OPENCODE_VERSION}" \
 && npm cache clean --force

# Projekte liegen unter /home
WORKDIR /home

EXPOSE 4096

ENTRYPOINT ["opencode"]
CMD ["serve", "--hostname", "0.0.0.0", "--port", "4096"]
