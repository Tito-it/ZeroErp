# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'immagine del soggetto: la miniatura da mostrare, il caricamento, la
#        rimozione (brief-db-be-fe-immagine-del-soggetto §4).
# Note: ⛔ Chi puo' cambiarla lo decide il verbo del DB. Qui sta cio' che il DB
#       non vede: il file. Il formato si legge dai byte, l'immagine si riscrive
#       senza metadati, e il file nello storage segue la riga: si scrive prima
#       del verbo, quello sostituito si cancella dopo il commit.
# ------------------------------------------------------------

from __future__ import annotations

import hashlib
import uuid
from typing import Any, NoReturn

from django.core.files.uploadedfile import UploadedFile
from django.db import transaction

from apps.anagrafiche.db.soggetti_immagini_repository import SoggettiImmaginiRepository
from apps.core.db.emittente_attivo_repository import EmittenteAttivoRepository
from apps.core.db.formati_file import estensione_del_formato
from apps.core.services.error_manager import ErrorManager
from apps.core.services.immagini import (
    ImmagineNonLeggibile,
    ImmagineTroppoGrande,
    formato_dai_byte,
    miniatura_png,
    ricodifica,
)
from apps.core.services.parameter_service import ParameterService
from apps.core.services.storage import (
    DocumentStorage,
    cancella_file_orfani,
    get_storage,
    leggi_da_storage,
)

E_VALIDAZIONE = "E_ANAG_VALIDAZIONE"
E_NOT_FOUND = "E_ANAG_NOT_FOUND"
E_FORMATO = "E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO"
PARAMETRO_PESO_MASSIMO = "soggetto_immagine_upload_max_mb"

# Lato massimo (px) del file conservato: basta per ogni uso a video.
LATO_CONSERVATO = 1024
# Lato massimo (px) della miniatura. La barra in alto mostra un logo alto 32 px
# e largo fino a 128: 256 lo tengono nitido su uno schermo ad alta densita'
# anche quando e' molto orizzontale (con 128 un logo 5:1 sarebbe alto 25 px).
LATO_MINIATURA = 256


