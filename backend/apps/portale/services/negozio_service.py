# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il negozio dell'area clienti, lato cliente: legge la forma del corpo e
#        chiama la funzione del DB (brief-negozio-area-clienti §4.5).
# Note: ⛔ Nessun «rifiuta con `E_SHOP_…`» e' scritto qui: i codici li solleva il
#       DB e li traduce il punto comune (`ErrorTranslator`). Qui si rifiuta solo
#       un corpo che non ha la forma giusta (`E_VALIDATION_INPUT`).
# ------------------------------------------------------------

from __future__ import annotations

from datetime import date
from typing import Any

from apps.catalogo.services.articoli_contenuti_service import LATO_MINIATURA
from apps.core.services.immagini_conservate import miniatura_conservata
from apps.core.services.list_helpers import collezione_completa, pagina_con_totale
from apps.core.services.payload_helpers import INTEGER_MAX, NUMERIC_18_6_MAX, PayloadValidator
from apps.core.services.service_errors import E_VALIDATION_INPUT
from apps.core.services.storage import DocumentStorage, get_storage, leggi_da_storage
from apps.portale.db.negozio_repository import NegozioRepository

# I contratti dei corpi: da qui li legge anche lo schema OpenAPI.
CHIAVI_METTI = frozenset({"uom_id", "quantita"})
CHIAVI_CONSEGNA = frozenset({"origine", "indirizzo_id"})
CHIAVI_CONFERMA = frozenset({"carrello_id", "versione", "totale_visto"})

# Le due sedi degli indirizzi (`shop.fn_indirizzi_consegna`, colonna `origine`).
ORIGINI_INDIRIZZO = ("RUOLO", "SOGGETTO")

_v = PayloadValidator(validation_code=E_VALIDATION_INPUT)


