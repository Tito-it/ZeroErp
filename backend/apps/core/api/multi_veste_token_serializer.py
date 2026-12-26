# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Serializer login multi-veste. Verifica la credenziale e risolve le
#   vesti UTILIZZABILI dell'utente sulla porta chiamante (admin/portale/
#   shop, `AuthRepository.list_vesti_della_porta`: per il portale le decide
#   il DB dall'indirizzo della richiesta): ne consegna l'ELENCO, e non emette
#   token.
#   La sessione (o la scelta della veste, se le vesti sono piu' d'una) la
#   apre la view, dopo il freno e il secondo fattore
#   (`auth_views.apri_sessione_o_scelta`, B5 di brief-db-accessi-area-clienti
#   §5.5.8).
#   Solleva VesteNonAttivaError (403 E_VESTE_NON_ATTIVA) se l'utente non
#   ha alcuna veste utilizzabile per la porta — distinto dal 401
#   credenziali errate per non innescare blocco-tentativi.
#   Usato da AdminTokenView / PortaleTokenView / ShopTokenView (§8.3.3).
#   La chiave d'ingresso e' della porta (L-4, D-9): il nome utente per admin,
#   l'email per portale e shop (`_IngressoPerEmailSerializer`).
# ------------------------------------------------------------

from __future__ import annotations

from collections.abc import Mapping
from datetime import datetime
from typing import Any

from django.contrib.auth.models import User
from rest_framework import serializers, status
from rest_framework.exceptions import AuthenticationFailed
from rest_framework_simplejwt.serializers import TokenObtainSerializer
from rest_framework_simplejwt.settings import api_settings
from rest_framework_simplejwt.token_blacklist.models import OutstandingToken
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.utils import datetime_from_epoch, datetime_to_epoch

from apps.core.api.token_serializers import SidTokenObtainPairSerializer
from apps.core.db.auth_repository import AuthRepository
from apps.core.services.auth_constants import (
    JWT_CLAIM_EMITTENTE_ATTIVO_ID,
    JWT_CLAIM_IDENTITA_ID,
    JWT_CLAIM_RUOLO_APPLICATIVO,
    PORTA_LOGIN_ADMIN,
    PORTA_LOGIN_PORTALE,
    PORTA_LOGIN_SHOP,
    RUOLO_APPLICATIVO_OPERATORE,
)
from apps.core.services.credenziale_ingresso import (
    credenziale_per_email,
    credenziale_per_nome_utente,
    normalizza_email,
)
from apps.core.services.emittente_attivo_service import EmittenteAttivoService
from apps.core.services.request_context import indirizzo_della_richiesta

E_VESTE_NON_ATTIVA = "E_VESTE_NON_ATTIVA"


class VesteNonAttivaError(AuthenticationFailed):
    """Identita attiva assente per il namespace richiesto.

    Credenziali OK ma l'utente non ha la veste prevista per il namespace
    di login (es. operatore che tenta /portale/token/ senza una veste
    CLIENTE dell'azienda della porta, ne' FORNITORE_PORTALE). Distinto dal 401 di credenziali
    errate: non deve far incrementare i contatori di tentativi falliti
    ne' scatenare blocco utente/IP.
    """

    status_code = status.HTTP_403_FORBIDDEN
    default_code = E_VESTE_NON_ATTIVA
    default_detail = "Non hai accesso a questo canale."


