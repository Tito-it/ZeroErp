#!/usr/bin/env bash
# Wrapper generico per eseguire un management command Django come processo
# headless (systemd oneshot / timer). Speculare a start-gunicorn.sh: carica
# l'ambiente dal file unico `.env.systemd` (bin/carica-env.sh), lo stesso che
# systemd inietta con EnvironmentFile= nell'unit: sotto il timer si rilegge con
# gli stessi valori, e da «Esegui ora» (sottoprocesso del drenatore) o a mano
# vale da solo. Riusabile da qualsiasi worker/cron
# (draina_coda_lavori, draina_coda_stampa, run_fatturazione_batch, ...).
#
# Uso:   bin/run-command.sh <command> [args...]
# Es.:   bin/run-command.sh draina_coda_lavori --limit 200
set -e
cd "$(dirname "$0")/.."
# shellcheck source=/dev/null  # bin/carica-env.sh: lo segue chi lancia shellcheck -x
source ./bin/carica-env.sh
carica_env_zeroerp "$PWD" || exit 1
exec .venv/bin/python manage.py "$@"
