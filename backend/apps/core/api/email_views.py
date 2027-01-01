# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API email per operatori: outbox (bozze), allegati, log.
#        Visibilita' basata su ambito e reparto dell'operatore.
# Note: ⭐ CHI VEDE QUALE MAIL LO DECIDE IL DATABASE, non queste view: le policy
#       RLS di `config.email_log`, `config.email_outbox` e
#       `config.email_allegato` passano tutte da `script.fn_scope_email_ambito`
#       (SISTEMA: super admin; REPARTO: stesso reparto; OPERATORE: l'autore;
#       sempre in AND con l'emittente nel perimetro), in lettura e in scrittura.
#       Una bozza o un allegato fuori perimetro qui arriva come «non trovato».
#       ⛔ Fino al 2026-09-25 le view tenevano una seconda sede della regola
#       (un controllo di proprieta' sulla bozza e il filtro
#       `creato_da_user_id` della lista bozze): tolta con
#       brief-db-email-visibilita-per-ambito §6.4.3 — e sbagliava, perche'
#       negava ai colleghi le bozze di REPARTO.
#       ⭐ LA PORTA, dal 2026-12-20 (D-30 di brief-db-email-documenti-stampati):
#       ogni view della BOZZA (preparazione, modifica, invio, annullo, allegati,
#       anche le letture) chiede l'azione di processo `invia_email`, con
#       `<metodo>_permission`, e non sta piu' sotto l'area `config`: un
#       operatore di vendita spedisce la sua fattura senza vedere la
#       configurazione. `invia_email` non ha tetto d'area (D-33). Il DB la
#       chiede di nuovo in prima riga di ogni verbo.
#       Le LETTURE DEL REGISTRO (lista, dettaglio, stati, download di un
#       allegato) hanno `skip_area_check`: le apre ogni operatore, e le righe le
#       decide la RLS (Tid 2026-09-26, brief-db-email-visibilita-per-ambito
#       §9.6). Presidiato da `core/tests/test_skip_area_check_registro.py`.
#       ⛔ Fino al 2026-12-20 le view della bozza stavano sotto `config`
#       (LETTURA/TUTTO, Tid 2026-09-12) in attesa di questa azione.
# ------------------------------------------------------------

from __future__ import annotations

import os
from typing import Any

from django.http import FileResponse, HttpResponse, JsonResponse
from django.utils.http import content_disposition_header
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.parsers import MultiPartParser
from rest_framework.request import Request

from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json, utente_autenticato
from apps.core.api.openapi_params import param_ricerca_full, parametri_ordinamento
from apps.core.api.payload_validators import (
    corpo_oggetto,
    optional_int,
    pagina_da_query,
    parse_list_params,
    qp_bool_optional,
    qp_int_optional,
    qp_iso_date_optional,
)
from apps.core.api.success_responses import success_response
from apps.core.db.email_repository import EmailRepository
from apps.core.services.email_allegati_storage import E_EMAIL_OP, contenuto_allegato, percorso_allegato
from apps.core.services.email_outbox_service import DRAFT_EDITABILI, EmailOutboxService
from apps.core.api.schema_da_contratto import schema_da_contratto
from apps.core.api.schema_email import TIPI_EMAIL
from apps.core.services.email_constants import (
    AMBITI_BOZZA_DA_ROTTA,
    AMBITI_EMAIL,
    elenco_stati_email_log,
)
from apps.core.services.error_manager import ErrorManager
from apps.core.services.invito_veste import nome_visualizzato
from apps.core.services.permissions_resolver import PermissionResolver
from apps.core.services.error_messages_fallback import USER_MESSAGE_FALLBACK
from apps.core.services.payload_helpers import PayloadValidator
from apps.core.services.perimetro_emittente import emittente_per_scrivere
from apps.core.services.testata_guard import o_not_found

from apps.config.db.sorgenti_repository import SorgentiRepository
from apps.core.api.constants import DEFAULT_LIMIT, MAX_LIMIT
from apps.core.services.list_helpers import pagina_con_totale

# Validator stateless del modulo (solo il codice).
_V_EMAIL = PayloadValidator(validation_code=E_EMAIL_OP)

