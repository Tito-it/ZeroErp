# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le richieste di prezzo del negozio dal lato dell'operatore: la coda,
#        la risposta, il rifiuto, l'avviso da far ripartire
#        (brief-negozio-area-clienti §4.5, guida negozio-area-clienti §7).
# Note: ⛔ Che cosa si puo' decidere lo dicono i verbi del DB: prezzo maggiore di
#       zero, data non passata, motivo obbligatorio, richiesta ancora in attesa.
#       Qui si legge solo la forma del corpo.
# ------------------------------------------------------------
from __future__ import annotations

from typing import Any

from apps.core.services.list_helpers import pagina_con_totale, validate_enum_param
from apps.core.services.payload_helpers import NUMERIC_18_6_MAX, PayloadValidator
from apps.core.services.service_errors import E_VALIDATION_INPUT
from apps.shop.db.richieste_prezzo_repository import NegozioRichiestePrezzoRepository

# Gli stati di una riga con una richiesta (`shop.fn_carrello_righe_calcolate`).
# `SENZA_PREZZO` non c'e': e' la riga di cui il prezzo non e' stato chiesto.
STATI_RICHIESTA: tuple[str, ...] = (
    "IN_ATTESA", "RISPOSTA", "SCADUTA", "RIFIUTATA", "PRONTA", "NON_ORDINABILE", "NON_VENDIBILE",
)

# L'azione di processo che i tre verbi pretendono
# (`config.azioni_processo.permission_codename`, area `shop`).
AZIONE_RISPONDI_PREZZO = "rispondi_prezzo_negozio"

CHIAVI_RISPOSTA = frozenset({"prezzo", "valido_fino"})
CHIAVI_RIFIUTO = frozenset({"motivo"})

_v = PayloadValidator(validation_code=E_VALIDATION_INPUT)


class NegozioRichiestePrezzoService:
    """La coda delle richieste di prezzo."""

    def __init__(self, repo: NegozioRichiestePrezzoRepository | None = None) -> None:
        self._repo = repo or NegozioRichiestePrezzoRepository()

    # Scopo: Una pagina della coda. `stato` fuori vocabolario e' un 400.
    def list_richieste(self, *, stato: str | None = None, **params: Any) -> dict[str, Any]:
        stato = validate_enum_param(
            stato, allowed=STATI_RICHIESTA, param_name="stato", error_code=E_VALIDATION_INPUT,
            function_name="NegozioRichiestePrezzoService.list_richieste",
        )
        return pagina_con_totale(*self._repo.list_richieste(stato=stato, **params))

    # Scopo: Da' il prezzo chiesto. Vuoti e valori non ammessi li rifiuta il
    #        verbo, col campo; qui solo il prezzo che la colonna non contiene.
    def rispondi(self, riga_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_RISPOSTA)
        self._repo.rispondi(
            riga_id,
            prezzo=_v.optional_decimal(payload, "prezzo", max_value=NUMERIC_18_6_MAX),
            valido_fino=_v.optional_date(payload, "valido_fino"),
        )
        return {"riga_id": riga_id}

    # Scopo: Rifiuta la richiesta; il motivo lo legge il cliente.
    def rifiuta(self, riga_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_RIFIUTO)
        self._repo.rifiuta(riga_id, _v.optional_string(payload, "motivo"))
        return {"riga_id": riga_id}

    # Scopo: Fa ripartire l'avviso per mail della decisione.
    def riparti_avviso(self, riga_id: int) -> dict[str, Any]:
        self._repo.riparti_avviso(riga_id)
        return {"riga_id": riga_id}