class NegozioService:
    """Il negozio come lo usa il cliente."""

    def __init__(
        self, repo: NegozioRepository | None = None, storage: DocumentStorage | None = None,
    ) -> None:
        self._repo = repo or NegozioRepository()
        self._storage_factory = (lambda: storage) if storage is not None else get_storage

    # Scopo: i clienti fra cui scegliere per chi si compra.
    def list_clienti(self) -> dict[str, Any]:
        return collezione_completa(self._repo.list_clienti())

    # Scopo: le categorie con cui filtrare il catalogo.
    def list_categorie(self, cliente_id: int) -> dict[str, Any]:
        return collezione_completa(self._repo.list_categorie(cliente_id))

    # Scopo: gli indirizzi di consegna fra cui scegliere.
    def list_indirizzi_consegna(self, cliente_id: int) -> dict[str, Any]:
        return collezione_completa(self._repo.list_indirizzi_consegna(cliente_id))

    # Scopo: una pagina del catalogo.
    def list_catalogo(
        self, cliente_id: int, *, ricerca: str | None, categoria_id: int | None,
        limit: int, offset: int,
    ) -> dict[str, Any]:
        return pagina_con_totale(*self._repo.list_catalogo(
            cliente_id, ricerca=ricerca, categoria_id=categoria_id, limit=limit, offset=offset,
        ))

    # Scopo: la scheda di un articolo.
    def get_articolo(self, cliente_id: int, articolo_id: str) -> dict[str, Any]:
        return self._repo.get_articolo(cliente_id, articolo_id)

    # Scopo: il carrello aperto del cliente.
    def get_carrello(self, cliente_id: int) -> dict[str, Any]:
        return self._repo.get_carrello(cliente_id)

    # Scopo: una pagina di «I miei ordini», con la data nel periodo.
    def list_ordini(
        self, *, limit: int, offset: int, dal: date | None = None, al: date | None = None,
    ) -> dict[str, Any]:
        return pagina_con_totale(
            *self._repo.list_ordini(limit=limit, offset=offset, dal=dal, al=al),
        )

    # Scopo: le forniture della persona, con la consegna abituale e la
    #        fatturazione. Anche quelle a negozio chiuso.
    def list_forniture(self) -> dict[str, Any]:
        return collezione_completa(self._repo.list_forniture())

    # Scopo: l'immagine di un articolo che il cliente vede: la miniatura della
    #        griglia, oppure (`intera`) il file conservato, per la scheda.
    # ⛔ Il DB si chiede PRIMA di confrontare l'`ETag`: l'immagine di un articolo
    #    uscito dalla vetrina non risponde «non modificata».
    def immagine(
        self, cliente_id: int, immagine_id: int, *, intera: bool = False,
        etag_noti: list[str] | None = None,
    ) -> dict[str, Any]:
        riga = self._repo.get_immagine(cliente_id, immagine_id)
        detail = f"cliente_id={cliente_id} immagine_id={immagine_id}"
        if not intera:
            return miniatura_conservata(
                self._storage_factory(), storage_key=riga["storage_key"], sha256=riga["sha256"],
                lato=LATO_MINIATURA, detail=detail, etag_noti=etag_noti,
            )
        etag = f'"{riga["sha256"]}"'
        if etag in (etag_noti or []):
            return {"etag": etag, "file_bytes": None, "mime_type": None}
        contenuto = leggi_da_storage(
            self._storage_factory(), riga["storage_key"],
            message="Errore lettura dell'immagine dallo storage.", detail=detail,
        )
        return {"etag": etag, "file_bytes": contenuto, "mime_type": riga["mime_type"]}

    # Scopo: il PDF di un ordine del cliente. ⛔ Non lo produce: se non c'e'
    #        ancora il DB lo dice (`E_SHOP_PDF_NON_DISPONIBILE`).
    def ordine_pdf(self, ordine_id: int) -> dict[str, Any]:
        return self._file(self._repo.get_ordine_pdf(ordine_id), f"ordine_id={ordine_id}")

    # Scopo: il PDF di una fattura del cliente, dopo l'invio allo SDI.
    def fattura_pdf(self, fattura_id: int) -> dict[str, Any]:
        return self._file(self._repo.get_fattura_pdf(fattura_id), f"fattura_id={fattura_id}")

    # Scopo: il contenuto di un file che il DB ha concesso, per lo scarico.
    def _file(self, riga: dict[str, Any], detail: str) -> dict[str, Any]:
        contenuto = leggi_da_storage(
            self._storage_factory(), riga["storage_key"],
            message="Errore lettura file documento dallo storage.", detail=detail,
        )
        return {
            "file_bytes": contenuto, "file_name": riga["file_name"], "mime_type": riga["mime_type"],
        }

    # Scopo: il dettaglio di un ordine.
    def get_ordine(self, ordine_id: int) -> dict[str, Any]:
        return self._repo.get_ordine(ordine_id)

    # Scopo: scrive la quantita' di un articolo nel carrello (zero lo toglie).
    #        Senza `uom_id` vale l'unita' predefinita dell'articolo.
    def metti(self, cliente_id: int, articolo_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_METTI)
        return self._repo.carrello_metti(
            cliente_id, articolo_id,
            uom_id=_v.optional_positive_int(payload, "uom_id"),
            quantita=_v.require_decimal(payload, "quantita", max_value=NUMERIC_18_6_MAX),
        )

    # Scopo: sceglie l'indirizzo di consegna.
    def scegli_consegna(self, cliente_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_CONSEGNA)
        return self._repo.carrello_consegna(
            cliente_id,
            origine=_v.require_enum(payload, "origine", allowed=ORIGINI_INDIRIZZO),
            indirizzo_id=_v.require_positive_int(payload, "indirizzo_id"),
        )

    # Scopo: sceglie la consegna abituale di una fornitura, fra gli indirizzi
    #        di `list_indirizzi_consegna`. Rende la fornitura riletta.
    def scegli_consegna_abituale(self, cliente_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_CONSEGNA)
        return self._repo.consegna_abituale_scegli(
            cliente_id,
            origine=_v.require_enum(payload, "origine", allowed=ORIGINI_INDIRIZZO),
            indirizzo_id=_v.require_positive_int(payload, "indirizzo_id"),
        )

    # Scopo: chiede il prezzo di una riga del carrello.
    def chiedi_prezzo(self, cliente_id: int, riga_id: int) -> dict[str, Any]:
        return self._repo.carrello_chiedi_prezzo(cliente_id, riga_id)

    # Scopo: conferma il carrello e ne rende l'ordine.
    # ⭐ `versione` e `totale_visto` sono quelli dell'ultima lettura che il
    #    cliente ha avuto a video: proteggono il contenuto e il prezzo.
    def conferma(self, cliente_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_CONFERMA)
        carrello_id = _v.require_positive_int(payload, "carrello_id")
        versione = _v.require_positive_int(payload, "versione")
        # Oltre il tetto di `integer` il DB non risolverebbe la chiamata (un 500).
        _v.optional_int(payload, "versione", max_val=INTEGER_MAX)
        return self._repo.carrello_conferma(
            cliente_id,
            carrello_id=carrello_id,
            versione=versione,
            totale=_v.require_decimal(payload, "totale_visto"),
        )
