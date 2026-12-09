# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Spostare una riga di un documento di vendita su o giu' di un posto,
#        una sede per preventivo, ordine, DDT e reso (§7 riga 2 e §14.4 di
#        brief-db-righe-documento-posizione-descrizione-note; regola del 2, ok
#        Tid 2026-12-09; D-SP-1 (a) dal 2026-12-09). Il verbo e' del DB
#        (`vendite.fn_documento_riga_scambia`): permesso TUTTO sul documento,
#        perimetro, bozza, e la VICINA con cui la riga si scambia, cercata dal
#        DB nella sezione della riga (gli articoli, poi gli oneri). Qui si legge
#        il corpo, si chiama il repository
#        (`RigheDocumentoRepositoryMixin.scambia_riga`) e si traducono gli
#        errori col traduttore del dominio.
#
#        Prima di chiamarlo, il service del documento verifica la testata e
#        che la riga sia DEL documento dell'URL (`riga_del_padre_o_not_found`):
#        il verbo riceve la sola riga.
# ------------------------------------------------------------

from __future__ import annotations

from collections.abc import Callable, Mapping
from contextlib import AbstractContextManager
from typing import Any, Protocol

from apps.core.services.payload_helpers import PayloadValidator

# La chiave del corpo: il verso dello spostamento. La vicina la sceglie il DB:
# il frontend, con un ordinamento o una ricerca a video, ne vedrebbe un'altra
# (guida righe-del-documento §8).
CHIAVE_DIREZIONE = "direzione"
DIREZIONI: frozenset[str] = frozenset({"SU", "GIU"})
_CHIAVI_AMMESSE: frozenset[str] = frozenset({CHIAVE_DIREZIONE})


class _RepositoryConRighe(Protocol):
    def scambia_riga(self, riga_id: int, direzione: str) -> int: ...


# Scopo: Legge `direzione` dal corpo (unica chiave ammessa, `SU` o `GIU`; un
#        rifiuto e' un 400 col codice di validazione del dominio e il campo),
#        chiama il verbo dentro il traduttore degli errori del dominio e
#        restituisce `{riga_id, posizione}` con la posizione FINALE detta dal
#        DB (il `riga_nr` della riga dopo lo scambio). Gli errori del verbo (al
#        bordo della sezione, non in bozza, permesso, riga sparita) arrivano
#        col loro codice.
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
        message="Lo spostamento di una riga riceve solo il verso (SU o GIU).",
        function_name=function_name,
    )
    direzione = validatore.require_enum(
        corpo, CHIAVE_DIREZIONE, allowed=DIREZIONI, function_name=function_name,
    )
    with db_errors("sposta_riga"):
        finale = repo.scambia_riga(riga_id, direzione)
    return {"riga_id": riga_id, "posizione": finale}
