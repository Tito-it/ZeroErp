# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La risposta HTTP di una miniatura, uguale per ogni rotta che ne serve
#        una: `ETag`, 304 se il client l'ha gia', `Cache-Control` privato.
# Note: ⭐ Regola del 2 (brief-db-be-fe-immagine-del-soggetto §4.2): stava in
#       `ApiAssetMiniatura`; la usano anche le rotte dell'immagine del soggetto.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.http import HttpResponse, HttpResponseNotModified
from django.utils.http import parse_etags
from rest_framework.request import Request


# Scopo: gli `ETag` che il client ha gia', dall'header `If-None-Match`.
def etag_noti(request: Request) -> list[str]:
    return parse_etags(request.headers.get("If-None-Match", ""))


# Scopo: la risposta da `{etag, file_bytes, mime_type}`; `file_bytes` None e'
#        «non modificata».
# ⚠️ `private, no-cache`: il browser riusa la miniatura ma la rivalida a ogni
#    richiesta, cosi' il permesso si ricontrolla sempre e un altro utente dello
#    stesso browser non la riceve dalla cache. ⛔ Chi prepara `miniatura`
#    controlla il permesso PRIMA di confrontare l'`ETag`.
def risposta_miniatura(miniatura: dict[str, Any]) -> HttpResponse:
    response: HttpResponse
    if miniatura["file_bytes"] is None:
        response = HttpResponseNotModified()
    else:
        response = HttpResponse(miniatura["file_bytes"], content_type=miniatura["mime_type"])
    response["ETag"] = miniatura["etag"]
    response["Cache-Control"] = "private, no-cache"
    return response
