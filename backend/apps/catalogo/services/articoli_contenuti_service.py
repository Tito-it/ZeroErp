# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le immagini e i testi di un articolo per l'operatore: elenchi,
#        caricamento, ordine, principale, rimozione
#        (brief-negozio-area-clienti §13.4 richiesta 6).
# Note: ⛔ Chi puo' scrivere lo decidono i verbi. Qui sta cio' che il DB non vede:
#       il file. Si scrive prima del verbo, e quello di un'immagine tolta si
#       cancella dopo il commit.
#       ⭐ Un id di un altro articolo e' «non trovato», come uno che non c'e'.
# ------------------------------------------------------------

from __future__ import annotations

import uuid
from typing import Any

from django.core.files.uploadedfile import UploadedFile
from django.db import transaction

from apps.catalogo.db.articoli_contenuti_repository import ArticoliContenutiRepository
from apps.catalogo.services.catalogo_service import fn_get_articolo
from apps.core.services.error_messages_fallback import USER_MESSAGE_FALLBACK
from apps.core.services.immagini_conservate import miniatura_conservata, prepara_immagine_caricata
from apps.core.services.list_helpers import collezione_completa
from apps.core.services.parameter_service import ParameterService
from apps.core.services.payload_helpers import PayloadValidator
from apps.core.services.service_errors import E_VALIDATION_INPUT
from apps.core.services.storage import DocumentStorage, cancella_file_orfani, get_storage
from apps.core.services.testata_guard import o_not_found

E_FORMATO = "E_ARTICOLO_IMMAGINE_FORMATO_NON_AMMESSO"
E_IMMAGINE = "E_ARTICOLO_IMMAGINE_NON_TROVATA"
E_TESTO = "E_ARTICOLO_TESTO_NON_TROVATO"
PARAMETRO_PESO_MASSIMO = "articolo_immagine_upload_max_mb"

# Lato massimo (px) del file conservato: regge la scheda a tutto schermo.
LATO_CONSERVATO = 1600
# Lato massimo (px) della miniatura: nitida nella griglia e nel drawer.
LATO_MINIATURA = 480
# La misura della colonna (vendite.articoli_descrizioni_aggiuntive.descrizione).
TESTO_MAX = 2000

CHIAVI_ORDINE = frozenset({"immagine_ids", "principale_id"})
CHIAVI_TESTO = frozenset({"descrizione", "ordine", "attivo"})

_v = PayloadValidator(validation_code=E_VALIDATION_INPUT)


