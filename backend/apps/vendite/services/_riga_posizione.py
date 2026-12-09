# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Spostare una riga di un documento di vendita a un'altra posizione,
#        una sede per preventivo, ordine, DDT e reso (§7 riga 2 di
#        brief-db-righe-documento-posizione-descrizione-note; regola del 2, ok
#        Tid 2026-12-09). Il verbo e' del DB (`vendite.fn_documento_riga_sposta`):
#        permesso TUTTO sul documento, perimetro, bozza, la scalata delle righe
#        fra la posizione vecchia e la nuova. Qui si legge il corpo, si chiama
#        il repository (`RigheDocumentoRepositoryMixin.sposta_riga`) e si
#        traducono gli errori col traduttore del dominio.
#
#        Prima di chiamarlo, il service del documento verifica la testata e
#        che la riga sia DEL documento dell'URL (`riga_del_padre_o_not_found`):
#        il verbo riceve la sola riga.
# ------------------------------------------------------------

from __future__ import annotations

from collections.abc import Callable, Mapping
from contextlib import AbstractContextManager
from typing import Any, Protocol

from apps.core.services.error_manager import ErrorManager
from apps.core.services.payload_helpers import PayloadValidator

# La chiave del corpo: la posizione che la riga deve prendere (il `riga_nr` che
# avra', fra 1 e il numero piu' alto del documento).
CHIAVE_POSIZIONE = "posizione"
_CHIAVI_AMMESSE: frozenset[str] = frozenset({CHIAVE_POSIZIONE})
# Il parametro del verbo e' `integer`: oltre, il DB risponderebbe con un errore
# di tipo e non con la sua frase. Fuori documento lo dice il verbo
# (`E_RIGA_POSIZIONE_FUORI_DOCUMENTO`), non questo tetto.
_POSIZIONE_MASSIMA = 2_147_483_647


class _RepositoryConRighe(Protocol):
    def sposta_riga(self, riga_id: int, posizione: int) -> int: ...


# Scopo: Legge `posizione` dal corpo (unica chiave ammessa, intero positivo;
#        un rifiuto e' un 400 col codice di validazione del dominio e il campo),
#        chiama il verbo dentro il traduttore degli errori del dominio e
#        restituisce `{riga_id, posizione}` con la posizione FINALE detta dal
#        DB. Gli errori del verbo (fuori documento, non in bozza, permesso,
#        riga sparita) arrivano col loro codice.
def sposta_riga(
    repo: _RepositoryConRighe,
    *,
    riga_id: int,
    payload: Mapping[str, Any],
    codice_validazione: str,
    db_errors: Callable[[str], AbstractContextManager[Any]],
    function_name: str,
) -> dict[str, int]:
    validatore = PayloadValidator(validation_code=codice_validazione)
    corpo = dict(payload)
    validatore.validate_allowed_keys(
        corpo, allowed=_CHIAVI_AMMESSE,
        message="Lo spostamento di una riga riceve solo la posizione.",
        function_name=function_name,
    )
    posizione = validatore.require_positive_int(
        corpo, CHIAVE_POSIZIONE, function_name=function_name,
    )
    ErrorManager.require(
        posizione <= _POSIZIONE_MASSIMA,
        code=codice_validazione,
        message="La posizione chiesta e' fuori dal documento.",
        context={"field": CHIAVE_POSIZIONE, CHIAVE_POSIZIONE: posizione},
        function_name=function_name,
    )
    with db_errors("sposta_riga"):
        finale = repo.sposta_riga(riga_id, posizione)
    return {"riga_id": riga_id, CHIAVE_POSIZIONE: finale}
