# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: LA PARTENZA di una lista configurabile — l'ordinamento e la misura —
#        applicata dal backend in un punto solo. La misura (BE10, 2026-11-22)
#        e' in fondo al file, con le colonne il cui vuoto si ordina come il
#        massimo (brief-db-lista-colonna-vuoto-in-ordine, 2026-11-24); qui
#        sotto l'ordinamento.
#        L'ORDINAMENTO DI PARTENZA di una lista configurabile, applicato dal
#        backend in un punto solo (BE25 (2) di brief-db-revisione-ui, Q37 (a)
#        di Tid del 2026-11-20; la sede centrale approvata da Tid il
#        2026-11-22). Una GET di una lista che dichiara `lista_codice` e non
#        porta `order_by` riceve l'ordinamento risolto dal DB
#        (`ui.fn_ordinamento_lista`: il preset di base dell'utente, senza le
#        colonne che non puo' ordinare, col campo sorgente), e la risposta lo
#        dice in `meta.ordinamento`.
# Note: ⭐ PERCHE' QUI E NON IN OGNI VISTA. Prima lo stesso fatto stava in tre
#       sedi che dovevano concordare: l'`ordinamento_default` del preset,
#       l'`orderBy` dello store e il `default` del repository. La base view
#       conosce gia' la lista (`lista_codice`, lo stesso attributo del cancello
#       di perimetro) e l'utente: mettere l'ordinamento risolto nella RICHIESTA
#       lo fa arrivare a ogni lettore a valle senza toccarlo —
#       `parse_list_params`, le letture dirette della query e l'export, che
#       dichiara anche lui `lista_codice`. Un ordinamento scritto vista per
#       vista sarebbe stato ottanta copie della stessa regola.
#       ⚠️ Si applica la PRIMA voce del preset: `sql_order_clause` ordina per
#       una colonna piu' lo spareggio tecnico (deciso da Tid il 2026-11-22). Un
#       ordinamento a piu' voci sara' un'estensione di quel BB.
#       ⚠️ Il `default` del repository resta, ed e' la regola dell'API SENZA
#       preset: vale quando la lista non ha un preset di base o il preset non
#       dichiara un ordinamento (la funzione risponde con un elenco vuoto).
#       ⛔ Una richiesta che porta `order_by` non si tocca: il clic
#       dell'operatore sull'intestazione vince, e non si ricorda (Q39 §6).
#       ⭐ PROPOSTO, NON APPLICATO (`/verifica` del 2026-11-22). La base view
#       mette la voce nella query; la sede unica della risoluzione delle chiavi
#       (`apps.core.db._helpers.colonna_ordinamento`) la conferma quando sta
#       nella whitelist del repository, e solo allora la risposta la dice in
#       `meta.ordinamento`. Una lista che ordina nel browser non risolve
#       chiavi e non dice niente. Una chiave fuori whitelist (una colonna
#       `ordinabile` a catalogo, che l'amministratore puo' accendere, su un
#       campo che il codice non sa ordinare) e' `OrdinamentoPropostoRifiutato`:
#       la base view ritira la proposta, scrive il difetto nel log e rilegge la
#       lista senza (`ritira_ordinamento_di_partenza`). Senza, ogni apertura
#       della lista sarebbe un 400 su una richiesta che non ordinava niente.
#       Per le colonne del SEED il presidio resta statico:
#       `test_whitelist_copre_le_colonne_ordinabili` e
#       `test_ogni_lista_codice_ha_la_whitelist_a_registro`.
# ------------------------------------------------------------

from __future__ import annotations

import logging
from typing import Any

from apps.core.db.lista_catalogo_repository import (
    fetch_campi_bloccati,
    fetch_colonne_vuoto_massimo,
    fetch_misura_lista,
    fetch_ordinamento_lista,
)
from apps.core.services.permissions_resolver import PermissionResolver
from apps.core.services.request_context import (
    campi_bloccati,
    imposta_campi_bloccati,
    imposta_misura_di_partenza,
    imposta_vuoti_come_massimo,
    proponi_ordinamento,
)

logger = logging.getLogger(__name__)

# I metodi che leggono una lista. Le scritture non si ordinano.
_METODI_DI_LETTURA = frozenset({"GET", "HEAD"})


# Scopo: per CHI si risolve la partenza della lista: l'utente e l'emittente
#        della risoluzione della configurazione
#        (`PermissionResolver.get_emittente_for_user`, lo stesso di
#        `UiService.get_lista_config`: ordine e misura sono quelli che l'utente
#        vede). Regola del 2 (ok Tid, 2026-11-22): la leggono l'ordinamento e
#        la misura.
def _per_chi(user: Any) -> dict[str, Any]:
    return {
        "auth_user_id": user.id,
        "emittente_fiscale_id": PermissionResolver.get_emittente_for_user(user),
    }


# Scopo: la LETTURA dei fatti, in una funzione sola: l'ordinamento risolto
#        della lista per l'utente.
# ⭐ E' il punto che i test API senza DB mockano (`JwtMockedApiTest`), come lo
#    scope del cancello di perimetro: si spegne la lettura, non il BB.
def ordinamento_risolto(lista_codice: str, *, user: Any) -> list[dict[str, str]]:
    return fetch_ordinamento_lista(lista_codice, **_per_chi(user))


