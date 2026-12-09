# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: le righe dei documenti di VENDITA lette dalla loro vista
#        `vw_<doc>_righe_dettaglio`: le dichiarazioni gemelle delle righe
#        commerciali (colonne ordinabili e di ricerca delle liste 97-99) e,
#        per le righe che stanno in una TABELLA con `id` e `attivo`
#        (preventivo, ordine, DDT, reso), la riga singola e il conteggio.
#        ⭐ La LETTURA (pagina e lettura completa) e' il BB core
#        `apps.core.db.righe_lista_mixin` dal 2026-10-04: e' nata qui (lotto A
#        del brief-db-liste-righe-documento, 2026-09-28) ed e' salita in core
#        quando la distinta del catalogo ne aveva una seconda copia (§9.16).
#
# ⭐ LE VISTE NON FILTRANO E NON ORDINANO (per progetto: `COMMENT` delle
#    viste): filtro `attivo IS TRUE` e ordine del documento li mette il BB.
#
# ⚠️ Scope emittente: le viste sono `security_invoker` e le tabelle in RLS;
#    la testata la verifica il service prima di leggere le righe («leggi
#    prima la testata»: fuori perimetro e' un 404, non una lista vuota).
# ------------------------------------------------------------

from __future__ import annotations

from datetime import date
from typing import Any, ClassVar

from django.db import connection, transaction

from apps.core.db._helpers import (
    colonne_identita,
    fetchone_scalar,
    jsonb_out,
    row_to_dict,
)
from apps.core.db.righe_lista_mixin import RigheListaCompletaMixin
from apps.vendite.types import EsitoDateConsegna

# ⭐ Le colonne ordinabili GEMELLE delle righe commerciali (preventivo, ordine,
#    DDT: liste 97-99, «stessi codici, etichette e priorita'», §3.2 del brief).
#    Una dichiarazione sola perche' e' un significato solo: tre whitelist
#    scritte a parte divergerebbero alla prima colonna aggiunta. Ogni
#    documento aggiunge le SUE date di consegna (il DDT non ne ha).
#    Le chiavi sono i `campo_sorgente` del catalogo, e le viste le espongono
#    con lo stesso nome: identita'.
COLONNE_RIGHE_COMMERCIALI: dict[str, str] = colonne_identita(
    "articolo_codice", "descrizione", "qta_operativa", "importo_riga",
    "prezzo_unitario", "uom_codice", "sconto_percentuale", "iva_descrizione",
)
# Le colonne di ricerca gemelle (le `ricercabile_full = t` delle liste 97-99).
RICERCA_RIGHE_COMMERCIALI: tuple[str, ...] = ("articolo_codice", "descrizione")