# Codici dei «non trovato» degli allegati e del file perso sullo storage
# (brief-db-codici-non-trovato-email-e-permessi §2): `E_EMAIL_OP` resta per i
# soli dati errati della richiesta.
E_EMAIL_ALLEGATO_NOT_FOUND = "E_EMAIL_ALLEGATO_NOT_FOUND"
E_EMAIL_ALLEGATO_FILE_MANCANTE = "E_EMAIL_ALLEGATO_FILE_MANCANTE"
E_EMAIL_LOG_NOT_FOUND = "E_EMAIL_LOG_NOT_FOUND"

# L'azione di processo di ogni view della bozza (D-30, testa del file).
AZIONE_INVIA_EMAIL = "invia_email"


# ⭐ Il vocabolario vive in `services/email_constants.py`, non qui: lo usa anche
#    il repository, e un repository che importa una view per sapere una regola di
#    dominio ha il livello sbagliato. Qui si ri-esporta col nome storico, cosi'
#    chi lo importava da questo modulo non si accorge dello spostamento.
AMBITI_OUTBOX = AMBITI_EMAIL

# ── Schemi OpenAPI dei corpi ──────────────────────────────────────────────
# La bozza da template: le chiavi che `EmailPrepareView` legge. L'ambito ha il
# suo dominio da `AMBITI_BOZZA_DA_ROTTA` (la stessa costante che il gestore
# controlla): `AZIENDA` e' nel vocabolario (`AMBITI_OUTBOX`) ma non si chiede.
_PREPARE_REQUEST = inline_serializer(
    name="CoreEmailPrepareReq",
    fields={
        "codice_template": serializers.CharField(),
        "destinatario": serializers.CharField(),
        "ambito": serializers.ChoiceField(choices=sorted(AMBITI_BOZZA_DA_ROTTA)),
        "lingua": serializers.CharField(required=False, allow_null=True),
        "variabili": serializers.DictField(required=False, allow_null=True),
        "destinatari_cc": serializers.ListField(
            child=serializers.CharField(), required=False, allow_null=True,
        ),
    },
)
# La modifica di una bozza: le chiavi dal contratto del service.
_BOZZA_PATCH_REQUEST = schema_da_contratto(
    "CoreEmailBozzaPatchReq", DRAFT_EDITABILI, tipi=TIPI_EMAIL,
)
# La bozza della mail di una stampa.
_DA_DOCUMENTO_REQUEST = inline_serializer(
    name="CoreEmailBozzaDaDocumentoReq",
    fields={
        "documento_generato_id": serializers.IntegerField(),
        "ambito": serializers.ChoiceField(
            choices=["OPERATORE", "REPARTO"], required=False,
            help_text="Assente: REPARTO.",
        ),
    },
)
# Un file di una stampa allegato alla bozza.
_ALLEGATO_DOCUMENTO_REQUEST = inline_serializer(
    name="CoreEmailAllegatoDocumentoReq",
    fields={"documento_generato_file_id": serializers.IntegerField()},
)
# Un allegato alla bozza: multipart, campo `file`.
_ALLEGATO_UPLOAD_REQUEST = inline_serializer(
    name="CoreEmailAllegatoUploadReq",
    fields={"file": serializers.FileField()},
)



