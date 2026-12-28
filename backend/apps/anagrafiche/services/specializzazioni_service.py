# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Service delle SPECIALIZZAZIONI DI RUOLO: come nasce una
#        specializzazione (soggetto esistente, contatto e indirizzi del ruolo,
#        la madre del DB, i vincoli tradotti), e la gestione delle
#        specializzazioni semplici — vettore, PSP, reseller — con lista,
#        dettaglio, creazione e PATCH di `descrizione` e `attivo`, piu'
#        `obsoleto_dal` per chi si ritira (il reseller).
# Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30), gemello di
#       `anagrafiche.fn_crea_specializzazione_ruolo` (D-T13-5). Nessuna regola
#       del dominio qui: natura ammessa, chiavi della madre, PSP con canali
#       accesi, reseller nominato, codice, ruolo e azienda bloccati, l'azienda
#       di chi crea fornitore e reseller li decide il DB; qui si leggono le
#       chiavi del payload e si traducono i vincoli.
# ------------------------------------------------------------

from __future__ import annotations

from collections.abc import Mapping
from dataclasses import dataclass, field
from typing import Any

from apps.anagrafiche.db.specializzazioni_repository import (
    SORGENTE_FORNITORE,
    SORGENTE_PSP,
    SORGENTE_RESELLER,
    SORGENTE_VETTORE,
    SorgenteSpecializzazione,
    SpecializzazioniRepository,
)
from apps.anagrafiche.error_codes import E_ANAG_VALIDAZIONE
from apps.anagrafiche.services._validators import (
    create_with_constraint_mapping,
    extract_optional_fields,
    optional_str,
    require_found,
    update_with_dedup,
)
from apps.anagrafiche.services.contatti_service import contatto_inline_per_madre
from apps.anagrafiche.services.soggetti_service import indirizzi_per_madre
from apps.core.services.error_manager import ErrorManager
from apps.core.services.payload_helpers import PayloadValidator


_V = PayloadValidator(validation_code=E_ANAG_VALIDAZIONE)

# Le chiavi della nascita comuni a ogni specializzazione: il soggetto esistente,
# il contatto e gli indirizzi del ruolo. I campi della riga li aggiunge ciascuna.
CHIAVI_NASCITA: frozenset[str] = frozenset({"soggetto_id", "contatto", "indirizzi"})


@dataclass(frozen=True)
class Specializzazione:
    """Una specializzazione di ruolo come la gestisce il backend.

    - `sorgente`: dove sta nel DB (tabella, madre, vista, lista);
    - `nome`: come si chiama nei messaggi («Vettore»);
    - `vincoli`: i vincoli di unicita' della nascita, tradotti per nome
      (messaggio, o `(messaggio, campo)` quando il campo e' del payload);
    - `campi_testo`: i campi della riga che la creazione ammette, tutti testo
      (`codice`, `descrizione`), per le specializzazioni semplici;
    - `ripiego_integrita`: il messaggio di ripiego di un'integrita' violata e
      non mappata (`None`: si rilancia). Le tre specializzazioni ce l'hanno;
      al fornitore mancava per far arrivare la FK del regime a
      `regime_nel_catalogo`, ritirato il 2026-12-03 (Q-BE-2 di
      brief-db-padre-inesistente-prima-della-fk).
    """

    sorgente: SorgenteSpecializzazione
    nome: str
    vincoli: Mapping[str, str | tuple[str, str]]
    campi_testo: tuple[str, ...] = ()
    ripiego_integrita: str | None = None
    chiavi_creazione: frozenset[str] = field(init=False)

    def __post_init__(self) -> None:
        object.__setattr__(
            self, "chiavi_creazione", CHIAVI_NASCITA | frozenset(self.campi_testo),
        )


# Il fornitore e' una riga per soggetto e AZIENDA (D-R-27), come il reseller:
# l'azienda e' quella di lavoro di chi lo crea, la risolve la madre
# (`E_EMITTENTE_NON_RISOLTO`).
SPEC_FORNITORE = Specializzazione(
    sorgente=SORGENTE_FORNITORE,
    nome="Fornitore",
    vincoli={
        "uq_fornitori_ruolo_emittente": (
            "Questo soggetto e' gia' un fornitore dell'azienda su cui lavori."
        ),
        "uq_fornitori_codice": ("Esiste gia' un fornitore con questo codice.", "codice"),
    },
    ripiego_integrita="Esiste gia' un fornitore con questi dati.",
)
SPEC_VETTORE = Specializzazione(
    sorgente=SORGENTE_VETTORE,
    nome="Vettore",
    vincoli={
        "uq_vettori_ruolo": "Esiste gia' un vettore per questo soggetto.",
        "uq_vettori_codice": ("Esiste gia' un vettore con questo codice.", "codice"),
    },
    campi_testo=("codice", "descrizione"),
    ripiego_integrita="Esiste gia' un vettore con questi dati.",
)
SPEC_PSP = Specializzazione(
    sorgente=SORGENTE_PSP,
    nome="PSP",
    vincoli={
        "uq_psp_ruolo": "Esiste gia' un PSP per questo soggetto.",
        "uq_psp_codice": ("Esiste gia' un PSP con questo codice.", "codice"),
    },
    campi_testo=("codice", "descrizione"),
    ripiego_integrita="Esiste gia' un PSP con questi dati.",
)
# Il reseller e' una riga per soggetto e AZIENDA (D-R-25): l'azienda e' quella
# di lavoro di chi lo crea, la risolve la madre (`E_EMITTENTE_NON_RISOLTO`).
SPEC_RESELLER = Specializzazione(
    sorgente=SORGENTE_RESELLER,
    nome="Reseller",
    vincoli={
        "uq_resellers_ruolo_emittente": (
            "Questo soggetto e' gia' un reseller dell'azienda su cui lavori."
        ),
        "uq_resellers_codice": ("Esiste gia' un reseller con questo codice.", "codice"),
    },
    campi_testo=("codice", "descrizione"),
    ripiego_integrita="Esiste gia' un reseller con questi dati.",
)