class RigheDocumentoRepositoryMixin(RigheListaCompletaMixin):
    """Le righe di un documento che stanno in una TABELLA con `id` e `attivo`
    (preventivo, ordine, DDT, reso): alla lettura del BB core
    (`RigheListaCompletaMixin`) aggiunge la riga singola e il conteggio.

    In piu' degli attributi del BB, le sottoclassi definiscono:

    - ``_righe_tabella``: nome FQN della tabella delle righe
      (``"vendite.ordini_righe"``): solo per il CONTEGGIO, vedi `count_righe`.
    """

    _righe_tabella: str
    # Il codice del documento per il verbo dello spostamento
    # (`vendite.fn_documento_riga_scambia`, elenco chiuso del DB: PREVENTIVO,
    # ORDINE_VENDITA, DDT_VENDITA, RESO_VENDITA), cioe' il `codice_interno`
    # della sua sorgente. Lo dichiara ogni repository; vedi `scambia_riga`.
    _righe_sorgente: ClassVar[str]
    # Le date di consegna che le righe di QUESTO documento portano
    # (brief-db-date-consegna-righe-in-blocco, D-4): colonna -> `None`, oppure
    # la coppia (check di riga, `reason` dei motivi DELLA RIGA che la fanno
    # SALTARE). E' l'unica cosa che `scrivi_data_consegna` sa del documento;
    # un documento senza date (DDT, reso) lascia il dizionario vuoto.
    # ⚠️ Solo motivi della RIGA (spedita, data ferma da una regola del
    #    lucchetto su quella riga): un motivo di STATO non si dichiara qui
    #    (BF-1, sotto), e nemmeno il lock vivo della colonna, che ferma il
    #    gesto intero.
    _righe_date_consegna: ClassVar[dict[str, tuple[str, tuple[str, ...]] | None]] = {}
    # QUALI righe del documento portano date di consegna: un predicato SQL
    # sulla riga `r`, o `None` (tutte). L'ordine esclude gli ONERI (un onere
    # non si spedisce: il guard `trgfn_ordini_righe_guard_onere_senza_data_
    # consegna` rifiuta qualunque data sulla sua riga), con lo stesso
    # predicato del guard. ⭐ Non e' un motivo di salto: un onere non e' una
    # riga «rimasta com'e'», non riguarda la consegna, e non si conta.
    _righe_con_date_consegna: ClassVar[str | None] = None

    # Scopo: QUANTE righe attive ha il documento: il `righe_count` del
    #        dettaglio e i guard «senza righe» (elimina, conferma).
    #        ⭐ Una sede per una domanda: fino al 2026-09-28 era scritta in tre
    #        forme — `count_righe` (DDT, reso), `count_righe_attive`
    #        (preventivo) e `len(list_righe(...))` (ordine, e l'elimina di DDT
    #        e preventivo), cioe' leggere la vista intera per contarla.
    # ⚠️ Sulla TABELLA e non sulla vista: la vista porta decodifiche e
    #    calcolati per riga (quella del reso chiama tre funzioni per riga), che
    #    a un conteggio non servono. Il perimetro non cambia: chi chiama ha gia'
    #    letto la testata («leggi prima la testata»), e il filtro e' lo stesso
    #    `attivo IS TRUE` delle letture.
    def count_righe(self, documento_id: int) -> int:
        sql = f"""
            SELECT COUNT(*)
              FROM {self._righe_tabella}
             WHERE {self._righe_fk_documento} = %s
               AND attivo IS TRUE
        """  # noqa: S608 — tabella e FK sono attributi di classe costanti; valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, [documento_id])
            return int(fetchone_scalar(cursor))

    # Scopo: le colonne di data di consegna che le righe di questo documento
    #        portano: la whitelist di `scrivi_data_consegna`, letta dal service
    #        per validare la richiesta senza toccare l'attributo di classe.
    @classmethod
    def colonne_date_consegna(cls) -> tuple[str, ...]:
        return tuple(sorted(cls._righe_date_consegna))

    # Scopo: scrive UNA data di consegna sulle righe attive del documento, in un
    #        solo UPDATE (brief-db-date-consegna-righe-in-blocco §5, §8). Serve
    #        all'utility «Aggiorna date di consegna» e al verbo per riga
    #        (`riga_id`): la stessa scrittura, regola del 2.
    # ⭐ Il giudice resta il DB, riga per riga: lock di stato, guard di riga.
    #    L'unica selezione fatta qui e' saltare le righe che hanno uno dei
    #    motivi dichiarati in `_righe_date_consegna` (BF-1: la riga gia'
    #    spedita; dal 2026-12-07 anche la data ferma da una regola del
    #    lucchetto su quella riga, §10.17 di brief-db-immutabilita-parla-per-
    #    prima). Un motivo di STATO, o il lock vivo della colonna, non fa
    #    saltare niente: la riga va all'UPDATE e il trigger la rifiuta col suo
    #    409, invece di un «0 aggiornate» muto.
    # ⭐ Le saltate si contano PER MOTIVO: una riga ferma non e' una riga
    #    spedita, e il messaggio deve dire perche'. Una riga con piu' motivi
    #    dichiarati conta per il PRIMO che la check restituisce (l'ordine della
    #    check e' quello del guard: il primo e' quello che solleverebbe).
    # ⭐ Le righe che non portano date (`_righe_con_date_consegna`: gli oneri
    #    dell'ordine) non sono candidate: ne' scritte ne' contate. Prima
    #    andavano all'UPDATE e il guard rifiutava il gesto intero, quindi su
    #    un ordine con merce e trasporto l'utility non andava mai.
    # ⚠️ Con `riga_id` non si salta e non si esclude nulla: sulla riga
    #    singola il rifiuto e' la risposta giusta, e lo dice il guard col suo
    #    codice.
    # ⭐ `anteprima` esegue lo STESSO UPDATE in un savepoint e lo annulla: i
    #    lock e il guard girano davvero, quindi un rifiuto arriva prima della
    #    domanda di conferma, e i numeri sono quelli che la scrittura dara'.
    #    Fino al 2026-10-12 contava con una SELECT a parte, che non passava dai
    #    trigger: diceva «5 righe» e poi la scrittura prendeva il 409.
    # Ritorna: {"aggiornate": n, "saltate_per_motivo": {reason: m, …}}, solo i
    #          motivi con almeno una riga. Con `anteprima` nulla resta scritto.
    def scrivi_data_consegna(
        self,
        documento_id: int,
        colonna: str,
        data: date | None,
        *,
        riga_id: int | None = None,
        solo_vuote: bool = False,
        anteprima: bool = False,
    ) -> EsitoDateConsegna:
        if colonna not in self._righe_date_consegna:
            raise ValueError(f"{self._righe_tabella}: colonna non ammessa {colonna!r}")
        regola_salto = self._righe_date_consegna[colonna]
        params: list[Any] = []
        if regola_salto is None or riga_id is not None:
            motivo_salto = "NULL::text"
        else:
            check_fn, motivi = regola_salto
            # Il primo motivo dichiarato, nell'ordine della check di riga.
            motivo_salto = f"""(
                SELECT m.motivo ->> 'reason'
                  FROM jsonb_array_elements({check_fn}(r.id)) WITH ORDINALITY AS m(motivo, n)
                 WHERE m.motivo ->> 'reason' = ANY(%s::text[])
                 ORDER BY m.n
                 LIMIT 1
            )"""  # noqa: S608 — la check e' un attributo di classe; i motivi come parametro
            params.append(list(motivi))
        filtri = [f"r.{self._righe_fk_documento} = %s", "r.attivo IS TRUE"]
        params.append(documento_id)
        if riga_id is not None:
            filtri.append("r.id = %s")
            params.append(riga_id)
        elif self._righe_con_date_consegna is not None:
            filtri.append(f"({self._righe_con_date_consegna})")
        if solo_vuote:
            filtri.append(f"r.{colonna} IS NULL")
        candidate = f"""
            WITH candidate AS (
                SELECT r.id, {motivo_salto} AS motivo_salto
                  FROM {self._righe_tabella} r
                 WHERE {" AND ".join(filtri)}
            )
        """  # noqa: S608 — tabella, FK, colonna e check da attributi di classe (colonna in whitelist); valori come parametri
        sql = candidate + f"""
            , scritte AS (
                UPDATE {self._righe_tabella} t
                   SET {colonna} = %s
                  FROM candidate c
                 WHERE t.id = c.id
                   AND c.motivo_salto IS NULL
                RETURNING t.id
            )
            SELECT (SELECT COUNT(*) FROM scritte),
                   (SELECT COALESCE(jsonb_object_agg(s.motivo_salto, s.quante), '{{}}'::jsonb)
                      FROM (SELECT motivo_salto, COUNT(*) AS quante
                              FROM candidate
                             WHERE motivo_salto IS NOT NULL
                             GROUP BY motivo_salto) s)
        """  # noqa: S608 — come sopra
        params.append(data)
        with transaction.atomic(), connection.cursor() as cursor:
            cursor.execute(sql, params)
            row = cursor.fetchone()
            assert row is not None
            if anteprima:
                # Il savepoint si annulla all'uscita: i trigger hanno giudicato,
                # niente resta scritto.
                transaction.set_rollback(True)
            saltate: dict[str, Any] = jsonb_out(row[1])
            return {
                "aggiornate": int(row[0]),
                "saltate_per_motivo": {motivo: int(n) for motivo, n in saltate.items()},
            }

    # Scopo: una riga attiva per id, con la stessa proiezione della lista.
    #        ⭐ Prima ogni repository la rifaceva a mano, e due su quattro
    #        mancavano di colonne che la lista aveva (evaso e residuo
    #        sull'ordine, importo sul DDT).
    def get_riga(self, riga_id: int) -> dict[str, Any] | None:
        sql = f"""
            SELECT v.*
              FROM {self._righe_vista} v
             WHERE v.id = %s
               AND v.attivo IS TRUE
        """  # noqa: S608 — vista costante di classe; valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, [riga_id])
            return row_to_dict(cursor)

    # Scopo: sposta una riga di un posto, su o giu', e restituisce la sua
    #        posizione finale, dal verbo del DB (`vendite.fn_documento_riga_scambia`,
    #        brief-db-righe-documento-posizione-descrizione-note §14, D-SP-1 (a)):
    #        la riga si scambia con la vicina della sua sezione, che sceglie il
    #        DB. La posizione (`riga_nr`) la scrive solo il DB: un UPDATE da qui
    #        e' `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE`.
    # ⚠️ Il verbo chiede il livello TUTTO sul documento, guarda il perimetro, la
    #    bozza e il bordo della sezione (`E_RIGA_SPOSTAMENTO_AL_BORDO`): qui non
    #    si ripete niente. Che la riga sia DEL documento dell'URL lo controlla il
    #    service prima (`riga_del_padre_o_not_found`), perche' il verbo riceve
    #    la sola riga.
    def scambia_riga(self, riga_id: int, direzione: str) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT vendite.fn_documento_riga_scambia(%s, %s, %s)",
                [self._righe_sorgente, riga_id, direzione],
            )
            return int(fetchone_scalar(cursor))