class EmailPrepareView(DomainAPIView):
    """POST: prepara bozza email da template + variabili."""

    post_permission = AZIONE_INVIA_EMAIL

    @extend_schema(request=_PREPARE_REQUEST, responses={200: dict})
    # Scopo: Prepara una bozza email renderizzando un template con variabili.
    #
    # ⛔ `ambito` E' OBBLIGATORIO, e dal 2026-09-05 non ha piu' un default.
    #    Valeva `SISTEMA` quando il client taceva — cioe' «nessuno ha detto
    #    l'ambito» e «email di sistema» erano lo stesso valore. Su quella
    #    colonna il database sta per montare una policy di lettura che tratta
    #    `SISTEMA` come segreto di sistema (reset password, alert): un valore di
    #    RIPIEGO non puo' fare da cancello di sicurezza, o basta un campo
    #    dimenticato per classificare come segreta una bozza qualunque.
    #    ⇒ Chi crea una bozza dichiara di che cosa e'. Brief:
    #    brief-db-processi-automatici-residui-be §1-octies, punto 1.
    def post(self, request: Request) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            codice_template = _V_EMAIL.require_string(
                payload, "codice_template", message="codice_template obbligatorio.",
            )

            destinatario = _V_EMAIL.require_string(payload, "destinatario", message="destinatario obbligatorio.")

            ambito = _V_EMAIL.optional_upper(payload, "ambito") or ""
            ErrorManager.require(
                ambito in AMBITI_BOZZA_DA_ROTTA,
                code=E_EMAIL_OP,
                message=(
                    "Indicare l'ambito della bozza: "
                    f"{', '.join(AMBITI_BOZZA_DA_ROTTA)}."
                ),
                context={"field": "ambito"},
            )

            # ⭐ L'emittente della bozza e' quello su cui SCRIVE chi la crea: il
            #    BB `emittente_per_scrivere` (l'emittente attivo validato, poi
            #    quello del permesso), la stessa risposta della GUC che la RLS usa
            #    per filtrare. ⛔ Non si deduce dal template ne' dall'unita'
            #    organizzativa: sarebbe una seconda regola di perimetro accanto
            #    a quella vera. Senza emittente — la modalita' «Tutti gli
            #    emittenti», di sola lettura — il BB solleva
            #    `E_EMITTENTE_NON_RISOLTO` (brief-db-codici-non-trovato-email-e-
            #    permessi §9.2; fino al 2026-10-09 usciva come `E_EMAIL_OP`).
            #    Fino al 2026-11-25 lo leggeva qui dal claim del token
            #    (E1-1/E1-2 di brief-be-fe-BB-audit, regola del 2).
            # ⚠️ Per `SISTEMA` resta `None`: quelle righe non appartengono a
            #    nessuna azienda, e il CHECK del database lo pretende
            #    (`chk_email_outbox_ambito_emittente`).
            emittente_fiscale_id = (
                None if ambito == "SISTEMA"
                else emittente_per_scrivere(
                    utente_autenticato(request),
                    function_name="core.email_views.prepare_draft",
                    detail=f"ambito={ambito}",
                )
            )

            # ⛔ Il reparto e' quello di chi scrive, come nella bozza di una
            #    stampa, e il corpo non lo nomina: decide l'account mittente e
            #    chi vede la mail, e preso dal corpo faceva scrivere a nome di un
            #    altro reparto (B-15 di
            #    brief-be-fe-db-verifica-sicurezza-2026-12). La mail di sistema
            #    non e' di un reparto. `REPARTO` senza reparto lo rifiuterebbe il
            #    CHECK del database: qui lo dice una frase.
            unita_organizzativa_id = (
                None if ambito == "SISTEMA"
                else PermissionResolver.get_unita_organizzativa_id(utente_autenticato(request))
            )
            ErrorManager.require(
                ambito != "REPARTO" or unita_organizzativa_id is not None,
                code=E_EMAIL_OP,
                message="Non hai un reparto: la bozza non puo' essere di reparto.",
                context={"field": "ambito"},
            )

            service = EmailOutboxService()
            return service.prepare_draft(
                codice_template=codice_template,
                destinatario=destinatario,
                variabili=payload.get("variabili") or {},
                unita_organizzativa_id=unita_organizzativa_id,
                tipo_prestazione_id=optional_int(payload, "tipo_prestazione_id"),
                lingua=_V_EMAIL.optional_string(payload, "lingua") or "it",
                ambito=ambito,
                emittente_fiscale_id=emittente_fiscale_id,
                pratica_id=optional_int(payload, "pratica_id"),
                auth_user_id=optional_int(payload, "auth_user_id"),
                destinatari_cc=payload.get("destinatari_cc"),
            )

        return handle_post_json(request, handler=_handler)