# Scopo: Emette il refresh token di una SESSIONE NUOVA in una veste — la
#        catena unica per chi apre una sessione: login e cambio password.
#        Sessione nuova vuol dire `sid` nuovo (con l'OutstandingToken
#        allineato, via `SidTokenObtainPairSerializer.get_token`), i due claim
#        della veste (`identita_id`, `ruolo_applicativo`) e, solo per gli
#        OPERATORI, l'emittente attivo risolto come al login:
#          - operatore   → il suo emittente di permesso;
#          - super admin → la preferenza salvata, se ancora valida;
#          - nessuno dei due → claim OMESSO = «Tutti gli emittenti», e il FE
#            chiede di scegliere (`deve_scegliere` in /me/).
#        Portale e shop non hanno un emittente dentro cui lavorare: un claim
#        inerte li' sarebbe solo rumore in un token firmato.
#        Consumatori: `apri_sessione_o_scelta` (login, secondo passo, scelta
#        della veste), il cambio di veste in sessione, il cambio password.
#        I claim si agganciano al refresh: SimpleJWT li copia sull'access.
#
#        ⛔ Regola del 2 (2026-09-24, ok Tid): fino a quel giorno la catena
#        viveva solo nel serializer del login, e il cambio password emetteva
#        con `RefreshToken.for_user` — un token SENZA veste, che la richiesta
#        dopo rifiutava con 401 `E_JWT_SENZA_IDENTITA` (M-2 dell'analisi
#        difetti). Chi apre una sessione passa di qui.
#        `identita` e' la riga della veste: servono `id` e `ruolo_applicativo`.
#        `fine`: quando la sessione finisce. Di norma non si passa (login e
#        cambio password: `REFRESH_TOKEN_LIFETIME` da adesso); il cambio di
#        veste passa la fine della sessione che sostituisce, perche' non chiede
#        di nuovo la password e non deve allungarla (D-VS-2, 2026-12-25).
#        ⭐ L'`OutstandingToken` si riscrive alla fine, col token completo: la
#        revoca di UNA veste lo legge (`blocca_token_sessioni`, claim
#        `identita_id`), e fino al 2026-12-25 vi trovava il token senza veste,
#        cioe' una sessione mai rinnovata restava fuori dalla revoca.
def emetti_refresh_veste(
    user: Any, identita: Mapping[str, Any], *, fine: datetime | None = None,
) -> RefreshToken:
    refresh = SidTokenObtainPairSerializer.get_token(user)
    refresh[JWT_CLAIM_IDENTITA_ID] = int(identita["id"])
    refresh[JWT_CLAIM_RUOLO_APPLICATIVO] = identita["ruolo_applicativo"]
    if identita["ruolo_applicativo"] == RUOLO_APPLICATIVO_OPERATORE:
        attivo = EmittenteAttivoService().risolvi_per_login(user.id)
        if attivo is not None:
            refresh[JWT_CLAIM_EMITTENTE_ATTIVO_ID] = int(attivo)
    if fine is not None:
        refresh["exp"] = datetime_to_epoch(fine)
    OutstandingToken.objects.filter(jti=refresh[api_settings.JTI_CLAIM]).update(
        token=str(refresh), expires_at=datetime_from_epoch(refresh["exp"]),
    )
    return refresh


class MultiVesteTokenSerializer(SidTokenObtainPairSerializer):
    """Serializer login per namespace multi-veste (admin / portale / shop).

    Eredita da SidTokenObtainPairSerializer (non da TokenObtainPairSerializer
    diretto) per preservare il claim `sid` (session ID stabile, usato dal
    session audit). Le nostre view settano `serializer_class` esplicito:
    senza questa catena il TOKEN_OBTAIN_SERIALIZER configurato in
    SIMPLE_JWT non viene piu' applicato.

    Le sottoclassi (AdminTokenSerializer / PortaleTokenSerializer /
    ShopTokenSerializer, §8.3.3) settano la `porta`. Dopo la verifica
    credenziali:
      1. elenca le vesti utilizzabili che la porta apre all'utente
         (`AuthRepository.list_vesti_della_porta`, con l'indirizzo della
         richiesta: per il portale decide il DB, e una porta sconosciuta o
         spenta risponde `E_PORTA_NON_TROVATA`);
      2. solleva VesteNonAttivaError se l'elenco e' vuoto;
      3. consegna alla view `{"vesti": [...], "impronta": ...}`: nessun token.

    ⭐ Dal 2026-11-28 (B5) il serializer non emette piu' token: con piu' vesti
    sulla stessa porta la sessione non si apre finche' la persona non sceglie
    per chi entra, e col secondo fattore non si apre prima del codice. I
    token li emette un punto solo, `emetti_refresh_veste`, chiamato da chi
    apre davvero la sessione. Fino a quel giorno `validate` emetteva due
    coppie di token (quella di SimpleJWT e quella della veste) per una
    sessione che col secondo fattore non nasceva nemmeno.
    """

    porta: str = ""
    _auth_repo: AuthRepository = AuthRepository()

    # Scopo: La credenziale del nome tentato, cercata come la cerca
    # `authenticate` per questa porta (best-effort, None se non c'e'). Qui la
    # chiave e' il nome utente: stessa ricerca di `ModelBackend`
    # (`get_by_natural_key`, uguaglianza esatta). Le porte che entrano per
    # email la ridefiniscono (`_IngressoPerEmailSerializer`).
    # ⛔ Il nome arriva gia' normalizzato dal campo del serializer: lookup,
    #    `authenticate` e impronta del freno leggono lo STESSO valore.
    @classmethod
    def trova_credenziale(cls, nome: str) -> User | None:
        return credenziale_per_nome_utente(nome)

    # Scopo: Verifica la credenziale e consegna le vesti utilizzabili della
    # porta. Fallisce se non ce n'e' nessuna.
    def validate(self, attrs: dict) -> dict:
        # Step 1: verifica credenziali, col SOLO passo di SimpleJWT che non
        # emette token (`TokenObtainSerializer.validate`: `authenticate` e la
        # regola dell'utente attivo, popola self.user). Il passo della coppia
        # (`TokenObtainPairSerializer.validate`) emetterebbe un refresh senza
        # veste e scriverebbe l'ultimo accesso prima del secondo fattore:
        # l'ultimo accesso lo scrive `chiudi_accesso_riuscito`.
        TokenObtainSerializer.validate(self, attrs)
        # Solleva AuthenticationFailed se la credenziale non passa: qui
        # `self.user` c'e' per costruzione.
        assert self.user is not None

        # Step 2: le vesti dell'utente per la porta. La richiesta c'e'
        # sempre: la passa al serializer la view di SimpleJWT.
        if not self.porta:
            raise RuntimeError("MultiVesteTokenSerializer e' astratto: usa le sottoclassi per porta.")
        vesti = self._auth_repo.list_vesti_della_porta(
            self.user.id,
            self.porta,
            indirizzo_della_richiesta(self.context["request"]),
        )
        if not vesti:
            raise VesteNonAttivaError()
        # L'impronta della password VERIFICATA, dall'oggetto che `authenticate`
        # ha appena controllato (e di cui puo' aver aggiornato l'hash): chi apre
        # la sessione la confronta con quella a DB (B-29). ⛔ Non si rilegge
        # qui: una password cambiata in questo istante passerebbe per buona.
        # Resta fra serializer e view, che costruisce da se' la risposta.
        return {"vesti": vesti, "impronta": self.user.get_session_auth_hash()}


