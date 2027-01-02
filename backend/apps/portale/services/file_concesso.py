# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il contenuto di un file che il DB ha concesso a questa veste (il PDF di
#        un ordine, di una fattura), pronto per lo scarico.
# Note: ⛔ Non produce niente: legge dallo storage la chiave che la funzione
#       `shop.fn_*_pdf` ha reso. Se la funzione rifiuta, qui non si arriva.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from apps.core.services.storage import DocumentStorage, leggi_da_storage


# Scopo: `{file_bytes, file_name, mime_type}` dalla riga `{storage_key,
#        file_name, mime_type}` del DB. `detail` va nel log se lo storage manca.
def file_concesso(storage: DocumentStorage, riga: dict[str, Any], detail: str) -> dict[str, Any]:
    contenuto = leggi_da_storage(
        storage, riga["storage_key"],
        message="Errore lettura file documento dallo storage.", detail=detail,
    )
    return {"file_bytes": contenuto, "file_name": riga["file_name"], "mime_type": riga["mime_type"]}
