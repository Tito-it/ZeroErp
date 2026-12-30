# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Management command — le mail del negozio dell'area clienti (conferma
#        d'ordine, risposta a una richiesta di prezzo). Chiamante sottile di
#        `negozio_invio_service.invia_conferme_per_roster`: qui restano la corsa
#        sul giornale, il lock e la console.
# Note: ⭐ La corsa chiude ROSSA per l'azienda il cui giro non e' partito e per
#       quella senza utente tecnico (Q-15 di brief-negozio-area-clienti): le sue
#       conferme non partono, e nessuna riga lo direbbe. Una mail non riuscita
#       invece no: lo dice il suo ordine, o la sua richiesta.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from apps.core.management.comando_aziendale import ComandoAziendale
from apps.core.services.job_run import (
    ORIGINE_CRON,
    chiudi_se_elementi_non_completati,
    registered_job,
)
from apps.core.services.processi import PROCESSO_INVIA_CONFERME_NEGOZIO
from apps.portale.services.negozio_invio_service import (
    LIMITE_PER_AZIENDA,
    invia_conferme_per_roster,
)


class Command(ComandoAziendale):
    help = (
        "Prepara e conferma le mail del negozio dell'area clienti: la conferma "
        "di un ordine e la risposta a una richiesta di prezzo. Non spedisce: "
        "spedisce send_pending_emails. Svegliato da un timer systemd."
    )

    def add_arguments(self, parser):
        parser.add_argument(
            "--limit", type=int, default=LIMITE_PER_AZIENDA,
            help=f"Mail per azienda in questo giro (default {LIMITE_PER_AZIENDA}); "
                 "le altre le prende il giro dopo.",
        )

    def handle(self, *args, **options):
        # Un lock per tutto il giro: due corse insieme preparerebbero la stessa
        # stampa due volte.
        with registered_job(
            PROCESSO_INVIA_CONFERME_NEGOZIO,
            processo_codice=PROCESSO_INVIA_CONFERME_NEGOZIO,
            origine=ORIGINE_CRON,
            lock_key=PROCESSO_INVIA_CONFERME_NEGOZIO,
        ) as job:
            if not job.acquired:
                self.stdout.write(self.style.WARNING("skip: un altro giro è già in corso."))
                return
            esito = invia_conferme_per_roster(limite=options["limit"], on_mail=self._scrivi_mail)
            self._scrivi_riepilogo(esito)
            job.set_meta(esito)
            job.set_rows_affected(esito["lette"])
            chiudi_se_elementi_non_completati(
                job,
                [a["emittente_codice"] for a in esito["aziende_fallite"]] + esito["aziende_non_servite"],
                cosa="aziende con le mail del negozio non lavorate",
            )

    # Scopo: una riga per mail che non e' partita.
    def _scrivi_mail(self, voce: dict[str, Any], esito: str, errore: str | None) -> None:
        if errore is not None:
            self.stderr.write(self.style.WARNING(
                f"  {voce['tipo']} id={voce['id']}: {esito} — {errore}"
            ))

    def _scrivi_riepilogo(self, esito: dict[str, Any]) -> None:
        for azienda in esito["aziende_fallite"]:
            self.stderr.write(self.style.ERROR(
                f"azienda {azienda['emittente_codice']}: giro non eseguito — {azienda['errore']}"
            ))
        if esito["aziende_non_servite"]:
            self.stderr.write(self.style.ERROR(
                "aziende senza utente tecnico, NON servite: " + ", ".join(esito["aziende_non_servite"])
            ))
        self.stdout.write(
            f"mail lette={esito['lette']} partite={esito['partite']} "
            f"da_riprovare={esito['da_riprovare']} fallite={esito['fallite']} "
            f"superate={esito['superate']} (aziende={esito['aziende_servite']})"
        )