class EmailBozzaDaDocumentoView(DomainAPIView):
    """POST: la bozza della mail di un documento stampato."""

    post_permission = AZIONE_INVIA_EMAIL

    @extend_schema(request=_DA_DOCUMENTO_REQUEST, responses={200: dict})
    # Scopo: «Invia per email» dalla stampa: nasce la bozza col testo di
    #        `INVIO_DOCUMENTO`, i file della stampa allegati e il destinatario
    #        predefinito; risponde la bozza e i destinatari proposti.
    # ⭐ Azienda, controparte e reparto li decide il verbo dal documento
    #    (`config.fn_email_bozza_da_documento`): la view passa la stampa e
    #    l'ambito. L'ambito e' REPARTO o OPERATORE, e il default e' REPARTO
    #    (D-2 dell'analisi: lo storico della controparte fra colleghi); chi non
    #    ha un reparto la riceve OPERATORE dal verbo. La mail di un documento
    #    non e' mai di sistema, e il verbo lo rifiuta.
    # ⛔ Fino al 2026-12-20 il default era OPERATORE, contro la D-2: la mail
    #    della stampa restava invisibile ai colleghi del reparto.
    def post(self, request: Request) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            documento_generato_id = _V_EMAIL.require_positive_int(
                payload, "documento_generato_id",
                message="documento_generato_id obbligatorio.",
            )
            ambito = _V_EMAIL.optional_upper(payload, "ambito") or "REPARTO"
            utente = utente_autenticato(request)
            return EmailOutboxService().da_documento(
                documento_generato_id=documento_generato_id,
                ambito=ambito,
                operatore=nome_visualizzato(utente.id),
                unita_organizzativa_id=PermissionResolver.get_unita_organizzativa_id(utente),
            )

        return handle_post_json(request, handler=_handler)


class EmailDestinatariPropostiView(DomainAPIView):
    """GET: i contatti proposti per la mail di un documento stampato."""

    get_permission = AZIONE_INVIA_EMAIL

    @extend_schema(
        parameters=[OpenApiParameter(name="documento_generato_id", type=int, required=True)],
        responses={200: dict},
    )
    # Scopo: I destinatari proposti per la stampa (`config.fn_email_destinatari_
    #        proposti`): prima la controparte, col predefinito in testa. Lista
    #        vuota se la stampa non c'e' o non si vede.
    def get(self, request: Request) -> JsonResponse:
        documento_generato_id = qp_int_optional(
            request.query_params.get("documento_generato_id"), "documento_generato_id", min_val=1,
        )
        ErrorManager.require(
            documento_generato_id is not None,
            code=E_EMAIL_OP,
            message="documento_generato_id obbligatorio.",
            context={"field": "documento_generato_id"},
        )
        assert documento_generato_id is not None
        return success_response(
            {"results": EmailOutboxService().destinatari_proposti(documento_generato_id)},
        )


class EmailOutboxListView(DomainAPIView):
    """GET: lista bozze email visibili all'operatore."""

    get_permission = AZIONE_INVIA_EMAIL
    is_search_endpoint = True

    @extend_schema(
        parameters=[
            OpenApiParameter(name="stato", type=str, required=False),
            OpenApiParameter(name="pratica_id", type=int, required=False),
            OpenApiParameter(
                name="solo_mie", type=bool, required=False,
                description="Solo le bozze di cui sono l'autore.",
            ),
            OpenApiParameter(name="limit", type=int, required=False),
            OpenApiParameter(name="offset", type=int, required=False),
        ],
        responses={200: dict},
    )
    # Scopo: Lista bozze email con visibilita' per ambito/reparto.
    # ⛔ Nessun filtro di perimetro qui: la visibilita' per ambito/reparto la
    #    applica la RLS (vedi testa del file).
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        limit, offset = pagina_da_query(qp)
        repo = EmailRepository()

        # ⭐ «Solo le mie» e' un FILTRO (l'autore, R-4), non un permesso: le
        #    bozze dei colleghi di reparto restano visibili senza.
        solo_mie = qp_bool_optional(qp.get("solo_mie"), "solo_mie", default=False)
        results, total = repo.list_outbox(
            stato=qp.get("stato") or None,
            pratica_id=qp_int_optional(qp.get("pratica_id"), "pratica_id", min_val=1),
            creato_da_user_id=utente_autenticato(request).id if solo_mie else None,
            limit=limit,
            offset=offset,
        )
        return success_response(pagina_con_totale(results, total))


