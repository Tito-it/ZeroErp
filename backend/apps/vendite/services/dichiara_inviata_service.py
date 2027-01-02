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
# ⭐ SUL LOTTO LE FATTURE LE SCEGLIE IL DATABASE (brief §10.8, D-F23 di Tid):
#    dichiara quelle che si possono ancora dichiarare, salta le gia' inviate,
#    e si ferma per ogni altro motivo. Il lotto senza niente da dichiarare lo
#    dice lui (`E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO`), e cosi' quello che non
#    c'e' o e' di un'altra azienda (`E_LOTTO_NON_TROVATO`). Fino al 2027-01-02
#    l'elenco lo leggeva questo service, con un tetto che oltre le 50.000
#    fatture avrebbe dichiarato una parte del lotto senza dirlo.

from __future__ import annotations

from typing import Any

from apps.core.services.error_manager import ErrorManager
from apps.vendite.db.dichiara_inviata_repository import DichiaraInviataRepository

# L'azione di processo che il verbo chiede (`config.azioni_processo`, area
# fatturazione, pericolosa: nessun profilo la riceve alla nascita). La view la
# dichiara in `post_permission`.
AZIONE_DICHIARA_INVIATE = "dichiara_fatture_inviate"


class DichiaraInviataService:
    """Dichiara inviate una fattura o le fatture di un lotto."""

    def __init__(self, repository: DichiaraInviataRepository | None = None) -> None:
        self.repo = repository or DichiaraInviataRepository()

    # Scopo: dichiara inviata UNA fattura. Rende il tentativo scritto.
    def dichiara_fattura(self, fattura_id: int) -> dict[str, Any]:
        return self.repo.dichiara([fattura_id])[0]

    # Scopo: dichiara inviate le fatture del lotto che si possono ancora
    #        dichiarare, in una chiamata sola al verbo del lotto. Rende
    #        `{lotto_id, fatture[]}`.
    # ⚠️ `fatture` sono le sole DICHIARATE ORA: possono essere meno di quelle
    #    del lotto, e chi racconta l'esito conta queste.
    # ⚠️ Lo zero arriva dalla rotta (`<int:lotto_id>`), non da un chiamante
    #    rotto: al verbo sarebbe `E_VENDITE_CHIAMATA_NON_VALIDA`, un errore
    #    tecnico (500). E' un lotto che non c'e', e risponde come tale. Non e'
    #    un cancello: perimetro e permesso restano del verbo.
    def dichiara_lotto(self, lotto_id: int) -> dict[str, Any]:
        ErrorManager.require(
            lotto_id > 0,
            code="E_LOTTO_NON_TROVATO",
            message="Lotto non trovato.",
            context={"lotto_id": lotto_id},
            function_name="vendite.dichiara_inviata_service.dichiara_lotto",
        )
        return {"lotto_id": lotto_id, "fatture": self.repo.dichiara_lotto(lotto_id)}
