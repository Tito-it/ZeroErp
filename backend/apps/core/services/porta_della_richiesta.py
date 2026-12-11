# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La PORTA da cui arriva una richiesta (brief-db-accessi-area-clienti
#        §5.14.6 punti 4 e 5, 2026-12-04): l'indirizzo della richiesta
#        (`indirizzo_della_richiesta`: l'host validato da Django, il percorso
#        della pagina) confrontato dal DB con le porte accese
#        (`script.fn_porta_dell_indirizzo`). None se nessuna porta accesa
#        combacia: la pagina dell'operatore, che non entra da una porta.
#        Consumatori: la base della pagina (`GET /api/v1/core/porta/`,
#        P-PERCORSO-2) e il link del reset della password.
# ⛔ Un link che nasce da una richiesta si scrive con l'`url` della porta che
#    combacia, MAI con l'host della richiesta: l'host lo sceglie il client, e un
#    link di reset costruito da lui e' l'avvelenamento dell'header `Host` (il
#    token arriva a un sito dell'attaccante). Django lo ferma con
#    `ALLOWED_HOSTS`, la porta registrata lo ferma anche dove un nome ammesso
#    non e' una porta.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from apps.core.db.porte_repository import PorteRepository
from apps.core.services.request_context import indirizzo_della_richiesta


# Scopo: La porta accesa della richiesta (`porta_id`,
#        `emittente_soggetto_ruolo_id`, `indirizzo`, `url`, `percorso`), o
#        None. Un percorso di pagina che non comincia con «/» e' 500
#        `E_AUTH_CHIAMATA_NON_VALIDA` (`TECNICO`; lo solleva `indirizzo_della_richiesta`).
def porta_della_richiesta(
    request: Any, *, repository: PorteRepository | None = None,
) -> dict[str, Any] | None:
    return (repository or PorteRepository()).porta_dell_indirizzo(
        indirizzo_della_richiesta(request),
    )
