# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Un'immagine che si carica e si conserva, dal file in arrivo alla
#        miniatura (regola del 2, ok Tid 2026-12-30): l'immagine del soggetto e
#        quelle dell'articolo fanno le stesse due cose, e le facevano in due.
#        `prepara_immagine_caricata` controlla e riscrive il file;
#        `miniatura_conservata` lo rilegge dallo storage e lo riduce.
# Note: ⛔ Qui non c'e' un permesso, e non si scrive niente: chi puo' lo dicono i
#       verbi del DB, e il file nello storage lo scrive chi chiama. I codici
#       d'errore del dominio li passa il chiamante.
# ------------------------------------------------------------

from __future__ import annotations

import hashlib
from dataclasses import dataclass
from typing import Any, NoReturn

from django.core.files.uploadedfile import UploadedFile

from apps.core.db.formati_file import estensione_del_formato
from apps.core.services.error_manager import ErrorManager
from apps.core.services.immagini import (
    ImmagineNonLeggibile,
    ImmagineTroppoGrande,
    formato_dai_byte,
    miniatura_png,
    ricodifica,
)
from apps.core.services.storage import DocumentStorage, leggi_da_storage


@dataclass(frozen=True)
class ImmagineCaricata:
    """Il file da conservare: gia' riscritto, senza metadati."""

    contenuto: bytes
    mime_type: str
    estensione: str
    nome: str
    sha256: str


# Scopo: controlla il file in arrivo e lo riscrive, col lato al massimo `lato`.
#        `formati`: i formati ammessi, dal vocabolario del dominio
#        (`[{mime_type, estensione}]`). Ogni rifiuto porta il campo `file`.
# ⛔ Il formato lo dicono i BYTE; il tipo dichiarato serve solo a nominare, nel
#    rifiuto, un file che non e' un'immagine a punti (un SVG).
def prepara_immagine_caricata(
    file: UploadedFile | None,
    *,
    max_mb: int,
    formati: list[dict[str, Any]],
    lato: int,
    codice_validazione: str,
    codice_formato: str,
) -> ImmagineCaricata:
    if file is None or not file.size:
        ErrorManager.raise_error(
            code=codice_validazione, message="Scegliere il file dell'immagine.", fields=("file",),
        )
    nome = file.name or "immagine"
    # Prima di leggerlo: un file enorme non deve entrare in memoria.
    if file.size > max_mb * 1024 * 1024:
        ErrorManager.raise_error(
            code=codice_validazione, fields=("file",),
            message=f"Il file è troppo grande: il limite è {max_mb} MB.",
            detail=f"size_bytes={file.size}",
        )
    originale = file.read()
    try:
        mime_type = formato_dai_byte(originale)
    except ImmagineTroppoGrande as exc:
        _rifiuta_troppi_pixel(exc, codice_validazione)
    estensione = estensione_del_formato(formati, mime_type) if mime_type else None
    if mime_type is None or estensione is None:
        formato = mime_type or file.content_type or "sconosciuto"
        ErrorManager.raise_error(
            code=codice_formato, fields=("file",),
            message=f"Il file {nome} non si carica: il formato {formato} non è ammesso per un'immagine.",
        )
    try:
        contenuto = ricodifica(originale, lato=lato)
    except ImmagineTroppoGrande as exc:
        _rifiuta_troppi_pixel(exc, codice_validazione)
    except ImmagineNonLeggibile as exc:
        ErrorManager.raise_error(
            code=codice_validazione, fields=("file",),
            message=f"Il file {nome} è rovinato: l'immagine non si legge.",
            detail=str(exc),
        )
    return ImmagineCaricata(
        contenuto=contenuto, mime_type=mime_type, estensione=estensione, nome=nome,
        sha256=hashlib.sha256(contenuto).hexdigest(),
    )


# Scopo: il rifiuto di un'immagine con troppi pixel, che si puo' scoprire
#        leggendo la testata o riscrivendola.
def _rifiuta_troppi_pixel(exc: ImmagineTroppoGrande, codice: str) -> NoReturn:
    ErrorManager.raise_error(
        code=codice, fields=("file",),
        message="L'immagine ha troppi pixel: ridurla e caricarla di nuovo.",
        detail=str(exc),
    )


# Scopo: la miniatura PNG di un'immagine conservata, `{etag, file_bytes,
#        mime_type}` per `risposta_miniatura`; `file_bytes` None se il client
#        l'ha gia' (`etag_noti`). `detail` dice quale file, nei due guasti.
# ⛔ La riga (`storage_key`, `sha256`) la legge il chiamante PRIMA: e' quella
#    lettura a dire se chi chiede vede l'immagine, e un 304 senza controllo
#    direbbe che esiste.
def miniatura_conservata(
    storage: DocumentStorage, *, storage_key: str, sha256: str, lato: int, detail: str,
    etag_noti: list[str] | None = None,
) -> dict[str, Any]:
    etag = f'"{sha256}-{lato}"'
    if etag in (etag_noti or []):
        return {"etag": etag, "file_bytes": None, "mime_type": None}
    contenuto = leggi_da_storage(
        storage, storage_key, message="Errore lettura dell'immagine dallo storage.", detail=detail,
    )
    try:
        miniatura = miniatura_png(contenuto, lato=lato)
    except ImmagineNonLeggibile as exc:
        # Il file l'ha scritto l'applicazione: se non si legge e' un guasto
        # dello storage, non un dato di chi chiama.
        ErrorManager.raise_error(
            code="E_DOCUMENTI_STORAGE_FAILED", message="L'immagine salvata non si legge.",
            detail=f"{detail} {exc}",
        )
    return {"etag": etag, "file_bytes": miniatura, "mime_type": "image/png"}
