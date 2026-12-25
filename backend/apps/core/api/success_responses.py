from __future__ import annotations

from collections.abc import Mapping
from typing import Any

from django.http import JsonResponse

from apps.core.services.request_context import (
    get_idempotency_key,
    get_ordinamento_applicato,
    get_request_id,
    senza_campi_bloccati,
)

# Helper condivisi API: envelope successo uniforme con metadati request.


# Scopo: Gestisce `success_response` nel flusso applicativo del modulo.
# ⚠️ `data` puo' essere una LISTA: e' l'envelope delle liste nude dei lookup
#    (api.md §«L'ENVELOPE DI UN LOOKUP»). L'annotazione lo dichiara dal 2026-10-09.
#    E un `Mapping`, non solo un `dict`: un `TypedDict` (le righe tipate dei
#    repository) non e' un `dict[str, Any]` per il type checker.
#    E puo' essere `None` (`{"data": null}`): un dettaglio che non esiste ancora.
def success_response(data: Mapping[str, Any] | list[Any] | None, *, status: int = 200) -> JsonResponse:
    meta: dict[str, Any] = {}
    request_id = get_request_id()
    if request_id:
        meta["request_id"] = request_id
    idempotency_key = get_idempotency_key()
    if idempotency_key:
        meta["idempotency_key"] = idempotency_key
    # ⭐ L'ordinamento di partenza che la base view ha applicato a una lista
    #    configurabile chiamata senza `order_by` (BE25 (2) di
    #    brief-db-revisione-ui): `{order_by, order_dir, col}`. Il frontend accende
    #    l'intestazione da qui, e non da un `orderBy` ricopiato nello store.
    ordinamento = get_ordinamento_applicato()
    if ordinamento:
        meta["ordinamento"] = ordinamento

    # ⭐ Il permesso di colonna `BLOCCATO` (D-VS-4): le righe di una lista
    #    configurabile escono senza i campi che l'utente non puo' vedere. Qui
    #    passa ogni lista, nella forma `{count, results}` o nuda.
    if isinstance(data, list):
        data = senza_campi_bloccati(data)
    elif isinstance(data, Mapping) and isinstance(data.get("results"), list):
        data = {**data, "results": senza_campi_bloccati(data["results"])}

    payload: dict[str, Any] = {"data": data}
    if meta:
        payload["meta"] = meta
    return JsonResponse(payload, status=status)