# Scopo: ⭐ COME NASCE UNA SPECIALIZZAZIONE, lato backend, per tutte: il
#        soggetto esistente (obbligatorio), il contatto inline (EMPTY/PARTIAL/
#        VALID: decide SE c'e' un contatto), gli indirizzi del ruolo, la madre
#        del DB in un'istruzione (atomica: i trigger DEFERRED degli indirizzi
#        obbligatori trovano tutto), i vincoli tradotti per nome.
#        `campi`: i campi della riga, gia' letti dal chiamante (ognuno ha i
#        suoi). Le chiavi del payload le valida il chiamante prima.
#        Risultato: `{id, soggetto_ruolo_id}`.
def nasci_specializzazione(
    spec: Specializzazione,
    payload: dict[str, Any],
    campi: dict[str, Any],
    *,
    repository: SpecializzazioniRepository | None = None,
) -> dict[str, Any]:
    soggetto_id = _V.optional_uuid(payload, "soggetto_id")
    ErrorManager.require(soggetto_id is not None, code=E_ANAG_VALIDAZIONE,
                         message="soggetto_id obbligatorio.")
    assert soggetto_id is not None
    contatto = contatto_inline_per_madre(payload.get("contatto"))
    indirizzi = indirizzi_per_madre(payload.get("indirizzi"))
    repo = repository or SpecializzazioniRepository(spec.sorgente)
    specializzazione_id, soggetto_ruolo_id = create_with_constraint_mapping(
        lambda: repo.crea(str(soggetto_id), campi, contatto, indirizzi),
        dict(spec.vincoli),
        default_message=spec.ripiego_integrita,
    )
    return {"id": specializzazione_id, "soggetto_ruolo_id": soggetto_ruolo_id}


class SpecializzazioniService:
    """Gestione di una specializzazione semplice (codice, descrizione, attivo)."""

    def __init__(self, spec: Specializzazione) -> None:
        assert spec.campi_testo, f"{spec.nome}: non e' una specializzazione semplice"
        self.spec = spec
        self._repo = SpecializzazioniRepository(spec.sorgente)

    # Scopo: la pagina della lista configurabile.
    def lista(self, **params: Any) -> tuple[list[dict[str, Any]], int]:
        return self._repo.lista(**params)

    # Scopo: il dettaglio, o 404 `E_ANAG_NOT_FOUND`.
    def dettaglio(self, specializzazione_id: int) -> dict[str, Any]:
        return require_found(
            self._repo.dettaglio(specializzazione_id), f"{self.spec.nome} non trovato.",
        )

    # Scopo: la nascita su un soggetto esistente: chiavi ammesse (400 sulle
    #        ignote, la madre non parte), campi di testo ripuliti (il vuoto e'
    #        assente: il codice lo genera il DB, la descrizione assente cade sul
    #        NOT NULL della colonna e torna 400 sul campo).
    def crea(self, payload: dict[str, Any]) -> dict[str, Any]:
        _V.validate_allowed_keys(
            payload, allowed=self.spec.chiavi_creazione,
            message=f"Payload {self.spec.nome.lower()} non valido.",
        )
        campi = extract_optional_fields(payload, strings=self.spec.campi_testo)
        return nasci_specializzazione(
            self.spec, payload, campi, repository=self._repo,
        )

    # Scopo: la PATCH di `descrizione`, `attivo` e, per chi si ritira,
    #        `obsoleto_dal` (`null` lo rimette in uso). Chiavi fuori contratto
    #        della sorgente e PATCH vuota: 400. La descrizione vuota e' NULL, e
    #        la rifiuta il NOT NULL (400 sul campo); lo spegnimento lo rifiuta
    #        il DB quando non e' ammesso (il PSP con canali accesi, il reseller
    #        nominato: `E_ATTIVO_BLOCK_SI_RITIRA`, sul campo della data).
    def aggiorna(self, specializzazione_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        _V.validate_allowed_keys(
            payload, allowed=self.spec.sorgente.colonne_scrivibili(),
            message=f"Payload {self.spec.nome.lower()} non valido.",
        )
        self.dettaglio(specializzazione_id)
        _V.require_campi_da_aggiornare(payload)
        valori: dict[str, Any] = {}
        if "descrizione" in payload:
            valori["descrizione"] = optional_str(payload, "descrizione")
        if "attivo" in payload:
            attivo = _V.optional_bool(payload, "attivo")
            ErrorManager.require(attivo is not None, code=E_ANAG_VALIDAZIONE,
                                 message="attivo non puo' essere vuoto.")
            valori["attivo"] = attivo
        if "obsoleto_dal" in payload:
            valori["obsoleto_dal"] = _V.optional_date(payload, "obsoleto_dal")
        return update_with_dedup(
            lambda: self._repo.aggiorna(specializzazione_id, valori),
            duplicate_message=self.spec.ripiego_integrita or "Dati duplicati.",
            not_found_message=f"{self.spec.nome} non trovato.",
        )
