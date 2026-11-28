#!/usr/bin/env bash
# ------------------------------------------------------------
# Scopo: installa shellcheck nella versione del progetto
#        (scripts/shellcheck-versione.env) in tools/shellcheck/<versione>/,
#        dall'archivio ufficiale, verificandone lo SHA-256. Lo usa la CI; a mano
#        serve solo se lo shellcheck di sistema e' di un'altra versione.
# Uso:   scripts/installa-shellcheck.sh        → stampa il percorso del binario
# ------------------------------------------------------------
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# shellcheck source=/dev/null  # scripts/shellcheck-versione.env
source "$SCRIPT_DIR/shellcheck-versione.env"

if [[ -z "${SHELLCHECK_SHA256:-}" ]]; then
  echo "ERRORE: SHELLCHECK_SHA256 vuoto in scripts/shellcheck-versione.env." >&2
  echo "        Si scrive una volta, dall'archivio ufficiale della versione $SHELLCHECK_VERSION." >&2
  exit 1
fi

DEST="$REPO_ROOT/tools/shellcheck/$SHELLCHECK_VERSION"
BIN="$DEST/shellcheck"
if [[ -x "$BIN" ]]; then
  echo "$BIN"
  exit 0
fi

ARCHIVIO="shellcheck-v${SHELLCHECK_VERSION}.linux.x86_64.tar.xz"
URL="https://github.com/koalaman/shellcheck/releases/download/v${SHELLCHECK_VERSION}/${ARCHIVIO}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

curl -sSfL -o "$TMP/$ARCHIVIO" "$URL"
echo "${SHELLCHECK_SHA256}  $TMP/$ARCHIVIO" | sha256sum -c --quiet - || {
  echo "ERRORE: lo SHA-256 dell'archivio non e' quello di scripts/shellcheck-versione.env." >&2
  exit 1
}
tar -xJf "$TMP/$ARCHIVIO" -C "$TMP"
mkdir -p "$DEST"
install -m 755 "$TMP/shellcheck-v${SHELLCHECK_VERSION}/shellcheck" "$BIN"
echo "$BIN"
