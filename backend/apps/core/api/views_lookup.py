# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API view per lookup anagrafiche e config cross-dominio.
#        Endpoint: tipi soggetto dettaglio, matrice indirizzi,
#        autocomplete comuni, search stradario.
# ------------------------------------------------------------

from __future__ import annotations

from django.http import JsonResponse
from apps.core.api.openapi_params import risposta_lookup
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request
from apps.core.api.base_views import DomainAPIView
from apps.core.api.constants import LOOKUP_COMUNI_LIMIT, LOOKUP_MAX_LIMIT, LOOKUP_STRADARIO_LIMIT
from apps.core.api.endpoint_helpers import get_scope_user_id

from apps.core.api.payload_validators import (
    parse_list_params,
    qp_bool_optional,
    qp_str,
    qp_uuid_optional,
    qp_int_optional,
)
from apps.core.api.success_responses import success_response
from apps.core.db.lookup_repository import LookupRepository
from apps.core.services.list_helpers import pagina_con_totale


class LookupTipiSoggettoDettaglioView(DomainAPIView):
    """Lista tipi soggetto dettaglio con natura e policy."""
    skip_area_check = True

    @extend_schema(
        responses={200: risposta_lookup("TipiSoggettoDettaglioResponse")},
    )
    # Scopo: Restituisce i tipi soggetto dettaglio con natura, CF/PIVA/dati societari policy.
    # Il frontend usa questi dati per guidare la visibilita' dei campi nel SoggettoForm.
    def get(self, request: Request) -> JsonResponse:
        repo = LookupRepository()
        results = repo.list_tipi_soggetto_dettaglio()
        return success_response({"results": results})


class LookupTipiRuoliPerNaturaView(DomainAPIView):
    """Tipi ruolo ammessi filtrati per natura soggetto."""
    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="natura_soggetto", type=str, required=False,
                description=(
                    "La natura (enum PF, PG, ENTE). Assente: tutti i tipi ruolo. Presente: i tipi "
                    "ruolo che oggi ammettono almeno una natura di dettaglio di quella natura, dal BB "
                    "del DB anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo (la regola del guard: "
                    "la matrice e il privato)."
                ),
            ),
        ],
        responses={200: risposta_lookup("TipiRuoliPerNaturaResponse")},
    )
    # Scopo: Restituisce i tipi ruolo ammessi per la natura, dal BB del DB
    #        `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` (R-A-2,
    #        2026-12-09; D-R-32 di brief-db-reseller, 2026-12-20).
    def get(self, request: Request) -> JsonResponse:
        natura = request.query_params.get("natura_soggetto") or None
        repo = LookupRepository()
        results = repo.list_tipi_ruoli_per_natura(natura_soggetto=natura)
        return success_response({"results": results})


class LookupFormeGiuridicheView(DomainAPIView):
    """Forme giuridiche con policy REA e capitale sociale."""
    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(name="tipo_soggetto_dettaglio_id", type=int, required=False),
        ],
        responses={200: risposta_lookup("FormeGiuridicheResponse")},
    )
    # Scopo: Restituisce forme giuridiche con policy, opzionalmente filtrate per tipo soggetto.
    def get(self, request: Request) -> JsonResponse:
        tipo_id = qp_int_optional(request.query_params.get("tipo_soggetto_dettaglio_id"), "tipo_soggetto_dettaglio_id", min_val=0)
        repo = LookupRepository()
        results = repo.list_forme_giuridiche(tipo_soggetto_dettaglio_id=tipo_id)
        return success_response({"results": results})


class LookupTipiIndirizzoNaturaView(DomainAPIView):
    """I tipi di indirizzo proponibili per un soggetto da creare, sulla natura."""
    skip_area_check = True

    @extend_schema(
        responses={200: risposta_lookup("TipiIndirizzoNaturaResponse")},
    )
    # Scopo: Il picker dei tipi di indirizzo del form di creazione del soggetto,
    #        sulla natura scelta nel form (`fn_tipi_indirizzo_proponibili_natura`):
    #        ogni tipo, con `obbligatorio`, `ammesso` e il motivo di chi non lo
    #        e'. Una natura senza matrice ammette tutti i tipi.
    def get(self, request: Request, tipo_soggetto_dettaglio_id: int) -> JsonResponse:
        results = LookupRepository().list_tipi_indirizzo_proponibili(
            "natura", tipo_soggetto_dettaglio_id,
        )
        return success_response({"results": results})


