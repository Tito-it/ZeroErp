# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Cio' che i moduli di view dell'area clienti condividono (negozio e
#        fatture): gli schemi delle risposte composte dal DB e la risposta di
#        un file da scaricare.
# Note: ⭐ La cache non si scrive qui: nessuna risposta dell'area clienti resta
#       nel browser, e lo dice `PortaleAPIView` per tutte le sue rotte.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.http import HttpResponse
from django.utils.http import content_disposition_header
from drf_spectacular.utils import inline_serializer
from rest_framework import serializers


# Scopo: lo schema di una risposta che rende un oggetto composto dal DB.
def schema_oggetto(nome: str) -> dict:
    return {200: inline_serializer(name=nome, fields={"data": serializers.DictField()})}


# Scopo: lo schema di un elenco, `{count, results}`.
def schema_elenco(nome: str) -> dict:
    return {200: inline_serializer(name=nome, fields={
        "data": inline_serializer(name=f"{nome}Data", fields={
            "count": serializers.IntegerField(),
            "results": serializers.ListField(child=serializers.DictField()),
        }),
    })}


# Scopo: la risposta di un file da scaricare, col nome che il DB gli ha dato.
def scarico(file: dict[str, Any]) -> HttpResponse:
    risposta = HttpResponse(file["file_bytes"], content_type=file["mime_type"])
    risposta["Content-Disposition"] = content_disposition_header(
        as_attachment=True, filename=file["file_name"],
    )
    risposta["Content-Length"] = str(len(file["file_bytes"]))
    return risposta
