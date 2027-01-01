# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il negozio dell'area clienti visto dal cliente: una chiamata per
#        funzione `shop.fn_*` (brief-negozio-area-clienti §4.5).
# Note: ⛔ Qui non c'e' una regola. Chi e' il cliente lo legge il DB dalla veste
#       della sessione (GUC), e prezzi, IVA, stati e motivi escono gia' fatti:
#       le funzioni sono SECURITY DEFINER perche' il cliente, con la sua RLS,
#       leggerebbe un prezzo assente e un'IVA sbagliata senza errore. ⛔ Non si
#       chiama il risolutore del prezzo ne' quello dell'IVA dalla sua sessione.
# ------------------------------------------------------------

from __future__ import annotations

from datetime import date
from decimal import Decimal
from typing import Any

from django.db import connection

from apps.core.db._helpers import fetch_paged_with_total, jsonb_out, row_to_dict, rows_to_list
from apps.core.db.sql_write_helpers import esegui_verbo

# Le colonne si nominano: `totale_righe`, ripetuta su ogni riga, e' il totale
# della pagina e non un campo dell'articolo o dell'ordine.
_SQL_CATALOGO = """
    SELECT c.articolo_id, c.codice, c.descrizione, c.immagine_id, c.uom_id, c.uom_codice,
           c.imponibile, c.aliquota, c.prezzo_con_iva, c.ordinabile, c.omaggio,
           c.richiedibile, c.motivo_key, c.nel_carrello, c.passo,
           c.totale_righe AS total_count
      FROM shop.fn_catalogo(%s::bigint, %s::text, %s::bigint, %s::integer, %s::integer) c
"""
_SQL_ORDINI = """
    SELECT o.ordine_id, o.numero, o.data, o.stato, o.stato_descrizione, o.cliente_id,
           o.utility_descrizione, o.fornitura_indirizzo, o.totale_con_iva, o.canale_origine,
           o.totale_righe AS total_count
      FROM shop.fn_ordini(%s::integer, %s::integer, %s::date, %s::date) o
"""
# Le colonne di una fornitura: le stesse da `fn_forniture` e dal verbo che ne
# cambia la consegna abituale.
_COLONNE_FORNITURA = (
    "f.cliente_id, f.utility_id, f.utility_descrizione, f.fornitura_indirizzo, "
    "f.consegna_origine, f.consegna_indirizzo_id, f.consegna_indirizzo, f.consegna_scelta, "
    "f.consegna_modificabile, f.fatturazione_indirizzo"
)


