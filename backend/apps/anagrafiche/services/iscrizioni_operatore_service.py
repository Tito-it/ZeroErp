# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La coda delle domande d'iscrizione per l'operatore (R-B6-1 del
#        brief-db-accessi-area-clienti, §5.15.18): la lista, il dettaglio, e
#        le due decisioni. L'approvazione, quando la veste nasce spenta,
#        manda l'invito della veste che c'e' (Q-BE-B6-1: il BB
#        `InvitoVeste.invita`, terzo consumatore).
# Note: ⛔ Il BE trasporta: perimetro, livello, stato della domanda e cosa
#       nasce sono dei verbi del DB. Qui si sceglie solo SE mandare l'invito,
#       e lo dice il verbo (`serve_invito`).
# ------------------------------------------------------------
from __future__ import annotations

import logging
from typing import Any

from apps.anagrafiche.db.iscrizioni_operatore_repository import (
    STATI_ISCRIZIONE,
    IscrizioniOperatoreRepository,
)
from apps.anagrafiche.error_codes import E_ANAG_VALIDAZIONE
from apps.core.db.auth_repository import AuthRepository
from apps.core.services.auth_constants import RUOLO_APPLICATIVO_CLIENTE
from apps.core.services.email_service import EmailDispatchService
from apps.core.services.error_manager import ErrorManager
from apps.core.services.invito_veste import (
    InvitoVeste,
    VesteDaInvitare,
    maschera_email,
    porta_della_veste,
)
from apps.core.services.list_helpers import validate_enum_param
from apps.core.services.payload_helpers import PayloadValidator
from apps.portale.services.invito_portale_service import entita_cliente

# Il log della decisione e dell'invito: lo stesso degli altri inviti.
logger = logging.getLogger("security")

_FN = "IscrizioniOperatoreService"
E_ISCRIZIONE_NON_TROVATA = "E_ISCRIZIONE_NON_TROVATA"


class IscrizioniOperatoreService:
    """Le domande d'iscrizione dal lato dell'operatore."""

    # `email_service`: la spedizione dell'invito, da fingere nei test.
    def __init__(self, *, email_service: EmailDispatchService | None = None) -> None:
        self._repo = IscrizioniOperatoreRepository()
        self._invito = InvitoVeste(auth_repo=AuthRepository(), email_service=email_service)
        self._payload = PayloadValidator(validation_code=E_ANAG_VALIDAZIONE)

    # Scopo: La coda, paginata. `stato` fuori dai quattro e' un 400.
    def list_iscrizioni(self, *, stato: str | None = None, **params: Any) -> tuple[list, int]:
        stato = validate_enum_param(
            stato, allowed=STATI_ISCRIZIONE, param_name="stato",
            error_code=E_ANAG_VALIDAZIONE, function_name=f"{_FN}.list_iscrizioni",
        )
        return self._repo.list_iscrizioni(stato=stato, **params)

    # Scopo: Una domanda con i dati dichiarati. Fuori perimetro o inesistente
    #        e' lo stesso 404: la RLS non le distingue, e non si rivela che
    #        una domanda di un'altra azienda c'e'.
    def get_iscrizione(self, iscrizione_id: int) -> dict[str, Any]:
        riga = self._repo.get_iscrizione(iscrizione_id)
        ErrorManager.require(
            riga is not None,
            code=E_ISCRIZIONE_NON_TROVATA,
            message="Domanda d'iscrizione non trovata.",
            context={"iscrizione_id": iscrizione_id},
        )
        assert riga is not None
        return riga

    # Scopo: Approva una domanda (`fn_approva_iscrizione`). Se la veste e'
    #        nata spenta (`serve_invito`), l'invito della veste, dalla porta
    #        principale dell'azienda della domanda, all'email della domanda.
    #        Rende `esito` e `invito` (None se non e' partito niente).
    # ⭐ Il verbo gira DENTRO la callable della veste, quindi nella stessa
    #    transazione del token (BB `InvitoVeste.invita`): se l'emissione
    #    fallisce, anche l'approvazione si annulla, e la domanda resta in
    #    `RICHIESTA` col suo gesto ripetibile.
    def approva(self, iscrizione_id: int, *, invitato_da_user_id: int) -> dict[str, Any]:
        domanda = self.get_iscrizione(iscrizione_id)
        email = str(domanda["email"])
        nome = str(domanda.get("ragione_sociale_completa") or "")
        esito: dict[str, Any] = {}
        # `variabili` e `meta` li legge il BB DOPO la callable: l'etichetta
        # del cliente (il codice del conto) esiste solo dopo l'approvazione.
        variabili: dict[str, str] = {"nome": nome, "ruolo_applicativo": RUOLO_APPLICATIVO_CLIENTE}
        meta: dict[str, Any] = {}

        def _veste() -> VesteDaInvitare | None:
            esito.update(self._repo.approva(iscrizione_id))
            if not esito.get("serve_invito"):
                return None
            # Il verbo ha appena collegato la domanda al suo cliente.
            cliente_id = self._repo.get_iscrizione(iscrizione_id)["cliente_id"]  # type: ignore[index]
            etichetta = entita_cliente(self._repo.codice_conto_del_cliente(cliente_id), cliente_id)
            variabili["entita"] = etichetta
            meta["entita"] = etichetta
            return VesteDaInvitare(
                auth_user_id=int(esito["auth_user_id"]),
                identita_id=int(esito["identita_id"]),
            )

        spedito = self._invito.invita(
            porta_della_veste(RUOLO_APPLICATIVO_CLIENTE),
            veste=_veste,
            ruolo_applicativo=RUOLO_APPLICATIVO_CLIENTE,
            invitato_da_user_id=invitato_da_user_id,
            destinatario=email,
            variabili=variabili,
            meta=meta,
            # Il link parte dalla porta principale dell'azienda della domanda.
            emittente_soggetto_ruolo_id=int(domanda["emittente_soggetto_ruolo_id"]),
        )
        logger.info(
            "security.iscrizione_approvata iscrizione_id=%s da=%s esito=%s invito=%s inviato=%s",
            iscrizione_id, invitato_da_user_id, esito.get("esito"),
            spedito is not None, spedito.inviato if spedito else None,
        )
        return {
            "esito": esito.get("esito"),
            "invito": None if spedito is None else {
                "inviato": spedito.inviato,
                "email": maschera_email(email),
                "is_cross": spedito.is_cross,
            },
        }

    # Scopo: Rifiuta una domanda (`fn_rifiuta_iscrizione`) col testo
    #        dell'operatore. Corpo: solo `motivo`. Vuoto o assente lo rifiuta
    #        il verbo (`E_ISCRIZIONE_MOTIVO_OBBLIGATORIO`, campo `motivo`).
    def rifiuta(self, iscrizione_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        self._payload.validate_allowed_keys(payload, allowed=frozenset({"motivo"}))
        motivo = self._payload.optional_string(payload, "motivo")
        self._repo.rifiuta(iscrizione_id, motivo)
        return {"esito": "RIFIUTATA"}
