# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: «DICHIARA INVIATA»: l'operatore dice che una fattura, o tutte quelle
#        di un lotto, sono uscite dall'azienda per una strada che il programma
#        non vede (lo SDI non ancora costruito, un'azienda che non lo ha). Da
#        li' il numero non si libera piu', il PDF esce e il cliente la legge.
#        Brief: brief-area-clienti-fatture-e-saldi §8 punto 11 e §10.4.
# ------------------------------------------------------------
#
# ⛔ NON SI TORNA INDIETRO (D-F19): una dichiarazione sbagliata si chiude con
#    una nota di credito. L'interfaccia chiede conferma prima di chiamare.
#
# ⛔ Nessun controllo di permesso, perimetro o stato qui: li fa il verbo, nella
#    sua prima riga. TUTTE O NESSUNA: una fattura rifiutata ferma l'intera
#    dichiarazione, anche sul lotto.

from __future__ import annotations

from typing import Any

from apps.core.services.error_manager import ErrorManager
from apps.vendite.db.dichiara_inviata_repository import DichiaraInviataRepository
from apps.vendite.db.pipeline_repository import VenditePipelineRepository
from apps.vendite.services._lotto_perimetro import lotto_visibile

E_VENDITE_VALIDATION = "E_VENDITE_VALIDATION"

# L'azione di processo che il verbo chiede (`config.azioni_processo`, area
# fatturazione, pericolosa: nessun profilo la riceve alla nascita). La view la
# dichiara in `post_permission`.
AZIONE_DICHIARA_INVIATE = "dichiara_fatture_inviate"

_FUNZIONE = "vendite.dichiara_inviata_service"


class DichiaraInviataService:
    """Dichiara inviate una fattura o le fatture di un lotto."""

    def __init__(
        self,
        repository: DichiaraInviataRepository | None = None,
        pipeline: VenditePipelineRepository | None = None,
    ) -> None:
        self.repo = repository or DichiaraInviataRepository()
        self.pipeline = pipeline or VenditePipelineRepository()

    # Scopo: dichiara inviata UNA fattura. Rende il tentativo scritto.
    def dichiara_fattura(self, fattura_id: int) -> dict[str, Any]:
        return self.repo.dichiara([fattura_id])[0]

    # Scopo: dichiara inviate TUTTE le fatture del lotto, in una chiamata sola
    #        al verbo. Rende `{lotto_id, fatture[]}`.
    # ⛔ Il cancello di perimetro del lotto PRIMA dell'elenco: un lotto di
    #    un'altra azienda e' «non trovato», non «senza fatture».
    # ⚠️ Un lotto senza fatture si ferma qui: al verbo l'elenco vuoto dice un
    #    chiamante rotto (500), e invece e' una persona che ha scelto un lotto
    #    dove non c'e' niente da dichiarare.
    def dichiara_lotto(self, lotto_id: int, *, auth_user_id: int | None) -> dict[str, Any]:
        lotto_visibile(
            lotto_id=lotto_id, auth_user_id=auth_user_id,
            function_name=f"{_FUNZIONE}.dichiara_lotto",
        )
        fattura_ids = self.pipeline.list_fatture_by_lotto(lotto_id)
        ErrorManager.require(
            bool(fattura_ids),
            code=E_VENDITE_VALIDATION,
            message="Il lotto non ha fatture da dichiarare inviate.",
            context={"lotto_id": lotto_id},
            function_name=f"{_FUNZIONE}.dichiara_lotto",
        )
        return {"lotto_id": lotto_id, "fatture": self.repo.dichiara(fattura_ids)}