class LookupTipiIndirizzoTipoRuoloView(DomainAPIView):
    """I tipi di indirizzo proponibili per un ruolo da assegnare (codice_interno)."""
    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="soggetto_id", type=str, required=False,
                description="Il soggetto (uuid) a cui il ruolo si assegna. Assente finche' "
                            "non e' scelto: la natura non conta. Con il soggetto, i tipi "
                            "che la sua natura non ammette tornano `ammesso=false`.",
            ),
        ],
        responses={200: risposta_lookup("TipiIndirizzoTipoRuoloResponse")},
    )
    # Scopo: Il picker dei tipi di indirizzo dell'assegnazione di un ruolo
    #        (crea cliente, crea fornitore), sul tipo di ruolo e sul soggetto
    #        a cui si assegna (`fn_tipi_indirizzo_proponibili_tipo_ruolo`).
    #        `ruolo_gia_presente`: il soggetto il ruolo ce l'ha gia'.
    #        `soggetto_id` non uuid: 400 (un `%s::uuid` su una stringa
    #        qualunque sarebbe un 500).
    def get(self, request: Request, tipo_ruolo_codice: str) -> JsonResponse:
        soggetto_id = qp_uuid_optional(request.query_params.get("soggetto_id"), "soggetto_id")
        repo = LookupRepository()
        results = repo.list_tipi_indirizzo_proponibili_tipo_ruolo(
            tipo_ruolo_codice, soggetto_id,
        )
        # Col soggetto, anche se il ruolo ce l'ha gia': i suoi indirizzi ci sono.
        presente = soggetto_id is not None and repo.ruolo_gia_presente(
            tipo_ruolo_codice, soggetto_id,
        )
        return success_response({"results": results, "ruolo_gia_presente": presente})


class LookupUtilitiesPerRuoloView(DomainAPIView):
    """Utility ammesse per un tipo ruolo (codice_interno).

    Filtraggio strict: restituisce solo utility con riga ATTIVA in
    `config.utilities_tipi_ruolo` per il codice interno del ruolo.
    Riusabile cross-dominio (EF, FO, CL, ...).
    """
    skip_area_check = True

    @extend_schema(
        responses={200: risposta_lookup("UtilitiesPerRuoloResponse")},
    )
    # Scopo: Restituisce le utility ammesse per il tipo ruolo passato in path,
    # con filtro strict basato sulla matrice config.utilities_tipi_ruolo.
    def get(self, request: Request, tipo_ruolo_codice: str) -> JsonResponse:
        repo = LookupRepository()
        results = repo.list_utilities_per_ruolo(tipo_ruolo_codice)
        return success_response({"results": results})


