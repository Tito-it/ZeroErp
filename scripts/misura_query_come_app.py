# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: EXPLAIN (ANALYZE) di una query come la esegue l'applicazione: ruolo
#        `zeroerp_app` e contesto di un operatore vero. Da owner la RLS non si
#        applica e il piano e' un altro (linee-guida-sql §13.1).
#
# Uso, dalla cartella backend/:
#   MISURA_OPERATORE=<username>:<auth_user_id>:<identita_id> \
#   MISURA_QUERY="select * from vendite.vw_dash_competenza_gruppi where competenza_mese = '2026-11-01'" \
#   ./manage-env.sh shell < ../scripts/misura_query_come_app.py
#
#   MISURA_GIRI=<n>   esecuzioni lette, dopo la prima che scalda la cache (5; almeno 1)
#
# La transazione e' di sola lettura (`transazione_sola_lettura`). Le GUC
# dell'operatore restano sulla connessione, che finisce col processo.
# ------------------------------------------------------------
import os
import statistics

from django.db import connection

from apps.core.api.jwt_audit_authentication import set_jwt_gucs
from apps.core.db.sola_lettura import transazione_sola_lettura


# Scopo: esegue la query nel contesto dell'operatore e stampa il piano
# dell'ultimo giro e la mediana dei tempi.
def misura(operatore: str, query: str, giri: int) -> None:
    if giri < 1:
        raise SystemExit("MISURA_GIRI dev'essere almeno 1: il primo giro scalda la cache e non si legge.")
    username, user_id, identita_id = operatore.split(":")
    with transazione_sola_lettura(chi="misura_query_come_app"), connection.cursor() as cur:
        if not set_jwt_gucs(username=username, user_id=user_id, identita_id=identita_id):
            raise SystemExit(f"Contesto non aperto: {operatore} non e' una veste utilizzabile.")
        # `row_security_active` e' il criterio di PostgreSQL: risponde falso al
        # superuser, a BYPASSRLS e all'OWNER della tabella. I soli attributi del
        # ruolo non direbbero niente dell'owner.
        cur.execute(
            """
            SELECT current_user, count(*) FILTER (WHERE NOT row_security_active(oid))
              FROM pg_class
             WHERE relrowsecurity
            """
        )
        ruolo, tabelle_saltate = cur.fetchone()
        if tabelle_saltate:
            raise SystemExit(
                f"Il ruolo {ruolo} salta la RLS su {tabelle_saltate} tabelle: la misura non vale."
            )
        tempi: list[float] = []
        piano: list[str] = []
        for giro in range(giri + 1):
            cur.execute("EXPLAIN (ANALYZE, BUFFERS) " + query)
            piano = [riga[0] for riga in cur.fetchall()]
            esecuzione = next(r for r in piano if r.startswith("Execution Time"))
            if giro:
                tempi.append(float(esecuzione.split()[2]))
        print("\n".join(piano))
        print(f"\n{username} come {ruolo}: mediana {statistics.median(tempi):.0f} ms su {giri} giri {tempi}")


misura(
    os.environ["MISURA_OPERATORE"],
    os.environ["MISURA_QUERY"],
    int(os.environ.get("MISURA_GIRI", "5")),
)