class NegozioRepository:
    """Letture e verbi del cliente nel negozio."""

    # =================================================================
    # Letture
    # =================================================================

    # Scopo: i clienti della veste per cui il negozio e' aperto.
    def list_clienti(self) -> list[dict[str, Any]]:
        return self._righe("SELECT * FROM shop.fn_clienti_negozio()", [])

    # Scopo: le categorie con almeno un articolo che il cliente vede.
    def list_categorie(self, cliente_id: int) -> list[dict[str, Any]]:
        return self._righe("SELECT * FROM shop.fn_categorie(%s::bigint)", [cliente_id])

    # Scopo: gli indirizzi fra cui il cliente sceglie la consegna.
    def list_indirizzi_consegna(self, cliente_id: int) -> list[dict[str, Any]]:
        return self._righe("SELECT * FROM shop.fn_indirizzi_consegna(%s::bigint)", [cliente_id])

    # Scopo: una pagina del catalogo e il totale degli articoli.
    # ⚠️ La finestra la prende la funzione, non un `LIMIT` in coda: il conteggio
    #    di ripiego (pagina oltre l'ultima) e' la stessa funzione su una riga.
    def list_catalogo(
        self, cliente_id: int, *, ricerca: str | None, categoria_id: int | None,
        limit: int, offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        filtri = [cliente_id, ricerca, categoria_id]
        return fetch_paged_with_total(
            _SQL_CATALOGO, [*filtri, limit, offset], offset=offset,
            fallback_count_sql=(
                "SELECT c.totale_righe FROM shop.fn_catalogo("
                "%s::bigint, %s::text, %s::bigint, 1, 0) c"
            ),
            fallback_params=filtri,
        )

    # Scopo: una pagina di «I miei ordini», su tutti i clienti della veste, con
    #        la data dell'ordine nel periodo (estremi compresi, tutti e due
    #        facoltativi).
    # ⛔ Il periodo va anche al conteggio di ripiego: senza, il totale di una
    #    pagina oltre l'ultima sarebbe quello di tutti gli ordini.
    def list_ordini(
        self, *, limit: int, offset: int, dal: date | None = None, al: date | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        return fetch_paged_with_total(
            _SQL_ORDINI, [limit, offset, dal, al], offset=offset,
            fallback_count_sql=(
                "SELECT o.totale_righe FROM shop.fn_ordini(1, 0, %s::date, %s::date) o"
            ),
            fallback_params=[dal, al],
        )

    # Scopo: le forniture della veste, anche a negozio chiuso, con la consegna
    #        abituale e la fatturazione.
    def list_forniture(self) -> list[dict[str, Any]]:
        return self._righe(
            f"SELECT {_COLONNE_FORNITURA} FROM shop.fn_forniture() f",  # noqa: S608 — colonne da costante del modulo
            [],
        )

    # Scopo: il file di un'immagine, se e' di un articolo che il cliente vede:
    #        `storage_key`, `mime_type`, `sha256`. Altrimenti il DB solleva
    #        `E_ARTICOLO_IMMAGINE_NON_TROVATA`.
    # ⛔ Non `fn_articolo`: calcolerebbe i prezzi a ogni miniatura.
    def get_immagine(self, cliente_id: int, immagine_id: int) -> dict[str, Any]:
        return self._riga(
            "SELECT i.storage_key, i.mime_type, i.sha256 "
            "FROM shop.fn_immagine(%s::bigint, %s::bigint) i",
            [cliente_id, immagine_id],
        )

    # Scopo: l'ultimo PDF valido di un ordine del cliente: `storage_key`,
    #        `file_name`, `mime_type`, `sha256`. Non lo produce: se manca il DB
    #        solleva `E_SHOP_PDF_NON_DISPONIBILE`.
    def get_ordine_pdf(self, ordine_id: int) -> dict[str, Any]:
        return self._riga(
            "SELECT p.storage_key, p.file_name, p.mime_type, p.sha256 "
            "FROM shop.fn_ordine_pdf(%s::bigint) p",
            [ordine_id],
        )

    # Scopo: lo stesso per una fattura del cliente; esce dopo l'invio allo SDI.
    def get_fattura_pdf(self, fattura_id: int) -> dict[str, Any]:
        return self._riga(
            "SELECT p.storage_key, p.file_name, p.mime_type, p.sha256 "
            "FROM shop.fn_fattura_pdf(%s::bigint) p",
            [fattura_id],
        )

    # Scopo: la scheda di un articolo che il cliente vede.
    def get_articolo(self, cliente_id: int, articolo_id: str) -> dict[str, Any]:
        return self._oggetto(
            "SELECT shop.fn_articolo(%s::bigint, %s::uuid)", [cliente_id, articolo_id],
        )

    # Scopo: il carrello aperto; senza carrello, la stessa forma vuota.
    def get_carrello(self, cliente_id: int) -> dict[str, Any]:
        return self._oggetto("SELECT shop.fn_carrello(%s::bigint)", [cliente_id])

    # Scopo: il dettaglio di un ordine del cliente.
    def get_ordine(self, ordine_id: int) -> dict[str, Any]:
        return self._oggetto("SELECT shop.fn_ordine(%s::bigint)", [ordine_id])

    # =================================================================
    # Verbi: rendono il carrello riletto; la conferma, l'ordine nato
    # =================================================================

    # Scopo: mette un articolo, ne cambia quantita' o unita'; zero lo toglie.
    #        `uom_id` None = l'unita' predefinita.
    def carrello_metti(
        self, cliente_id: int, articolo_id: str, *, uom_id: int | None, quantita: Decimal,
    ) -> dict[str, Any]:
        return self._oggetto(
            "SELECT shop.fn_carrello_metti(%s::bigint, %s::uuid, %s::bigint, %s::numeric)",
            [cliente_id, articolo_id, uom_id, quantita],
        )

    # Scopo: sceglie l'indirizzo di consegna, per origine e chiave.
    def carrello_consegna(
        self, cliente_id: int, *, origine: str, indirizzo_id: int,
    ) -> dict[str, Any]:
        return self._oggetto(
            "SELECT shop.fn_carrello_consegna(%s::bigint, %s::text, %s::bigint)",
            [cliente_id, origine, indirizzo_id],
        )

    # Scopo: sceglie la consegna abituale di una fornitura; rende la fornitura
    #        riletta. Vale dal carrello successivo.
    def consegna_abituale_scegli(
        self, cliente_id: int, *, origine: str, indirizzo_id: int,
    ) -> dict[str, Any]:
        return self._riga(
            f"SELECT {_COLONNE_FORNITURA} "  # noqa: S608 — colonne da costante del modulo, i valori sono parametri
            "FROM shop.fn_consegna_abituale_scegli(%s::bigint, %s::text, %s::bigint) f",
            [cliente_id, origine, indirizzo_id],
        )

    # Scopo: chiede il prezzo di una riga, anche di una con la risposta scaduta.
    def carrello_chiedi_prezzo(self, cliente_id: int, riga_id: int) -> dict[str, Any]:
        return self._oggetto(
            "SELECT shop.fn_carrello_chiedi_prezzo(%s::bigint, %s::bigint)", [cliente_id, riga_id],
        )

    # Scopo: dal carrello all'ordine confermato, con la versione e il totale che
    #        il cliente ha visto. Un carrello gia' confermato rende lo stesso
    #        ordine.
    def carrello_conferma(
        self, cliente_id: int, *, carrello_id: int, versione: int, totale: Decimal,
    ) -> dict[str, Any]:
        return self._oggetto(
            "SELECT shop.fn_carrello_conferma(%s::bigint, %s::bigint, %s::integer, %s::numeric)",
            [cliente_id, carrello_id, versione, totale],
        )

    # =================================================================

    @staticmethod
    def _righe(sql: str, params: list[Any]) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return rows_to_list(cursor)

    # Scopo: una funzione che rende UNA riga: risponde o solleva.
    @staticmethod
    def _riga(sql: str, params: list[Any]) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            riga = row_to_dict(cursor)
        assert riga is not None, "una funzione a una riga risponde o solleva"
        return riga

    # Scopo: una funzione che rende un oggetto `jsonb`: risponde o solleva.
    @staticmethod
    def _oggetto(sql: str, params: list[Any]) -> dict[str, Any]:
        return jsonb_out(esegui_verbo(sql, params))


class NegozioInvioRepository:
    """Il lavoro del processo delle mail e i suoi tre esiti.

    ⛔ Risponde solo all'identita' viva di `invia_conferme_negozio`: da ogni
    altra sessione e' `E_PERMESSO_NEGATO`.
    """

    # Scopo: le mail ancora da mandare per l'azienda dell'identita', le piu'
    #        vecchie prima.
    def list_lavoro(self, limite: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute("SELECT * FROM shop.fn_invio_lavoro(%s::integer)", [limite])
            return rows_to_list(cursor)

    # Scopo: lega la bozza alla riga di lavoro, PRIMA di confermarla.
    def lega_bozza(self, tipo: str, lavoro_id: int, email_id: int) -> None:
        esegui_verbo(
            "SELECT shop.fn_invio_bozza(%s::text, %s::bigint, %s::bigint)",
            [tipo, lavoro_id, email_id],
        )

    # Scopo: la bozza e' confermata: da qui lo stato lo dice la posta.
    def segna_partito(self, tipo: str, lavoro_id: int) -> None:
        esegui_verbo("SELECT shop.fn_invio_partito(%s::text, %s::bigint)", [tipo, lavoro_id])

    # Scopo: un tentativo non riuscito. Rende lo stato scritto: `DA_FARE` (si
    #        riprova) o `FALLITA` (la fa ripartire un operatore).
    def segna_fallito(self, tipo: str, lavoro_id: int, errore: str) -> str:
        return esegui_verbo(
            "SELECT shop.fn_invio_fallito(%s::text, %s::bigint, %s::text)",
            [tipo, lavoro_id, errore],
        )