class LookupUtilitiesPerEmittenteView(DomainAPIView):
    """Utility per popolare la combo "Utility" del FE: quelle che le aziende
    GESTISCONO (brief-db-utility-gestite-dall-emittente §10 R-2).

    - `?emittente_fiscale_id=<pk>`: le utility gestite da quell'azienda. Lo
      passano drawer e form, con l'azienda del documento.
    - senza: le utility gestite da almeno un'azienda del perimetro di chi
      chiede. Lo usano i filtri di lista.
    - `?ruolo=CL|FO|...`: in piu', ammesse per il ruolo del soggetto.
    - `?creazione_manuale=true`: in piu', solo quelle che non chiedono il PDP
      (`config.utilities.richiede_pdp = false`). Lo passa il drawer del
      cliente in creazione: il cliente creato a mano nasce su un'istanza
      fittizia, e su un'utility col PDP il salvataggio lo rifiuta
      (`ClientiService.crea_cliente`). Fino al 2026-12-01 la regola stava
      solo nella rotta `anagrafiche/utilities/manual-lookup/`, ritirata, che
      non filtrava per azienda.

    La regola sta nel BB del DB `anagrafiche.fn_utilities_emittente`
    (dettaglio nel repository, `list_utilities_per_emittente`).

    Default lato FE: `useUtilityDefaultId` legge il parametro
    `DEFAULT_UTILITY` e fa match `codice_interno -> id` sul set ritornato
    qui; se l'azienda non gestisce l'utility di default, il default non c'e'.
    """
    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="ruolo",
                type=str,
                location=OpenApiParameter.QUERY,
                description="Codice ruolo soggetto (es. CL, FO): le utility anche ammesse per quel ruolo.",
                required=False,
            ),
            OpenApiParameter(
                name="emittente_fiscale_id",
                type=int,
                location=OpenApiParameter.QUERY,
                description=(
                    "PK dell'azienda (emittente fiscale): le utility che gestisce. "
                    "Se omesso, quelle gestite da almeno un'azienda del perimetro."
                ),
                required=False,
            ),
            OpenApiParameter(
                name="creazione_manuale",
                type=bool,
                location=OpenApiParameter.QUERY,
                description=(
                    "true: solo le utility che non chiedono il PDP, le sole su cui "
                    "un cliente si crea a mano. Assente o false: tutte."
                ),
                required=False,
            ),
        ],
        responses={200: risposta_lookup("UtilitiesPerEmittenteResponse")},
    )
    # Scopo: Le utility gestite dall'azienda data, o dalle aziende del
    #        perimetro; con `ruolo`, anche ammesse per il ruolo del soggetto;
    #        con `creazione_manuale`, solo quelle senza PDP.
    def get(self, request: Request) -> JsonResponse:
        # `ruolo` e' il `codice_interno` del tipo ruolo, chiave tecnica: si confronta ESATTA, niente maiuscolo (Tid, 2026-11-04, brief-be-codice-maiuscolo §7.2).
        ruolo = (request.query_params.get("ruolo") or "").strip() or None
        emittente_fiscale_id = qp_int_optional(
            request.query_params.get("emittente_fiscale_id"), "emittente_fiscale_id", min_val=1,
        )
        creazione_manuale = qp_bool_optional(
            request.query_params.get("creazione_manuale"), "creazione_manuale", default=False,
        )
        results = LookupRepository().list_utilities_per_emittente(
            auth_user_id=get_scope_user_id(request),
            ruolo_codice_soggetto=ruolo,
            emittente_fiscale_id=emittente_fiscale_id,
            creazione_manuale=creazione_manuale,
        )
        return success_response({"results": results})


class LookupContiContabiliView(DomainAPIView):
    """Lookup dedicato conti contabili con filtro tipo (A=Acquisto, V=Vendita).

    Endpoint dedicato (non generico) perche' espone il campo `tipo_conto`
    che il lookup generico `/core/lookup/codici/?rel=config.conti_contabili`
    non restituisce. Usato dall'ArticoloDrawer per alimentare le combo
    conto_contabile_vendita (tipo=V) e conto_contabile_acquisto (tipo=A).
    """
    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="tipo",
                type=str,
                location=OpenApiParameter.QUERY,
                description="Filtro tipo conto: 'A' (acquisto) o 'V' (vendita). Omesso = tutti.",
                required=False,
            ),
        ],
        responses={200: risposta_lookup("ContiContabiliLookupResponse")},
    )
    # Scopo: Lista conti contabili filtrati per tipo (A/V) per le combo articolo.
    def get(self, request: Request) -> JsonResponse:
        tipo = (request.query_params.get("tipo") or "").strip().upper() or None
        repo = LookupRepository()
        results = repo.list_conti_contabili(tipo=tipo)
        return success_response({"results": results})


class LookupTipiEntitaView(DomainAPIView):
    """GET /api/v1/core/lookup/tipi-entita/ — il vocabolario di `config.tipi_entita`.

    Lookup dedicato (api.md §Lookup dedicato): la tabella ha PK `codice` testo
    e nessun `id`/`descrizione`, quindi il generico non la serve; e cio' che
    il client vuole e' l'`etichetta_key` che il DB DICHIARA per ogni tipo, non
    una descrizione — l'etichetta si risolve nei locales (`labelOrCode`).
    ⭐ Nasce il 2026-09-19 perche' la tendina «Entita'» del giornale
    trasversale si era ricopiata sette codici a mano, e il catalogo ne aveva
    gia' nove: un vocabolario del DB si legge, non si specchia.
    Cross-dominio (`skip_area_check`): lo consumano vendite, amm-software e,
    in prospettiva, il resolver dei bersagli di `core`.
    """
    skip_area_check = True

    @extend_schema(
        responses={200: risposta_lookup("TipiEntitaLookupResponse", riga=inline_serializer(
            name="TipoEntitaLookupRow",
            fields={
                "codice": serializers.CharField(),
                "etichetta_key": serializers.CharField(),
                "key_selector": serializers.CharField(),
            },
        ))},
    )
    # Scopo: Restituisce i tipi di entita' vivi, con l'indirizzo i18n dichiarato dal DB.
    def get(self, request: Request) -> JsonResponse:
        return success_response({"results": LookupRepository().list_tipi_entita()})