class EmailOutboxDetailView(DomainAPIView):
    """GET: dettaglio bozza. PATCH: modifica bozza."""

    get_permission = AZIONE_INVIA_EMAIL
    patch_permission = AZIONE_INVIA_EMAIL

    @extend_schema(responses={200: dict})
    # Scopo: Dettaglio bozza email con allegati.
    def get(self, request: Request, outbox_id: int) -> JsonResponse:
        return success_response(EmailOutboxService().get_bozza(outbox_id))

    @extend_schema(request=_BOZZA_PATCH_REQUEST, responses={200: dict})
    # Scopo: Modifica oggetto, corpo, CC di una bozza DRAFT.
    def patch(self, request: Request, outbox_id: int) -> JsonResponse:
        # ⛔ La bozza la legge (e la rifiuta, 404) il verbo del service: la
        #    view non la rilegge prima — sarebbe un secondo controllo uguale.
        # ⛔ Il payload passa INTERO: le chiavi estranee le rifiuta il verbo del
        #    DB (`E_CAMPO_NON_AMMESSO`, dal 2026-12-20). Fino al 2026-09-26 la
        #    view le filtrava qui e un campo sbagliato «riusciva» senza essere
        #    scritto.
        service = EmailOutboxService()
        result = service.update_draft(outbox_id, **corpo_oggetto(request))
        return success_response(result)


class EmailOutboxSendView(DomainAPIView):
    """POST: conferma e invia una bozza DRAFT."""

    post_permission = AZIONE_INVIA_EMAIL

    @extend_schema(request=None, responses={200: dict})
    # Scopo: Conferma e invia una bozza email (DRAFT -> READY, poi l'esito:
    #        SENT/SIMULATA, oppure READY finche' il job riprova, DRAFT a
    #        tentativi esauriti).
    def post(self, request: Request, outbox_id: int) -> JsonResponse:
        service = EmailOutboxService()
        result = service.confirm_and_send(outbox_id)
        return success_response(result)


class EmailOutboxCancelView(DomainAPIView):
    """POST: annulla una bozza DRAFT."""

    post_permission = AZIONE_INVIA_EMAIL

    @extend_schema(request=None, responses={200: dict})
    # Scopo: Annulla una bozza email (DRAFT -> CANCELLED).
    def post(self, request: Request, outbox_id: int) -> JsonResponse:
        service = EmailOutboxService()
        result = service.cancel_draft(outbox_id)
        return success_response(result)


# -------------------------------------------------------
# Allegati
# -------------------------------------------------------


class EmailAllegatoUploadView(DomainAPIView):
    """POST: upload allegato per una bozza outbox (multipart)."""

    post_permission = AZIONE_INVIA_EMAIL
    parser_classes = [MultiPartParser]

    @extend_schema(request={"multipart/form-data": _ALLEGATO_UPLOAD_REQUEST}, responses={200: dict})
    # Scopo: Upload file allegato a una bozza DRAFT.
    def post(self, request: Request, outbox_id: int) -> JsonResponse:
        # ⛔ La bozza la legge (e la rifiuta, 404) il verbo del DB: la view
        #    non la rilegge prima. Formato e limiti li giudica il DB.
        uploaded = request.FILES.get("file")
        ErrorManager.require(uploaded is not None, code=E_EMAIL_OP, message="File non fornito.")
        assert uploaded is not None

        service = EmailOutboxService()
        result = service.add_attachment(
            outbox_id=outbox_id,
            file_name=uploaded.name or "allegato",
            file_content=uploaded.read(),
            mime_type=uploaded.content_type or "application/octet-stream",
        )
        return success_response(result)


class EmailAllegatoDocumentoView(DomainAPIView):
    """POST: allega a una bozza un file di una stampa."""

    post_permission = AZIONE_INVIA_EMAIL

    @extend_schema(request=_ALLEGATO_DOCUMENTO_REQUEST, responses={200: dict})
    # Scopo: Il picker «allega documento»: la riga cita il file della stampa
    #        (`config.fn_email_bozza_allega_documento`), idempotente. Stessa
    #        azienda e stessa controparte della mail li controlla il DB.
    def post(self, request: Request, outbox_id: int) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            file_id = _V_EMAIL.require_positive_int(
                payload, "documento_generato_file_id",
                message="documento_generato_file_id obbligatorio.",
            )
            return EmailOutboxService().add_documento(outbox_id, file_id)

        return handle_post_json(request, handler=_handler)


