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

from typing import Any

from apps.core.services.list_helpers import collezione_completa, pagina_con_totale
from apps.core.services.payload_helpers import INTEGER_MAX, NUMERIC_18_6_MAX, PayloadValidator
from apps.core.services.service_errors import E_VALIDATION_INPUT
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

    def __init__(self, repo: NegozioRepository | None = None) -> None:
        self._repo = repo or NegozioRepository()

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

    # Scopo: una pagina di «I miei ordini».
    def list_ordini(self, *, limit: int, offset: int) -> dict[str, Any]:
        return pagina_con_totale(*self._repo.list_ordini(limit=limit, offset=offset))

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