# Scopo: applica alla richiesta l'ordinamento di partenza della lista, se la
#        richiesta non ne porta uno. Scrive `order_by`/`order_dir` nella query
#        della richiesta e lo PROPONE (il `meta` lo dice se il repository
#        lo accetta).
# Perimetro: solo GET/HEAD di un utente autenticato; la lettura e'
#        `ordinamento_risolto`.
# Risultato atteso: niente; la richiesta e' cambiata solo se c'era un
#        ordinamento da applicare.
def applica_ordinamento_di_partenza(request: Any, *, lista_codice: str) -> None:
    if request.method not in _METODI_DI_LETTURA:
        return
    query = request._request.GET
    if (query.get("order_by") or "").strip():
        return
    voci = ordinamento_risolto(lista_codice, user=request.user)
    prima = next((v for v in voci if v.get("campo_sorgente")), None)
    if prima is None:
        return
    ordinamento = {
        "order_by": str(prima["campo_sorgente"]),
        "order_dir": str(prima["dir"]),
        "col": str(prima["col"]),
    }
    # ⚠️ La query di Django e' immutabile: se ne mette una copia al suo posto.
    #    `request.query_params` di DRF e' la stessa `_request.GET`, quindi la
    #    vedono tutti e due i modi di leggerla.
    nuova = query.copy()
    nuova["order_by"] = ordinamento["order_by"]
    nuova["order_dir"] = ordinamento["order_dir"]
    nuova._mutable = False
    # La query di prima, per `ritira_ordinamento_di_partenza`.
    request._request._query_senza_ordinamento_di_partenza = query
    request._request.GET = nuova
    # ⭐ PROPOSTO, non applicato: lo diventa quando il repository risolve la
    #    chiave nella sua whitelist (`colonna_ordinamento`). Solo allora la
    #    risposta lo dice in `meta.ordinamento`.
    proponi_ordinamento(ordinamento)


# Scopo: ritira la proposta: rimette la query della richiesta com'era e
#        dimentica l'ordinamento proposto. La chiama `DomainAPIView` quando il
#        repository rifiuta la chiave proposta (`OrdinamentoPropostoRifiutato`),
#        prima di rileggere la lista: la richiesta torna «senza ordinamento»,
#        direzione compresa, qualunque sia il modo in cui il repository legge
#        `order_by` e `order_dir`.
# ⚠️ Il rifiuto e' un difetto del CATALOGO, non dell'operatore: una colonna
#    `ordinabile` (la puo' accendere l'amministratore) su un campo che il
#    repository non sa ordinare, messa in testa al preset. Si scrive nel log
#    perche' qualcuno la corregga; la lista intanto si apre col suo default.
def ritira_ordinamento_di_partenza(request: Any, *, lista_codice: str) -> None:
    django_request = request._request
    originale = getattr(django_request, "_query_senza_ordinamento_di_partenza", None)
    if originale is not None:
        logger.warning(
            "ordinamento_di_partenza.rifiutato lista=%s order_by=%s: la colonna "
            "del preset e' ordinabile a catalogo ma fuori dalla whitelist del "
            "repository; la lista si legge col suo default.",
            lista_codice, django_request.GET.get("order_by"),
        )
        django_request.GET = originale
        del django_request._query_senza_ordinamento_di_partenza
    proponi_ordinamento(None)


# Scopo: la LETTURA della misura di partenza: quante righe per pagina mostra
#        la lista all'utente (`ui.fn_misura_lista`, la regola della
#        configurazione della lista).
# ⭐ Come `ordinamento_risolto`, e' il punto che `JwtMockedApiTest` mocka.
def misura_risolta(lista_codice: str, *, user: Any) -> int:
    return fetch_misura_lista(lista_codice, **_per_chi(user))


# Scopo: LA MISURA DI PARTENZA di una lista configurabile (BE10 di
#        brief-db-revisione-ui, Q11-bis; sede decisa da Tid il 2026-11-22):
#        una GET che non porta `limit` riceve le righe per pagina della
#        configurazione della lista, non la costante `DEFAULT_LIMIT`, che resta
#        la regola dell'API per gli endpoint fuori catalogo.
# Note: ⭐ NON si scrive nella query, a differenza dell'ordinamento. `limit` ha
#       un lettore solo, `pagina_da_query`, e lui deve sapere da dove viene il
#       numero: un `limit` del client oltre il tetto della view e' un 400, la
#       misura oltre il tetto e' un difetto del catalogo, e si riporta al tetto
#       con un warning (Tid, 2026-11-22). Qui si registra la LETTURA, non il
#       numero: la paga solo la richiesta che pagina davvero.
#       ⚠️ Il `default_limit` di una view con `lista_codice` non vale piu':
#       vince la misura della lista (Tid, 2026-11-22). Il tetto (`max_limit`)
#       resta della view.
# Perimetro: solo GET/HEAD di un utente autenticato, senza `limit` in query.
def applica_misura_di_partenza(request: Any, *, lista_codice: str) -> None:
    if request.method not in _METODI_DI_LETTURA:
        return
    if request._request.GET.get("limit") is not None:
        return
    user = request.user
    imposta_misura_di_partenza(lambda: misura_risolta(lista_codice, user=user))