class EmailAllegatoListView(DomainAPIView):
    """GET: lista allegati di una bozza outbox."""

    get_permission = AZIONE_INVIA_EMAIL

    @extend_schema(responses={200: dict})
    # Scopo: Lista allegati di una bozza outbox.
    def get(self, request: Request, outbox_id: int) -> JsonResponse:
        outbox = EmailOutboxService().get_bozza(outbox_id)
        return success_response({"results": outbox.get("allegati", [])})


class EmailAllegatoDeleteView(DomainAPIView):
    """DELETE: rimuove un allegato (file + record DB)."""

    delete_permission = AZIONE_INVIA_EMAIL

    @extend_schema(responses={204: None})
    # Scopo: Elimina un allegato da una bozza.
    # ⛔ L'allegato lo legge (e lo rifiuta, 404 `E_EMAIL_ALLEGATO_NOT_FOUND`)
    #    il verbo del DB: la view non lo rilegge prima.
    def delete(self, request: Request, allegato_id: int) -> JsonResponse:
        service = EmailOutboxService()
        service.remove_attachment(allegato_id)
        return JsonResponse({}, status=204)


class EmailAllegatoDownloadView(DomainAPIView):
    """GET: download file allegato."""

    # ⭐ Una lettura, come il registro: la apre ogni operatore e l'allegato lo
    #    decide la RLS (quella della bozza o della riga del registro a cui e'
    #    legato). Serve allo storico, che non e' di chi spedisce soltanto.
    skip_area_check = True

    @extend_schema(responses={200: bytes})
    # Scopo: Download file allegato per ID: il file caricato dal disco delle
    #        mail, o il file della stampa dallo storage dei documenti
    #        (allegato `DOCUMENTO`, col BB `contenuto_allegato`).
    def get(self, request: Request, allegato_id: int) -> FileResponse | HttpResponse:
        allegato = o_not_found(
            EmailRepository().get_allegato(allegato_id),
            code=E_EMAIL_ALLEGATO_NOT_FOUND,
            message=USER_MESSAGE_FALLBACK[E_EMAIL_ALLEGATO_NOT_FOUND],
            detail=f"email_allegato_id={allegato_id}",
        )

        if allegato.get("documento_generato_file_id") is not None:
            risposta = HttpResponse(
                contenuto_allegato(allegato), content_type=allegato["mime_type"],
            )
            risposta["Content-Disposition"] = content_disposition_header(
                True, allegato["nome_file"],
            )
            return risposta

        # Guard contro il path traversal nel BB condiviso con l'invio SMTP.
        abs_path = percorso_allegato(allegato["file_path"])
        # ⚠️ 500, non 404: la riga c'e' e il file no — un guasto dello
        #    storage, su cui l'operatore non puo' fare niente (brief §2).
        ErrorManager.require(
            os.path.exists(abs_path),
            code=E_EMAIL_ALLEGATO_FILE_MANCANTE,
            message=USER_MESSAGE_FALLBACK[E_EMAIL_ALLEGATO_FILE_MANCANTE],
            detail=f"email_allegato_id={allegato_id}",
        )

        return FileResponse(
            open(abs_path, "rb"),
            content_type=allegato["mime_type"],
            as_attachment=True,
            filename=allegato["nome_file"],
        )


# -------------------------------------------------------
# Log Email — Consultazione operatore (con visibilita')
# -------------------------------------------------------