# Scopo: Il campo d'ingresso delle porte per email: `CharField` (spazi ai bordi
# tolti, vuoto rifiutato) piu' la normalizzazione dell'email. Nessun controllo
# di formato: un valore che non e' un'email non trova una credenziale e conta
# come un nome tentato qualunque, con le stesse risposte.
class EmailIngressoField(serializers.CharField):
    def to_internal_value(self, data: Any) -> str:
        return normalizza_email(super().to_internal_value(data))


class _IngressoPerEmailSerializer(MultiVesteTokenSerializer):
    """Base delle porte che entrano con l'EMAIL (portale, shop: L-4, D-9).

    Il campo del corpo e' `email`, e `authenticate(email=…)` arriva a
    `CredenzialePerEmailBackend`. ⭐ Regola del 2: due porte, una sede.
    """

    username_field = "email"

    def __init__(self, *args, **kwargs) -> None:
        super().__init__(*args, **kwargs)
        self.fields[self.username_field] = EmailIngressoField(write_only=True)

    @classmethod
    def trova_credenziale(cls, nome: str) -> User | None:
        return credenziale_per_email(nome)


# ── Sottoclassi concrete per namespace (§8.3.3) ─────────────
# Ogni namespace di login espone SOLO il suo subset di ruoli_applicativi.
# Un operatore che tenta /portale/token/ o un cliente che tenta /admin/token/
# riceve 403 E_VESTE_NON_ATTIVA senza enumeration di quali ruoli esistono.


class AdminTokenSerializer(MultiVesteTokenSerializer):
    """Login per /api/v1/admin/token/ — solo operatori interni."""

    porta = PORTA_LOGIN_ADMIN


class PortaleTokenSerializer(_IngressoPerEmailSerializer):
    """Login per /api/v1/portale/token/ — clienti (sull'azienda della porta) e fornitori, con l'email."""

    porta = PORTA_LOGIN_PORTALE


class ShopTokenSerializer(_IngressoPerEmailSerializer):
    """Login per /api/v1/shop/token/ — shop B2C autenticato, con l'email.

    ⏸️ Dal 2026-12-04 non apre a nessuna veste: SHOP_CUSTOMER e' ritirata, e
    che cosa diventa questa porta e' una decisione aperta di Tid (D2,
    `RUOLI_SHOP`). Una credenziale giusta riceve 403 E_VESTE_NON_ATTIVA."""

    porta = PORTA_LOGIN_SHOP