class LookupAzioniRigaView(DomainAPIView):
    """GET /api/v1/core/lookup/azioni-riga/ — il registro `config.azioni_riga`.

    Lookup dedicato (api.md §Lookup dedicato): per ogni azione di riga, le
    colonne della sua superficie col motivo del pulsante spento
    (`colonna_motivo`) e la sua chiave i18n (`colonna_motivo_chiave`). Il BB
    del pulsante di riga del frontend le legge da qui: un'azione di riga nuova
    si aggiunge con una riga di registro, senza un pulsante nuovo
    (brief-modello-documento-vendita §15.11.1, BE-3).
    Cross-dominio (`skip_area_check`): il registro serve le liste di ogni
    documento, non di un'area sola.
    """
    skip_area_check = True

    @extend_schema(
        responses={200: risposta_lookup("AzioniRigaLookupResponse", riga=inline_serializer(
            name="AzioneRigaLookupRow",
            fields={
                "codice_interno": serializers.CharField(),
                "colonna_motivo": serializers.CharField(),
                "colonna_motivo_chiave": serializers.CharField(),
            },
        ))},
    )
    # Scopo: Restituisce le azioni di riga attive con le due colonne del motivo.
    def get(self, request: Request) -> JsonResponse:
        return success_response({"results": LookupRepository().list_azioni_riga()})


class LookupSistemaCodiciView(DomainAPIView):
    """GET verifica configurazione sistema codici per schema/tabella/colonna."""
    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(name="schema", type=str, required=True),
            OpenApiParameter(name="tabella", type=str, required=True),
            OpenApiParameter(name="colonna", type=str, required=False),
        ],
        responses={200: inline_serializer(
            name="SistemaCodiciResponse",
            fields={"data": serializers.DictField()},
        )},
    )
    # Scopo: Verifica se esiste configurazione sistema codici.
    #        Se configurato: auto=true, il codice viene generato dal DB.
    #        Se non configurato: auto=false, il codice deve essere inserito manualmente.
    # ⛔ `schema` e `tabella` sono obbligatori: assenti o vuoti → 400
    #    `E_VALIDATION_INPUT`. Fino al 2026-10-14 valevano "" e la risposta era
    #    «non configurato», cioe' un «scrivi il codice a mano» detto a una
    #    domanda mai fatta (§6 di analisi-be-difetti-emersi-verifica-doc-api-core).
    def get(self, request: Request) -> JsonResponse:
        schema = qp_str(request.query_params.get("schema"))
        tabella = qp_str(request.query_params.get("tabella"))
        if not schema or not tabella:
            mancanti = [nome for nome, valore in (("schema", schema), ("tabella", tabella)) if not valore]
            raise ValueError(f"Parametri obbligatori mancanti: {', '.join(mancanti)}.")
        colonna = qp_str(request.query_params.get("colonna")) or "codice"
        repo = LookupRepository()
        config = repo.get_sistema_codici(schema, tabella, colonna)
        if config:
            return success_response({
                "auto": config["usa_sequenza"],
                "prefisso": config["prefisso"],
                "separatore": config["separatore"],
                "lunghezza_numero": config["lunghezza_numero"],
            })
        return success_response({"auto": False})


