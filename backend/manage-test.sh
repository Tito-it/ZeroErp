#!/usr/bin/env bash
set -euo pipefail

# ------------------------------------------------------------------------------
# Django test wrapper with env loading.
#
# Usage:
# - ./manage-test.sh
#     -> runs full Django test suite
# - ./manage-test.sh apps.vendite.tests
#     -> runs a specific test module/class/test
# - ./manage-test.sh apps.vendite.tests -v 2
#     -> forwards extra manage.py test options
#
#-v 2 è il livello di verbosity (dettaglio output) del test runner Django.
#-v 0: quasi silenzioso
#-v 1: default
#-v 2: più dettagli (nome di ogni test eseguito + stato)   Standard choice
#-v 3: ancora più verboso (debug extra)
# ------------------------------------------------------------------------------

# Always run from backend dir (script directory)
cd "$(dirname "$0")"

# L'ambiente del backend, come manage-env.sh (bin/carica-env.sh).
# shellcheck source=/dev/null  # bin/carica-env.sh: lo segue chi lancia shellcheck -x
source ./bin/carica-env.sh
carica_env_zeroerp "$PWD" || exit 1

# Neutralizza il rate-limit DRF SearchBurstRateThrottle (default 30/min)
# nei test. La cache `LocMemCache` non viene resettata tra SimpleTestCase
# e il counter persiste tra test ravvicinati sullo stesso endpoint
# `is_search_endpoint=True`, causando 429 falsi positivi (audit
# 2026-05-11). Override solo in test, runtime/prod restano a 30/min.
export DJANGO_API_SEARCH_THROTTLE_RATE="100000/min"

# Build test command
if [[ $# -eq 0 ]]; then
  set -- test
else
  TARGET="$1"
  shift
  set -- test "$TARGET" "$@"
fi

# Use venv python if present
if [[ -x "./.venv/bin/python" ]]; then
  exec "./.venv/bin/python" manage.py "$@"
fi

exec python manage.py "$@"
