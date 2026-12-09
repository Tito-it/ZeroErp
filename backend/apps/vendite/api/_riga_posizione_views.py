# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La rotta dello spostamento di una riga (le frecce su e giu'),
#        `POST /api/v1/vendite/<documento>/<id>/righe/<riga_id>/posizione/`,
#        una factory per preventivo, ordine, DDT e reso (§7 riga 2 e §14.4 di
#        brief-db-righe-documento-posizione-descrizione-note; regola del 2, ok
#        Tid 2026-12-09). Dal 2026-12-09 (D-SP-1 (a)) il corpo porta il verso,
#        non la posizione: la vicina la sceglie il DB. Stessa architettura di `build_passaggi_view`: il
#        delta fra i documenti e' il service, il nome del parametro dell'URL e
#        l'oggetto del catalogo permessi. Il permesso vero (TUTTO sul
#        documento) lo chiede il verbo del DB.
# ------------------------------------------------------------

from __future__ import annotations

from collections.abc import Callable
from typing import Any

from django.http import JsonResponse
from drf_spectacular.utils import extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json
from apps.vendite.services import (
    ddt_service,
    ordini_service,
    preventivi_service,
    resi_service,
)

# Lo spostamento di un documento: (documento_id, riga_id, corpo) -> esito.
# ⚠️ Le istanze sotto lo passano come lambda: il service si risolve alla
#    richiesta, e un test che lo sostituisce lo vede.
Spostamento = Callable[[int, int, dict[str, Any]], dict[str, int]]


def build_riga_posizione_view(
    *,
    schema_prefix: str,
    url_kwarg: str,
    sposta: Spostamento,
    model_permission: tuple[str, str],
) -> type[DomainAPIView]:
    class _RigaPosizioneView(DomainAPIView):
        area_funzionale = "vendite"

        @extend_schema(
            request=inline_serializer(
                name=f"Vendite{schema_prefix}RigaPosizioneReq",
                fields={"direzione": serializers.ChoiceField(
                    choices=["SU", "GIU"],
                    help_text="Il verso: la riga si scambia con la vicina, sopra o sotto, "
                              "della sua sezione (gli articoli, poi gli oneri).",
                )},
            ),
            responses={200: inline_serializer(
                name=f"Vendite{schema_prefix}RigaPosizioneResp",
                fields={"data": inline_serializer(
                    name=f"Vendite{schema_prefix}RigaPosizioneData",
                    fields={
                        "riga_id": serializers.IntegerField(),
                        "posizione": serializers.IntegerField(
                            help_text="La posizione finale, detta dal database.",
                        ),
                    },
                )},
            )},
        )
        # Scopo: Sposta la riga di un posto nel verso del corpo e restituisce
        #        la posizione finale (POST con `Idempotency-Key`).
        def post(self, request: Request, riga_id: int, **kwargs: int) -> JsonResponse:
            documento_id = int(kwargs[url_kwarg])
            return handle_post_json(
                request,
                handler=lambda payload: sposta(documento_id, int(riga_id), payload),
            )

    _RigaPosizioneView.__doc__ = f"""POST /api/v1/vendite/.../<{url_kwarg}>/righe/<riga_id>/posizione/

    Sposta una riga del documento ({schema_prefix}) di un posto, `SU` o `GIU`,
    col verbo del DB `vendite.fn_documento_riga_scambia`: la riga si scambia
    con la vicina della sua sezione (gli articoli, poi gli oneri), le altre
    non si muovono. Solo con le righe modificabili (`E_RIGA_DOC_NON_BOZZA`);
    la prima riga della sezione non sale e l'ultima non scende
    (`E_RIGA_SPOSTAMENTO_AL_BORDO`); una riga di un altro documento e' un 404.
    """
    _RigaPosizioneView.__name__ = f"Api{schema_prefix}RigaPosizione"
    _RigaPosizioneView.__qualname__ = _RigaPosizioneView.__name__
    _RigaPosizioneView.model_permission = model_permission
    return _RigaPosizioneView


ApiPreventivoRigaPosizione = build_riga_posizione_view(
    schema_prefix="Preventivo",
    url_kwarg="preventivo_id",
    sposta=lambda documento_id, riga_id, corpo: preventivi_service.sposta_riga(documento_id, riga_id, corpo),
    model_permission=("vendite", "preventivo"),
)

ApiOrdineRigaPosizione = build_riga_posizione_view(
    schema_prefix="Ordine",
    url_kwarg="ordine_id",
    sposta=lambda documento_id, riga_id, corpo: ordini_service.sposta_riga(documento_id, riga_id, corpo),
    model_permission=("vendite", "ordine"),
)

ApiDdtRigaPosizione = build_riga_posizione_view(
    schema_prefix="Ddt",
    url_kwarg="ddt_id",
    sposta=lambda documento_id, riga_id, corpo: ddt_service.sposta_riga(documento_id, riga_id, corpo),
    model_permission=("vendite", "ddt"),
)

ApiResoRigaPosizione = build_riga_posizione_view(
    schema_prefix="Reso",
    url_kwarg="reso_id",
    sposta=lambda documento_id, riga_id, corpo: resi_service.sposta_riga(documento_id, riga_id, corpo),
    model_permission=("vendite", "reso"),
)
