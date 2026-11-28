#!/usr/bin/env bash
# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Bash
# Scopo: Gestisce DJANGO_FIELD_ENCRYPTION_KEYS (le chiavi Fernet dei segreti
#        cifrati nel DB) nel file d'ambiente del backend, `.env.systemd`.
#        Fino al 2026-11-28 i file erano due (`env.sh` per la shell) e lo
#        script li teneva identici: dal file unico c'e' una riga sola da
#        scrivere (bin/carica-env.sh).
#
# Uso: lo script lavora sempre sui file di backend/, da qualunque cartella lo
# si lanci; cambia solo il percorso da scrivere:
#   dalla radice del repo:  backend/scripts/chiave-cifratura-aggiungi.sh
#   da backend/:            scripts/chiave-cifratura-aggiungi.sh
# (sotto, gli esempi sono dalla radice del repo)
#
#   backend/scripts/chiave-cifratura-aggiungi.sh
#       genera una chiave nuova e la mette IN TESTA all'elenco. Se l'elenco
#       non c'e' ancora lo crea (prima installazione, o migrazione del
#       2026-09-28); se c'e', e' il passo 1 di una ROTAZIONE.
#   backend/scripts/chiave-cifratura-aggiungi.sh --togli-vecchie
#       passo 3 della rotazione: tiene solo la prima chiave. Prima verifica
#       (dry-run) che la prima chiave da sola apra TUTTI i segreti del DB.
#
# La procedura completa, e perche' esiste:
#   docs/it/dev/sicurezza-e-qualita-statica.md, «Le chiavi dei dati cifrati».
#   Rotazione: questo script → chiave-cifratura-ricifra.sh → questo script
#   con --togli-vecchie. Dopo ogni modifica: sudo systemctl restart zeroerp-gunicorn
#
# ⛔ Lo script non stampa MAI una chiave. Prima di scrivere salva una copia del
#    file in backend/var/backup-env/ (fuori da git, permessi 600): una chiave
#    persa rende illeggibili i segreti cifrati con lei.
# ------------------------------------------------------------
set -euo pipefail

# Il percorso assoluto dello script, preso PRIMA del `cd`: da li' in poi un
# "$0" relativo non indicherebbe piu' niente (serve a --help).
SELF="$(readlink -f "$0")"
cd "$(dirname "$SELF")/.."   # cartella backend

VAR="DJANGO_FIELD_ENCRYPTION_KEYS"
FILE_ENV=".env.systemd"
PY="./.venv/bin/python"
BACKUP_DIR="var/backup-env"

MODO="aggiungi"
case "${1:-}" in
  "") ;;
  --togli-vecchie) MODO="togli-vecchie" ;;
  -h|--help) sed -n '2,34p' "$SELF"; exit 0 ;;
  *) echo "Opzione sconosciuta: $1 (vedi --help)" >&2; exit 2 ;;
esac

# I controlli del caricatore comune: il file c'e', nessun file ritirato
# (`env.sh`, `.env`) accanto, nessuna riga che systemd e bash leggerebbero diversa.
# shellcheck source=/dev/null  # bin/carica-env.sh: lo segue chi lancia shellcheck -x
source ./bin/carica-env.sh
verifica_env_zeroerp "$PWD" || exit 1
permessi="$(stat -c '%a' "$FILE_ENV")"
if [[ "$permessi" != "600" ]]; then
  echo "⚠️  backend/$FILE_ENV ha permessi $permessi: contiene segreti, dovrebbe essere 600 (chmod 600 $FILE_ENV)."
fi
[[ -x "$PY" ]] || { echo "ERRORE: manca la venv del backend ($PY)." >&2; exit 1; }

# Scopo: il valore della variabile nel file (vuoto se assente). Piu' righe
#        per la stessa variabile sono un errore: quale vale dipende da chi legge.
leggi() {
  local file="$1" righe
  righe="$(grep -cE "^${VAR}=" "$file" || true)"
  if (( righe > 1 )); then
    echo "ERRORE: backend/$file ha $righe righe ${VAR}: lasciarne una sola." >&2
    exit 1
  fi
  sed -nE "s/^${VAR}=\"?([^\"]*)\"?[[:space:]]*$/\1/p" "$file"
}