class SoggettiImmaginiService:
    """Miniatura, caricamento e rimozione dell'immagine di un soggetto."""

    def __init__(
        self,
        repo: SoggettiImmaginiRepository | None = None,
        storage: DocumentStorage | None = None,
        params: ParameterService | None = None,
        emittenti: EmittenteAttivoRepository | None = None,
    ) -> None:
        self._repo = repo or SoggettiImmaginiRepository()
        self._storage_factory = (lambda: storage) if storage is not None else get_storage
        self._params = params or ParameterService()
        self._emittenti = emittenti or EmittenteAttivoRepository()

    # =================================================================
    # Di chi e' l'immagine
    # =================================================================

    # Scopo: il soggetto di chi e' collegato, dalla sessione e mai dalla
    #        richiesta. Senza una veste utilizzabile non c'e' un «io»: 404.
    def soggetto_della_sessione(self) -> str:
        soggetto_id = self._repo.get_soggetto_della_sessione()
        if soggetto_id is None:
            ErrorManager.raise_error(
                code=E_NOT_FOUND, message="La sessione non ha un soggetto collegato.",
            )
        return soggetto_id

    # Scopo: il soggetto di un'azienda nel perimetro di diritto dell'utente.
    #        Fuori perimetro e inesistente danno lo stesso 404.
    def soggetto_dell_azienda(self, auth_user_id: int, emittente_fiscale_id: int) -> str:
        soggetto_id = self._emittenti.get_soggetto_in_perimetro(auth_user_id, emittente_fiscale_id)
        if soggetto_id is None:
            ErrorManager.raise_error(
                code=E_NOT_FOUND, message="Azienda non trovata.",
                detail=f"emittente_fiscale_id={emittente_fiscale_id}",
            )
        return soggetto_id

    # =================================================================
    # Lettura
    # =================================================================

    # Scopo: la miniatura PNG dell'immagine, `{etag, file_bytes, mime_type}`;
    #        `file_bytes` None se il client l'ha gia' (`etag_noti`).
    # ⚠️ La riga si legge PRIMA di confrontare l'`ETag`: e' la RLS a dire se chi
    #    chiede la vede, e un 304 senza controllo direbbe che l'immagine esiste.
    def miniatura(self, soggetto_id: str, *, etag_noti: list[str] | None = None) -> dict[str, Any]:
        riga = self._repo.get(soggetto_id)
        if riga is None:
            ErrorManager.raise_error(
                code=E_NOT_FOUND, message="Il soggetto non ha un'immagine.",
                detail=f"soggetto_id={soggetto_id}",
            )
        etag = f'"{riga["sha256"]}-{LATO_MINIATURA}"'
        if etag in (etag_noti or []):
            return {"etag": etag, "file_bytes": None, "mime_type": None}
        contenuto = leggi_da_storage(
            self._storage_factory(), riga["storage_key"],
            message="Errore lettura dell'immagine dallo storage.",
            detail=f"soggetto_id={soggetto_id}",
        )
        try:
            miniatura = miniatura_png(contenuto, lato=LATO_MINIATURA)
        except ImmagineNonLeggibile as exc:
            # Il file l'ha scritto `imposta`: se non si legge e' un guasto
            # dello storage, non un dato di chi chiama.
            ErrorManager.raise_error(
                code="E_DOCUMENTI_STORAGE_FAILED",
                message="L'immagine salvata non si legge.",
                detail=f"soggetto_id={soggetto_id} {exc}",
            )
        return {"etag": etag, "file_bytes": miniatura, "mime_type": "image/png"}

    # =================================================================
    # Scrittura
    # =================================================================

    # Scopo: carica o sostituisce l'immagine. Ritorna l'impronta nuova.
    #        Ordine: file nello storage → verbo → commit → via il file di
    #        prima. Se il verbo rifiuta, o il commit fallisce, si cancella il
    #        file appena scritto.
    # ⭐ La chiave ha un pezzo casuale: due soggetti con lo stesso file non la
    #    condividono, e ricaricare lo stesso file non riscrive quello che si sta
    #    per cancellare (il verbo rifiuta la chiave ripetuta).
    def imposta(self, soggetto_id: str, file: UploadedFile | None) -> dict[str, Any]:
        contenuto, mime_type, estensione, nome = self._prepara(file)
        sha256 = hashlib.sha256(contenuto).hexdigest()
        storage_key = f"soggetti/{soggetto_id}/{uuid.uuid4().hex}.{estensione}"

        storage = self._storage_factory()
        storage_uri = storage.write(storage_key, contenuto, content_type=mime_type)
        try:
            with transaction.atomic():
                chiave_di_prima = self._repo.imposta(
                    soggetto_id, mime_type=mime_type, file_name=nome,
                    file_size_bytes=len(contenuto), storage_key=storage_key, sha256=sha256,
                )
        except BaseException:
            cancella_file_orfani(storage, [storage_uri], contesto=f"soggetto_id={soggetto_id}")
            raise
        self._cancella_dopo_il_commit(storage, chiave_di_prima, soggetto_id)
        return {"immagine_sha256": sha256}

    # Scopo: toglie l'immagine; ripeterlo non e' un errore.
    # ⚠️ Lo storage si apre PRIMA del verbo: se non e' configurato l'errore
    #    arriva con la riga ancora al suo posto, non dopo averla tolta.
    def togli(self, soggetto_id: str) -> dict[str, Any]:
        storage = self._storage_factory()
        with transaction.atomic():
            chiave = self._repo.togli(soggetto_id)
        self._cancella_dopo_il_commit(storage, chiave, soggetto_id)
        return {"immagine_sha256": None}

    # Scopo: cancella il file che nessuna riga nomina piu', a commit avvenuto:
    #        prima, un rollback lascerebbe una riga senza il suo file.
    @staticmethod
    def _cancella_dopo_il_commit(
        storage: DocumentStorage, chiave: str | None, soggetto_id: str,
    ) -> None:
        if chiave is None:
            return
        transaction.on_commit(lambda: cancella_file_orfani(
            storage, [storage.build_storage_uri(chiave)],
            contesto=f"soggetto_id={soggetto_id} (sostituito o tolto)",
        ))

    # Scopo: il rifiuto di un'immagine con troppi pixel, che si puo' scoprire
    #        leggendo la testata o riscrivendola.
    @staticmethod
    def _rifiuta_troppi_pixel(exc: ImmagineTroppoGrande) -> NoReturn:
        ErrorManager.raise_error(
            code=E_VALIDAZIONE, fields=("file",),
            message="L'immagine ha troppi pixel: ridurla e caricarla di nuovo.",
            detail=str(exc),
        )

    # Scopo: controlla il file in arrivo e lo riscrive. Ritorna `(byte, MIME,
    #        estensione, nome)` del file da conservare.
    # ⛔ Il formato lo dicono i BYTE; il tipo dichiarato serve solo a nominare,
    #    nel rifiuto, un file che non e' un'immagine a punti (un SVG).
    def _prepara(self, file: UploadedFile | None) -> tuple[bytes, str, str, str]:
        if file is None or not file.size:
            ErrorManager.raise_error(
                code=E_VALIDAZIONE, message="Scegliere il file dell'immagine.", fields=("file",),
            )
        nome = file.name or "immagine"
        max_mb = self._params.get_parameter_int(PARAMETRO_PESO_MASSIMO)
        # Prima di leggerlo: un file enorme non deve entrare in memoria.
        if file.size > max_mb * 1024 * 1024:
            ErrorManager.raise_error(
                code=E_VALIDAZIONE, fields=("file",),
                message=f"Il file è troppo grande: il limite è {max_mb} MB.",
                detail=f"size_bytes={file.size}",
            )
        originale = file.read()
        try:
            mime_type = formato_dai_byte(originale)
        except ImmagineTroppoGrande as exc:
            self._rifiuta_troppi_pixel(exc)
        formati = self._repo.list_formati()
        estensione = estensione_del_formato(formati, mime_type) if mime_type else None
        if mime_type is None or estensione is None:
            formato = mime_type or file.content_type or "sconosciuto"
            ErrorManager.raise_error(
                code=E_FORMATO, fields=("file",),
                message=f"Il file {nome} non si carica: il formato {formato} non è ammesso per un'immagine.",
            )
        try:
            contenuto = ricodifica(originale, lato=LATO_CONSERVATO)
        except ImmagineTroppoGrande as exc:
            self._rifiuta_troppi_pixel(exc)
        except ImmagineNonLeggibile as exc:
            ErrorManager.raise_error(
                code=E_VALIDAZIONE, fields=("file",),
                message=f"Il file {nome} è rovinato: l'immagine non si legge.",
                detail=str(exc),
            )
        return contenuto, mime_type, estensione, nome
