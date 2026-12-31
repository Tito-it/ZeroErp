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

import uuid
from typing import Any

from django.core.files.uploadedfile import UploadedFile
from django.db import transaction

from apps.anagrafiche.db.soggetti_immagini_repository import SoggettiImmaginiRepository
from apps.core.db.emittente_attivo_repository import EmittenteAttivoRepository
from apps.core.services.error_manager import ErrorManager
from apps.core.services.immagini_conservate import miniatura_conservata, prepara_immagine_caricata
from apps.core.services.parameter_service import ParameterService
from apps.core.services.storage import (
    DocumentStorage,
    cancella_file_orfani,
    get_storage,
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

    # Scopo: l'azienda da cui si entra nell'area clienti, dalla veste della
    #        sessione: `{soggetto_id, nome, immagine_sha256}`, o 404.
    def azienda_della_sessione(self) -> dict[str, Any]:
        azienda = self._repo.get_azienda_della_sessione()
        if azienda is None:
            ErrorManager.raise_error(
                code=E_NOT_FOUND, message="La sessione non ha un'azienda collegata.",
            )
        return azienda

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
        return miniatura_conservata(
            self._storage_factory(), storage_key=riga["storage_key"], sha256=riga["sha256"],
            lato=LATO_MINIATURA, detail=f"soggetto_id={soggetto_id}", etag_noti=etag_noti,
        )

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
        immagine = prepara_immagine_caricata(
            file,
            max_mb=self._params.get_parameter_int(PARAMETRO_PESO_MASSIMO),
            formati=self._repo.list_formati(),
            lato=LATO_CONSERVATO,
            codice_validazione=E_VALIDAZIONE,
            codice_formato=E_FORMATO,
        )
        storage_key = f"soggetti/{soggetto_id}/{uuid.uuid4().hex}.{immagine.estensione}"

        storage = self._storage_factory()
        storage_uri = storage.write(storage_key, immagine.contenuto, content_type=immagine.mime_type)
        try:
            with transaction.atomic():
                chiave_di_prima = self._repo.imposta(
                    soggetto_id, mime_type=immagine.mime_type, file_name=immagine.nome,
                    file_size_bytes=len(immagine.contenuto), storage_key=storage_key,
                    sha256=immagine.sha256,
                )
        except BaseException:
            cancella_file_orfani(storage, [storage_uri], contesto=f"soggetto_id={soggetto_id}")
            raise
        self._cancella_dopo_il_commit(storage, chiave_di_prima, soggetto_id)
        return {"immagine_sha256": immagine.sha256}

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