# Scopo: scrive il valore nel file, sostituendo la riga o aggiungendola in coda.
scrivi() {
  local file="$1" valore="$2"
  if grep -qE "^${VAR}=" "$file"; then
    sed -i -E "s|^${VAR}=.*$|${VAR}=\"${valore}\"|" "$file"
  else
    {
      echo ""
      echo "# Chiavi Fernet dei segreti cifrati nel DB (crypto_service), separate dalla"
      echo "# SECRET_KEY. Cifra la prima, decifrano tutte. Si gestiscono con"
      echo "# backend/scripts/chiave-cifratura-aggiungi.sh, mai a mano."
      echo "${VAR}=\"${valore}\""
    } >> "$file"
  fi
}

# Scopo: copia di sicurezza del file prima di toccarlo.
backup() {
  local stamp
  # I nanosecondi: due giri nello stesso secondo non si sovrascrivono la copia.
  stamp="$(date +%Y%m%d-%H%M%S-%N)"
  mkdir -p "$BACKUP_DIR"
  chmod 700 "$BACKUP_DIR"
  cp -p --no-clobber "$FILE_ENV" "$BACKUP_DIR/${FILE_ENV#.}.$stamp"
  chmod 600 "$BACKUP_DIR/${FILE_ENV#.}.$stamp"
  echo "Copia del file in backend/$BACKUP_DIR/ (${FILE_ENV#.}.$stamp)."
}

conferma() {
  local risposta
  read -r -p "$1 [s/N] " risposta
  [[ "$risposta" == "s" || "$risposta" == "S" ]]
}

attuale="$(leggi "$FILE_ENV")"

# Le chiavi con la stessa regola di `settings.parse_chiavi_cifratura`: spazi ai
# bordi tolti, voci vuote scartate («k1, ,k2,» sono due chiavi, non quattro).
# Da qui in poi l'elenco si riscrive sempre in questa forma pulita.
chiavi=()
IFS=',' read -r -a grezze <<< "$attuale"
for c in "${grezze[@]}"; do
  c="${c//[[:space:]]/}"
  if [[ -n "$c" ]]; then chiavi+=("$c"); fi
done
n_attuali="${#chiavi[@]}"
attuale="$(IFS=','; echo "${chiavi[*]}")"

if [[ "$MODO" == "aggiungi" ]]; then
  if (( n_attuali > 0 )); then
    echo "${VAR} c'e' gia' ($n_attuali chiave/i). Aggiungerne una in testa e' una ROTAZIONE:"
    echo "dopo servono chiave-cifratura-ricifra.sh e poi --togli-vecchie."
    conferma "Aggiungo una chiave nuova in testa?" || { echo "Niente di fatto."; exit 0; }
  fi
  nuova="$("$PY" -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())')"
  valore="$nuova${attuale:+,$attuale}"
  backup
  scrivi "$FILE_ENV" "$valore"
  echo "✅ Chiave nuova in testa: ora ${VAR} ha $((n_attuali + 1)) chiave/i."
  echo "Prossimo passo:"
  if (( n_attuali == 0 )); then
    echo "  backend/scripts/chiave-cifratura-ricifra.sh --migrazione   (segreti cifrati prima del 2026-09-28)"
  else
    echo "  backend/scripts/chiave-cifratura-ricifra.sh"
  fi
  echo "  poi: sudo systemctl restart zeroerp-gunicorn"
  exit 0
fi

# --- --togli-vecchie ---
if (( n_attuali <= 1 )); then
  echo "${VAR} ha $n_attuali chiave: non c'e' niente da togliere."
  exit 0
fi
prima="${chiavi[0]}"
echo "Verifico che la sola prima chiave apra tutti i segreti del DB (dry-run)..."
if ! (
  carica_env_zeroerp "$PWD" || exit 1
  export "${VAR}=${prima}"
  "$PY" manage.py ricifra_campi_cifrati --dry-run
); then
  echo "ERRORE: con la sola prima chiave qualche segreto non si apre." >&2
  echo "        Lanciare prima backend/scripts/chiave-cifratura-ricifra.sh. Niente e' stato toccato." >&2
  exit 1
fi
conferma "Tolgo le $((n_attuali - 1)) chiave/i vecchie e tengo solo la prima?" || { echo "Niente di fatto."; exit 0; }
backup
scrivi "$FILE_ENV" "$prima"
echo "✅ ${VAR} ha ora una sola chiave."
echo "Prossimo passo: sudo systemctl restart zeroerp-gunicorn"
