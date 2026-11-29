#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
# L'ambiente: il file unico `.env.systemd` (bin/carica-env.sh). Sotto systemd
# l'unità l'ha gia' caricato con `EnvironmentFile=`: rileggerlo da' gli stessi
# valori, e vale anche per l'avvio a mano. Un file ritirato rimasto ferma l'avvio.
# shellcheck source=/dev/null  # bin/carica-env.sh: lo segue chi lancia shellcheck -x
source ./bin/carica-env.sh
carica_env_zeroerp "$PWD" || exit 1

# Modalita` default (compatibile con nginx reverse proxy):
# - bind loopback: 127.0.0.1:8000
# - workers: 3
# Per sviluppo con reload automatico:
#   ZEROERP_GUNICORN_RELOAD=1
# Esempio override systemd:
#   Environment=ZEROERP_GUNICORN_RELOAD=1
#   Environment=ZEROERP_GUNICORN_BIND=127.0.0.1:8000
# Accesso esterno via nginx: https://192.168.X.8/

BIND="${ZEROERP_GUNICORN_BIND:-127.0.0.1:8000}"
WORKERS="${ZEROERP_GUNICORN_WORKERS:-3}"
TIMEOUT="${ZEROERP_GUNICORN_TIMEOUT:-60}"
RELOAD_FLAG=""
if [ "${ZEROERP_GUNICORN_RELOAD:-0}" = "1" ]; then
  RELOAD_FLAG="--reload"
fi

exec .venv/bin/gunicorn zeroerp_backend.wsgi:application \
  --bind "${BIND}" \
  --workers "${WORKERS}" \
  --timeout "${TIMEOUT}" \
  ${RELOAD_FLAG}