# Scopo: la LETTURA delle colonne della lista il cui vuoto si ordina come il
#        massimo (`ui.lista_colonna.vuoto_ordinato_come_massimo`). E' un fatto
#        del CATALOGO, uguale per ogni utente: non passa da `_per_chi`.
# ⭐ Come `misura_risolta`, e' il punto che `JwtMockedApiTest` mocka.
def vuoti_come_massimo_risolti(lista_codice: str) -> frozenset[str]:
    return fetch_colonne_vuoto_massimo(lista_codice)


# Scopo: DOVE VA IL VUOTO quando la lista ordina, dichiarato nel catalogo
#        (brief-db-lista-colonna-vuoto-in-ordine, decisioni di Tid del
#        2026-11-24): la base view registra la LETTURA delle colonne della sua
#        lista il cui vuoto vuol dire «senza fine», e il BB dell'ordinamento
#        (`sql_order_direction_lista`, la sede unica della direzione) la
#        consulta quando risolve una colonna. Sulle colonne dichiarate il
#        vuoto va in fondo nel crescente e in testa nel decrescente.
# Note: ⭐ PERCHE' QUI E NON NELLE WHITELIST. Fino al 2026-11-24 l'eccezione
#       era scritta a mano come `COALESCE(col, 'infinity')` in ogni whitelist
#       che se ne ricordava; tre non se ne ricordavano. La view conosce la
#       sua lista, e il repository ordina dal BB: la dichiarazione arriva a
#       ogni lettore che compone la direzione con `sql_order_direction_lista`
#       (o `sql_order_clause`), come l'ordinamento di partenza. ⛔ Una chiamata
#       diretta a `sql_order_direction` non la riceve: cinque `ORDER BY`
#       composti a mano lo facevano, portati sul BB dalla `/verifica` del
#       2026-11-24 (presidio in `core/tests/test_vuoto_come_massimo_seed.py`).
#       ⚠️ La dichiarazione vale per TUTTA la richiesta: un repository di
#       un'altra lista chiamato dallo stesso handler, con una chiave dallo
#       stesso nome, la riceverebbe. Limite dichiarato, nessun caso oggi.
#       ⚠️ Su ogni metodo, non solo GET: e' una lettura pigra, la paga solo
#       chi ordina davvero per una colonna (un export in POST compreso).
#       ⚠️ Una lista che il backend ordina FUORI da una view con `lista_codice`
#       (un servizio interno, un tool) non riceve la dichiarazione: vale la
#       regola generale, il vuoto come il minimo.
def applica_vuoti_come_massimo(request: Any, *, lista_codice: str) -> None:
    imposta_vuoti_come_massimo(lambda: vuoti_come_massimo_risolti(lista_codice))


# Scopo: la LETTURA dei campi che l'utente corrente ha `BLOCCATO` nella lista.
# ⭐ Come `misura_risolta`, e' il punto che `JwtMockedApiTest` mocka.
def campi_bloccati_risolti(lista_codice: str) -> frozenset[str]:
    return fetch_campi_bloccati(lista_codice)


# Scopo: IL PERMESSO DI COLONNA SUL DATO (D-VS-4, Tid 2026-12-25; S-9 di
#        brief-be-fe-db-verifica-sicurezza-2026-12): la base view registra la
#        lettura dei campi bloccati della sua lista, e `success_response` li
#        toglie dalle righe. Fino a quel giorno `BLOCCATO` nascondeva la colonna
#        a video e nell'export, ma il valore viaggiava nel JSON.
# ⛔ Non e' nelle viste ne' nei repository: una lista nuova che dichiara
#    `lista_codice` e' coperta senza ricordarsene.
# ⚠️ Vale per le RIGHE di una lista: il dettaglio dell'entita' ha i suoi
#    permessi, di area e di oggetto.
# ⛔ E una colonna bloccata non si ORDINA (B-30 dello stesso brief): l'ordine
#    delle righe direbbe chi ha il valore piu' alto. Un `order_by` chiesto dal
#    client su un campo bloccato e' lo stesso 400 di una chiave fuori whitelist.
# ⚠️ Si guarda la richiesta, non `colonna_ordinamento`: li' arriva anche il
#    default della view, che il client non ha chiesto, e rifiutarlo chiuderebbe
#    la lista. La proposta del preset la filtra gia' il DB (`ui.fn_ordinamento_lista`):
#    per questo va chiamata PRIMA di `applica_ordinamento_di_partenza`.
def applica_campi_bloccati(request: Any, *, lista_codice: str) -> None:
    if request.method not in _METODI_DI_LETTURA:
        return
    imposta_campi_bloccati(lambda: campi_bloccati_risolti(lista_codice))
    chiesto = (request._request.GET.get("order_by") or "").strip()
    if chiesto and chiesto in campi_bloccati():
        raise ValueError("order_by_invalid")
