#!/usr/bin/env bash
# ------------------------------------------------------------
# Scopo: Il caricamento dell'ambiente del backend, in un posto solo. Si usa con
#        `source`, poi si chiama una delle due funzioni con la cartella
#        `backend/`:
#          - verifica_env_zeroerp DIR → controlla e basta (install-timers);
#          - carica_env_zeroerp DIR   → controlla ed esporta le variabili
#                                       (manage-env, manage-test, i due wrapper
#                                       di bin/, smoke-baseline, testpgtap).
#
# ⭐ UN FILE SOLO: `backend/.env.systemd`, formato `KEY=VALUE` senza `export`.
#    Lo leggono systemd (`EnvironmentFile=`) e bash (`set -a; source`), cioe'
#    il servizio, i timer, i comandi a mano, i test e gli smoke.
#    Fino al 2026-11-28 i file erano tre: `env.sh` (le stesse variabili con
#    `export`, letto dai wrapper DOPO systemd, quindi vinceva in silenzio),
#    `.env.systemd` e `.env` (letto dagli strumenti del DB). Erano gia'
#    divergenti: credenziali degli smoke solo nel primo, limiti di frequenza
#    solo nel secondo, `DJANGO_ALLOWED_HOSTS` vecchio nel terzo, e un valore di
#    `AI_PROVIDER` diverso fra servizio e test.
#
# ⛔ I FILE RITIRATI FERMANO TUTTO. Un `env.sh` o un `.env` rimasti nella
#    cartella vogliono dire che qualcuno li sta ancora curando (o una guida
#    vecchia li ha ricreati): si ferma con il motivo, invece di caricarne uno e
#    ignorare l'altro. Il rimedio e' portarne le variabili in `.env.systemd` e
#    rinominarli in `.env.ritirato-*` (nome che `.gitignore` e gitleaks coprono).
#
# ⛔ LE RIGHE CHE I DUE LETTORI LEGGEREBBERO DIVERSO SI RIFIUTANO:
#    - `export KEY=…`: systemd non la capisce;
#    - un valore con `$`, backtick o barra rovesciata: bash lo espande, systemd
#      no (o al contrario), e servizio e shell vedrebbero due valori diversi.
#    Le virgolette doppie attorno al valore vanno bene a tutti e due.
#    Il messaggio dice il NUMERO DI RIGA, mai il valore: il file e' un segreto.
# ------------------------------------------------------------

# Scopo: i controlli, senza esportare niente. Ritorna 1 con il motivo su stderr.
verifica_env_zeroerp() {
  local dir="$1"
  local file="$dir/.env.systemd"
  local ritirato
  for ritirato in env.sh .env; do
    if [[ -e "$dir/$ritirato" ]]; then
      echo "ERRORE: $dir/$ritirato e' un file d'ambiente ritirato il 2026-11-28." >&2
      echo "        Le variabili stanno in $file: portacele e rinomina il file in" >&2
      echo "        $dir/.env.ritirato-${ritirato#.} (vedi configurazione-django.md)." >&2
      return 1
    fi
  done
  if [[ ! -f "$file" ]]; then
    echo "ERRORE: manca $file. Si crea da $dir/.env.example (installazione.md)." >&2
    return 1
  fi
  local righe
  righe=$(grep -nE '^[[:space:]]*export[[:space:]]' "$file" | cut -d: -f1 | tr '\n' ' ')
  if [[ -n "$righe" ]]; then
    echo "ERRORE: $file ha righe con «export» (righe: $righe): systemd non le legge." >&2
    return 1
  fi
  # I tre caratteri in esadecimale (\x24 = $, \x60 = backtick, \x5c = barra
  # rovesciata): scritti tali e quali dentro gli apici sembrerebbero
  # un'espansione mancata, a chi legge e a shellcheck (SC2016).
  righe=$(grep -nP '^\s*[A-Za-z_]\w*=.*[\x24\x60\x5c]' "$file" | cut -d: -f1 | tr '\n' ' ')
  if [[ -n "$righe" ]]; then
    echo "ERRORE: $file ha valori con \$, backtick o barra rovesciata (righe: $righe):" >&2
    echo "        bash e systemd li leggerebbero in due modi diversi." >&2
    return 1
  fi
  return 0
}

# Scopo: controlla ed esporta le variabili di `.env.systemd` nella shell
#        chiamante. Ritorna 1 (senza esportare niente) se un controllo fallisce.
carica_env_zeroerp() {
  local dir="$1"
  verifica_env_zeroerp "$dir" || return 1
  set -a
  # shellcheck source=/dev/null  # file runtime per-host, non in repo
  source "$dir/.env.systemd"
  set +a
}
