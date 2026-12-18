#!/bin/bash
# opencode-cleanup: raeumt variable opencode-Daten auf.
#
# Geloescht:   Session-Datenbank (inkl. SQLite-Begleitdateien), Logs, Cache
# Unangetastet: Config (~/.config/opencode), Login/Credentials und alles andere
#               im Datenverzeichnis, State
#
# Laeuft nie automatisch. opencode muss dafuer gestoppt sein (die Datenbank wird
# sonst unter dem laufenden Server entfernt).
set -eu

usage() {
  cat <<'EOF'
Aufruf: opencode-cleanup [-n|--dry-run] [-y|--yes]

  -n, --dry-run   nur anzeigen, was geloescht wuerde
  -y, --yes       ohne Rueckfrage loeschen

Im Compose-Setup (Server vorher stoppen):
  docker compose stop
  docker compose run --rm --entrypoint opencode-cleanup opencode
EOF
}

dry=0
yes=0
for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) dry=1 ;;
    -y|--yes) yes=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unbekannte Option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

# Pfade von opencode selbst abfragen; Fallback: XDG-Standard
oc_path() { opencode debug paths "$1" 2>/dev/null || true; }

data=$(oc_path data)
db=$(oc_path db)
log=$(oc_path log)
cache=$(oc_path cache)

data=${data:-${XDG_DATA_HOME:-$HOME/.local/share}/opencode}
db=${db:-$data/opencode.db}
log=${log:-$data/log}
cache=${cache:-${XDG_CACHE_HOME:-$HOME/.cache}/opencode}

# Sicherheitsnetz: nur absolute, nicht-triviale Pfade
for p in "$data" "$db" "$log" "$cache"; do
  case "$p" in
    /|"$HOME"|"$HOME"/) echo "Abbruch: unsicherer Pfad '$p'" >&2; exit 1 ;;
    /*) ;;
    *) echo "Abbruch: kein absoluter Pfad '$p'" >&2; exit 1 ;;
  esac
done

# Zu loeschende Dateien (db + SQLite-Begleitdateien) und Verzeichnisinhalte
files=()
for f in "$db" "$db-wal" "$db-shm" "$db-journal"; do
  [ -e "$f" ] && files+=("$f")
done
dirs=()
for d in "$log" "$cache"; do
  [ -d "$d" ] && [ -n "$(ls -A "$d" 2>/dev/null)" ] && dirs+=("$d")
done

if [ "${#files[@]}" -eq 0 ] && [ "${#dirs[@]}" -eq 0 ]; then
  echo "Nichts zu loeschen."
  exit 0
fi

echo "Wird geloescht:"
for f in "${files[@]}"; do echo "  Datei        $f"; done
for d in "${dirs[@]}";  do echo "  Inhalt von   $d"; done
echo
echo "Bleibt erhalten:"
echo "  Config       $(oc_path config | sed 's/^$/(unbekannt)/')"
echo "  Datenverz.   $data (uebrige Dateien, z. B. Login)"
if [ -d "$data" ]; then
  find "$data" -mindepth 1 -maxdepth 1 \
    ! -path "$db" ! -path "$db-wal" ! -path "$db-shm" ! -path "$db-journal" ! -path "$log" \
    -printf '                 %f\n' 2>/dev/null | sort
fi
echo

if [ "$dry" -eq 1 ]; then
  echo "Dry-run: nichts geloescht."
  exit 0
fi

if [ "$yes" -ne 1 ]; then
  if [ ! -t 0 ]; then
    echo "Keine Eingabe moeglich. Mit --yes ausfuehren." >&2
    exit 1
  fi
  printf 'Wirklich loeschen? [y/N] '
  read -r answer
  case "$answer" in y|Y|j|J) ;; *) echo "Abgebrochen."; exit 1 ;; esac
fi

for f in "${files[@]}"; do rm -f -- "$f"; done
for d in "${dirs[@]}"; do find "$d" -mindepth 1 -delete; done
echo "Fertig."
