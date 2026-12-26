#!/bin/sh
set -eu

if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 is required to serve this local demo." >&2
  exit 1
fi

printf '%s\n' 'Serving Eye on U locally at http://127.0.0.1:8080 (Ctrl-C to stop).'
exec python3 -m http.server 8080 --bind 127.0.0.1