# ⛔ LO SCOPE NON STA QUI, E NON VA AGGIUNTO: lo tiene la RLS su
#    `config.email_log` — `rls_email_log_ambito` → `script.fn_scope_email_ambito`
#    (dal 2026-09-25: SISTEMA al super admin, REPARTO al reparto, OPERATORE
#    all'autore, sempre in AND con l'emittente; piu' il processo
#    `send_pending_emails`, che deve poter ritentare). Un filtro applicativo
#    qui sarebbe una SECONDA SEDE della stessa regola.
# ⚠️ Fino al 2026-09-11 il docstring diceva «per ambito/reparto», e i due
#    parametri che il repository espone per quello (`ambito`,
#    `unita_organizzativa_id`) non sono mai stati passati: la frase prometteva
#    un filtro che non c'era (piano-be-fe-endpoint-senza-porta §1.1). Dal
#    2026-09-25 l'ambito e il reparto li applica la policy
#    (brief-db-email-visibilita-per-ambito): la promessa e' vera, e la sede e'
#    il database.
# ⚠️ Il docstring resta UNA RIGA di proposito: drf-spectacular lo pubblica come
#    descrizione dell'operazione nello schema OpenAPI, e le note di
#    implementazione non appartengono a un contratto pubblico.
# ⭐ `skip_area_check` e NESSUNA `area_funzionale` (i due insieme non
#    convivono: lo skip sarebbe muto). E' una sola lettura, trasversale ai
#    domini come il profilo o i lookup: le mail nascono da pratiche, vendite,
#    inviti. Chi vede quale riga lo decide la RLS (sopra), non un'area.
# ⭐ I FILTRI DELLO STORICO (2026-12-20, brief-db-email-documenti-stampati):
#    per controparte (`soggetto_ruolo_id`), per stampa (`documento_generato_id`),
#    per documento (`sorgente_codice` + `sorgente_id`, tutte le sue stampe) e
#    «solo le mie» (`solo_mie`, l'autore). Sono filtri, non permessi: vedere il
#    documento non da' la sua mail (D-4).
class EmailLogOperatoreListView(DomainAPIView):
    """GET: log email inviate, nel perimetro dell'operatore."""

    lista_codice = "config.email_log"

    skip_area_check = True
    is_search_endpoint = True

    @extend_schema(
        parameters=[
            # Stessa query della lista `config.email_log` (`list_logs`): le
            # colonne e la soglia sono quelle della sua dichiarazione nel
            # repository, lette dal catalogo della lista.
            param_ricerca_full(),
            OpenApiParameter(name="stato", type=str, required=False),
            OpenApiParameter(name="pratica_id", type=int, required=False),
            OpenApiParameter(name="soggetto_ruolo_id", type=int, required=False,
                             description="Lo storico di una controparte."),
            OpenApiParameter(name="documento_generato_id", type=int, required=False,
                             description="Le mail che allegano un file di questa stampa."),
            OpenApiParameter(name="sorgente_codice", type=str, required=False,
                             description="Con sorgente_id: le mail di tutte le stampe di un documento "
                                         "(codice interno di config.sorgenti)."),
            OpenApiParameter(name="sorgente_id", type=str, required=False,
                             description="La chiave del documento (id o uid), col suo tipo."),
            OpenApiParameter(name="solo_mie", type=bool, required=False,
                             description="Solo le mail di cui sono l'autore."),
            OpenApiParameter(name="data_da", type=str, required=False, description="Data inizio (YYYY-MM-DD)"),
            OpenApiParameter(name="data_a", type=str, required=False, description="Data fine (YYYY-MM-DD)"),
            OpenApiParameter(name="limit", type=int, required=False),
            OpenApiParameter(name="offset", type=int, required=False),
            *parametri_ordinamento(),
        ],
        responses={200: dict},
    )
    # Scopo: Lista log email nel perimetro dell'operatore (lo tiene la RLS).
    # ⛔ Fino al 2026-09-26 non leggeva `order_by`/`order_dir`: la lista
    #    configurabile manda l'ordinamento della colonna cliccata, e qui veniva
    #    ignorato in silenzio. Stessa lettura della gemella admin
    #    (`amm_software/api/email_views.EmailLogListView`), stesso default DESC.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        p = parse_list_params(
            qp, default_order="data_insert",
            default_limit=DEFAULT_LIMIT, max_limit=MAX_LIMIT,
        )
        # ⛔ Tipo e chiave del documento vanno insieme: un tipo da solo
        #    sarebbe «le mail di tutti gli ordini», e una chiave senza tipo non
        #    si legge.
        sorgente_codice = (qp.get("sorgente_codice") or "").strip() or None
        sorgente_id = (qp.get("sorgente_id") or "").strip() or None
        ErrorManager.require(
            (sorgente_codice is None) == (sorgente_id is None),
            code=E_EMAIL_OP,
            message="Il documento si indica con sorgente_codice e sorgente_id insieme.",
            context={"field": "sorgente_id" if sorgente_id is None else "sorgente_codice"},
        )
        repo = EmailRepository()
        # ⭐ Il documento arriva col CODICE del suo tipo (il nome che il FE
        #    conosce, `SORGENTE_CODES`), non con l'id di `config.sorgenti`: lo
        #    traduce il BB delle sorgenti (`get_sorgente_attiva`, regola del 2).
        #    Un codice che non c'e', o di una sorgente spenta, e' un 400 sul
        #    campo, non una lista vuota che sembrerebbe «nessuna mail».
        sorgente_tipo_id = None
        if sorgente_codice is not None:
            sorgente = SorgentiRepository().get_sorgente_attiva(sorgente_codice)
            ErrorManager.require(
                sorgente is not None,
                code=E_EMAIL_OP,
                message="Tipo di documento sconosciuto.",
                context={"field": "sorgente_codice"},
            )
            assert sorgente is not None
            sorgente_tipo_id = sorgente["id"]
        solo_mie = qp_bool_optional(qp.get("solo_mie"), "solo_mie", default=False)
        results, total = repo.list_logs(
            search=p["search"],
            stato=qp.get("stato") or None,
            pratica_id=qp_int_optional(qp.get("pratica_id"), "pratica_id", min_val=0),
            soggetto_ruolo_id=qp_int_optional(qp.get("soggetto_ruolo_id"), "soggetto_ruolo_id", min_val=1),
            documento_generato_id=qp_int_optional(
                qp.get("documento_generato_id"), "documento_generato_id", min_val=1,
            ),
            sorgente_tipo_id=sorgente_tipo_id,
            sorgente_chiave=sorgente_id,
            creato_da_user_id=utente_autenticato(request).id if solo_mie else None,
            data_da=qp_iso_date_optional(qp.get("data_da"), "data_da"),
            data_a=qp_iso_date_optional(qp.get("data_a"), "data_a"),
            limit=p["limit"],
            offset=p["offset"],
            order_by=p["order_by"],
            # Assente = `None`: il default DESC dei log (il piu' recente in
            # cima) lo applica `EmailRepository.list_logs`, in una sede sola.
            order_dir=p["order_dir"],
        )
        return success_response(pagina_con_totale(results, total))


