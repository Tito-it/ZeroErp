# shellcheck shell=bash  # libreria inclusa con `source`, non si esegue da sola
# ------------------------------------------------------------
# Scopo: L'ESITO DI OGNI VERIFICA degli smoke bash, in un posto solo: i colori,
#        i contatori (PASS, FAIL, SKIP, WARN) e le righe `OK`, `FAIL`, `SKIP`,
#        `WARN`, `---`.
#        Uso: source "$(dirname "${BASH_SOURCE[0]}")/_smoke_log.sh"
#        (da `archive/`: ".../../_smoke_log.sh").
#        ⭐ Regola del 2 (ok Tid, 2026-11-28): erano copiate in 35 smoke, con
#        tre varianti dei contatori, due etichette per `log_info` e due
#        `log_fail` che stampavano anche il corpo della risposta.
#
# ⛔ `log_ok` (e le altre) FINISCONO CON `echo`, e non e' un dettaglio. La
#    forma degli smoke e' `[[ cond ]] && log_ok "…" || log_fail "…"`: se
#    `log_ok` ritornasse 1, partirebbe anche `log_fail`, e ogni verifica
#    riuscita conterebbe anche come fallita. `((PASS++))` ritorna 1 quando PASS
#    vale 0: per questo il conteggio si fa con l'assegnazione aritmetica.
#    Lo presidia scripts/check_shellcheck_baseline.py (SC2015 spento in
#    `.shellcheckrc` per questa ragione).
#
# ⛔ La riga del fallimento comincia con `FAIL ` (dopo gli spazi e i colori):
#    e' cosi' che scripts/smoke-baseline.sh riconosce un'ASSERZIONE fallita.
#
# Il corpo della risposta nei fallimenti: chi lo vuole mette
# SMOKE_FAIL_MOSTRA_CORPO=1, e `log_fail` stampa i primi 400 caratteri di
# `LAST_BODY` quando c'e'.
# ------------------------------------------------------------

# Usati dagli smoke che includono la libreria, non qui.
# shellcheck disable=SC2034
RED='\033[0;31m'
# shellcheck disable=SC2034
GREEN='\033[0;32m'
# shellcheck disable=SC2034
YELLOW='\033[1;33m'
# shellcheck disable=SC2034
BLUE='\033[0;34m'
# shellcheck disable=SC2034
NC='\033[0m'

# I contatori partono da zero, a meno che lo smoke non li abbia gia' impostati.
PASS=${PASS:-0}
FAIL=${FAIL:-0}
SKIP=${SKIP:-0}
WARN=${WARN:-0}

log_ok()   { PASS=$((PASS + 1)); echo -e "  ${GREEN}OK${NC}  $1"; }
log_skip() { SKIP=$((SKIP + 1)); echo -e "  ${YELLOW}SKIP${NC} $1"; }
log_warn() { WARN=$((WARN + 1)); echo -e "  ${YELLOW}WARN${NC} $1"; }
log_info() { echo -e "  ${YELLOW}---${NC} $1"; }

log_fail() {
  FAIL=$((FAIL + 1))
  echo -e "  ${RED}FAIL${NC} $1"
  if [[ "${SMOKE_FAIL_MOSTRA_CORPO:-0}" == "1" && -n "${LAST_BODY:-}" ]]; then
    echo "       Body: $(echo "$LAST_BODY" | head -c 400)"
  fi
  return 0
}