class ArticoliContenutiService:
    """Immagini e testi di un articolo."""

    def __init__(
        self,
        repo: ArticoliContenutiRepository | None = None,
        storage: DocumentStorage | None = None,
        params: ParameterService | None = None,
    ) -> None:
        self._repo = repo or ArticoliContenutiRepository()
        self._storage_factory = (lambda: storage) if storage is not None else get_storage
        self._params = params or ParameterService()

    # =================================================================
    # Immagini
    # =================================================================

    # Scopo: le immagini dell'articolo; 404 se l'articolo non c'e'.
    def list_immagini(self, articolo_id: str) -> dict[str, Any]:
        fn_get_articolo(articolo_id)
        return collezione_completa(self._repo.list_immagini(articolo_id))

    # Scopo: la miniatura PNG di un'immagine.
    def miniatura(
        self, articolo_id: str, immagine_id: int, *, etag_noti: list[str] | None = None,
    ) -> dict[str, Any]:
        riga = self._immagine(articolo_id, immagine_id)
        return miniatura_conservata(
            self._storage_factory(), storage_key=riga["storage_key"], sha256=riga["sha256"],
            lato=LATO_MINIATURA, detail=f"immagine_id={immagine_id}", etag_noti=etag_noti,
        )

    # Scopo: carica un'immagine, in coda alle altre. Rende l'elenco riletto.
    # ⭐ La chiave ha un pezzo casuale: due articoli con la stessa foto hanno due
    #    file, e togliere l'una non rompe l'altra.
    def aggiungi_immagine(self, articolo_id: str, file: UploadedFile | None) -> dict[str, Any]:
        immagine = prepara_immagine_caricata(
            file,
            max_mb=self._params.get_parameter_int(PARAMETRO_PESO_MASSIMO),
            formati=self._repo.list_formati(),
            lato=LATO_CONSERVATO,
            codice_validazione=E_VALIDATION_INPUT,
            codice_formato=E_FORMATO,
        )
        storage_key = f"articoli/{articolo_id}/{uuid.uuid4().hex}.{immagine.estensione}"
        storage = self._storage_factory()
        storage_uri = storage.write(storage_key, immagine.contenuto, content_type=immagine.mime_type)
        try:
            with transaction.atomic():
                self._repo.aggiungi_immagine(
                    articolo_id, mime_type=immagine.mime_type, file_name=immagine.nome,
                    file_size_bytes=len(immagine.contenuto), storage_key=storage_key,
                    sha256=immagine.sha256,
                )
        except BaseException:
            cancella_file_orfani(storage, [storage_uri], contesto=f"articolo_id={articolo_id}")
            raise
        return collezione_completa(self._repo.list_immagini(articolo_id))

    # Scopo: l'ordine di tutte le immagini e la principale.
    def ordina_immagini(self, articolo_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_ORDINE)
        self._repo.ordina_immagini(
            articolo_id,
            _v.interi_positivi(payload.get("immagine_ids"), campo="immagine_ids"),
            _v.optional_positive_int(payload, "principale_id"),
        )
        return collezione_completa(self._repo.list_immagini(articolo_id))

    # Scopo: toglie un'immagine, e il suo file dopo il commit.
    # ⚠️ Lo storage si apre PRIMA del verbo: se non e' configurato l'errore arriva
    #    con la riga ancora al suo posto.
    def togli_immagine(self, articolo_id: str, immagine_id: int) -> dict[str, Any]:
        self._immagine(articolo_id, immagine_id)
        storage = self._storage_factory()
        with transaction.atomic():
            chiave = self._repo.togli_immagine(immagine_id)
            transaction.on_commit(lambda: cancella_file_orfani(
                storage, [storage.build_storage_uri(chiave)], contesto=f"immagine_id={immagine_id} (tolta)",
            ))
        return collezione_completa(self._repo.list_immagini(articolo_id))

    def _immagine(self, articolo_id: str, immagine_id: int) -> dict[str, Any]:
        return o_not_found(
            self._repo.get_immagine(articolo_id, immagine_id),
            code=E_IMMAGINE, message=USER_MESSAGE_FALLBACK[E_IMMAGINE],
            detail=f"articolo_id={articolo_id} immagine_id={immagine_id}",
        )

    # =================================================================
    # Testi
    # =================================================================

    # Scopo: i testi dell'articolo; 404 se l'articolo non c'e'.
    def list_testi(self, articolo_id: str) -> dict[str, Any]:
        fn_get_articolo(articolo_id)
        return collezione_completa(self._repo.list_testi(articolo_id))

    # Scopo: aggiunge un testo, in coda se non si dice l'ordine.
    def aggiungi_testo(self, articolo_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_TESTO)
        self._repo.scrivi_testo(
            articolo_id, None,
            descrizione=_v.require_string(payload, "descrizione", max_len=TESTO_MAX),
            ordine=_v.optional_smallint(payload, "ordine"),
            attivo=_v.optional_bool(payload, "attivo"),
        )
        return collezione_completa(self._repo.list_testi(articolo_id))

    # Scopo: corregge un testo sui soli campi presenti. Il verbo vuole sempre il
    #        testo: quello che c'e', se non cambia.
    def modifica_testo(
        self, articolo_id: str, testo_id: int, payload: dict[str, Any],
    ) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_TESTO)
        _v.require_campi_da_aggiornare(payload)
        attuale = self._testo(articolo_id, testo_id)
        self._repo.scrivi_testo(
            articolo_id, testo_id,
            descrizione=(
                _v.require_string(payload, "descrizione", max_len=TESTO_MAX)
                if "descrizione" in payload else attuale["descrizione"]
            ),
            ordine=_v.optional_smallint(payload, "ordine"),
            attivo=_v.optional_bool(payload, "attivo"),
        )
        return collezione_completa(self._repo.list_testi(articolo_id))

    # Scopo: toglie un testo.
    def togli_testo(self, articolo_id: str, testo_id: int) -> dict[str, Any]:
        self._testo(articolo_id, testo_id)
        self._repo.togli_testo(testo_id)
        return collezione_completa(self._repo.list_testi(articolo_id))

    def _testo(self, articolo_id: str, testo_id: int) -> dict[str, Any]:
        return o_not_found(
            self._repo.get_testo(articolo_id, testo_id),
            code=E_TESTO, message=USER_MESSAGE_FALLBACK[E_TESTO],
            detail=f"articolo_id={articolo_id} testo_id={testo_id}",
        )