class EmailLogOperatoreDetailView(DomainAPIView):
    """GET: una mail del registro, coi suoi allegati."""

    skip_area_check = True

    @extend_schema(responses={200: dict})
    # Scopo: Il dettaglio di una mail partita (o tentata) per lo storico:
    #        testo inviato, esito, tentativi e gli allegati della riga, che sono
    #        storia (D-20). Stessa porta della lista: la riga la decide la RLS,
    #        e fuori perimetro e' «non trovata».
    def get(self, request: Request, log_id: int) -> JsonResponse:
        repo = EmailRepository()
        log = o_not_found(
            repo.get_log(log_id),
            code=E_EMAIL_LOG_NOT_FOUND,
            message=USER_MESSAGE_FALLBACK[E_EMAIL_LOG_NOT_FOUND],
            detail=f"email_log_id={log_id}",
        )
        log["allegati"] = repo.list_allegati_by_log(log_id)
        return success_response(log)


# ⭐ Il vocabolario del filtro «stato» della lista qui sopra: stessa porta
#    (skip d'area, sola lettura), perche' chi puo' aprire la lista deve poter
#    filtrare. Fino al 2026-09-26 stava in `/amm-software/lookup/email-log-stati/`
#    (`AdminAPIView`): per un operatore sarebbe stato un 403 dentro una
#    schermata aperta. Ritirato lo stesso giorno: una rotta, due schermate.
# ⭐ Envelope `{"results": [...]}` (api.md, «L'envelope di un lookup»): la
#    rotta admin rendeva la lista nuda e chi la consumava doveva ricordarsi un
#    transform.
class EmailLogStatiLookupView(DomainAPIView):
    """GET: gli stati possibili di una mail nel log, per il filtro della lista."""

    skip_area_check = True

    @extend_schema(responses={200: dict})
    # Scopo: Restituisce gli stati del log con la loro descrizione, in ordine.
    def get(self, request: Request) -> JsonResponse:
        del request
        return success_response({"results": elenco_stati_email_log()})