class LookupComuniView(DomainAPIView):
    """Autocomplete comuni con ricerca ILIKE."""
    skip_area_check = True
    is_search_endpoint = True

    @extend_schema(
        parameters=[
            OpenApiParameter(name="search", type=str, required=False,
                             description="Ricerca ILIKE su denominazione comune."),
            OpenApiParameter(name="limit", type=int, required=False,
                             description=f"Righe massime (default {LOOKUP_COMUNI_LIMIT}, max {LOOKUP_MAX_LIMIT}; oltre: 400)."),
            OpenApiParameter(name="offset", type=int, required=False,
                             description="Offset paginazione (default 0)."),
        ],
        responses={200: inline_serializer(
            name="ComuniAutocompleteResponse",
            fields={
                "data": inline_serializer(name="ComuniAutocompleteData", fields={
                    "count": serializers.IntegerField(),
                    "results": serializers.ListField(child=serializers.DictField()),
                }),
            },
        )},
    )
    # Scopo: Ricerca comuni per autocomplete. Accetta search ILIKE su denominazione.
    # Restituisce id, descrizione, provincia_sigla con paginazione.
    def get(self, request: Request) -> JsonResponse:
        p = parse_list_params(request.query_params, default_limit=LOOKUP_COMUNI_LIMIT, max_limit=LOOKUP_MAX_LIMIT)

        repo = LookupRepository()
        results, total_count = repo.search_comuni(
            search=p["search"], limit=p["limit"], offset=p["offset"],
        )
        return success_response(pagina_con_totale(results, total_count))


class SearchStradarioView(DomainAPIView):
    """Autocomplete vie (stradario) per comune."""
    skip_area_check = True
    is_search_endpoint = True

    @extend_schema(
        parameters=[
            OpenApiParameter(name="comune_id", type=int, required=False,
                             description="ID comune per filtrare le vie."),
            OpenApiParameter(name="search", type=str, required=False,
                             description="Ricerca su toponimo + denominazione via."),
            OpenApiParameter(name="limit", type=int, required=False,
                             description=f"Righe massime (default {LOOKUP_STRADARIO_LIMIT}, max {LOOKUP_MAX_LIMIT}; oltre: 400)."),
        ],
        responses={200: risposta_lookup("StradarioSearchResponse")},
    )
    # Scopo: Ricerca vie per autocomplete. Chiama script.fn_search_stradario.
    # Il frontend usa questo endpoint dopo che l'utente ha selezionato un comune.
    # Restituisce stradario_id, via_completa, comune, provincia, CAP.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        comune_id = qp_int_optional(qp.get("comune_id"), "comune_id", min_val=0)
        # Oltre il tetto e' un 400, non un clamp muto (fino al 2026-12-08 il
        # `limit` si riportava a 100 in silenzio).
        p = parse_list_params(qp, default_limit=LOOKUP_STRADARIO_LIMIT, max_limit=LOOKUP_MAX_LIMIT)

        repo = LookupRepository()
        results = repo.search_stradario(
            comune_id=comune_id, search=p["search"], limit=p["limit"],
        )
        return success_response({"results": results})


class SearchStradarioGeneraleView(DomainAPIView):
    """Autocomplete vie su stradario_generale (senza comune/CAP) per via nuova."""
    skip_area_check = True
    is_search_endpoint = True

    @extend_schema(
        parameters=[
            OpenApiParameter(name="search", type=str, required=True,
                             description="Ricerca su indirizzo_normalizzato (min 2 caratteri)."),
            OpenApiParameter(name="toponomastica_id", type=int, required=False,
                             description="Filtro opzionale per tipo strada."),
            OpenApiParameter(name="limit", type=int, required=False,
                             description=f"Righe massime (default {LOOKUP_STRADARIO_LIMIT}, max {LOOKUP_MAX_LIMIT}; oltre: 400)."),
        ],
        responses={200: risposta_lookup("StradarioGeneraleSearchResponse")},
    )
    # Scopo: Ricerca vie su stradario_generale per autocomplete via nuova.
    # L'utente cerca una via in tutta Italia, poi sceglie comune e CAP separatamente.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        toponomastica_id = qp_int_optional(qp.get("toponomastica_id"), "toponomastica_id", min_val=0)
        p = parse_list_params(qp, default_limit=LOOKUP_STRADARIO_LIMIT, max_limit=LOOKUP_MAX_LIMIT)

        repo = LookupRepository()
        results = repo.search_stradario_generale(
            search=p["search"], toponomastica_id=toponomastica_id, limit=p["limit"],
        )
        return success_response({"results": results})
