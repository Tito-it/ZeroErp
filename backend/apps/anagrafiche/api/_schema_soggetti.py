# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Gli schemi OpenAPI dei corpi del soggetto (creazione e PATCH), dal
#        building block `core/api/schema_da_contratto`, col dizionario dei TIPI
#        delle chiavi.
# Note: ⭐ I tipi vengono dalle colonne (docs/it/dbzero/anagrafiche/tabelle:
#       `soggetti`, `dati_societari`).
#       ⚠️ La PATCH ha un contratto nel service; la creazione no (legge le
#       chiavi che conosce e ignora le altre), percio' le sue chiavi si
#       dichiarano qui, in `CREATE_KEYS_SOGGETTO`.
# ------------------------------------------------------------

from __future__ import annotations

from drf_spectacular.utils import inline_serializer
from rest_framework import serializers

from apps.anagrafiche.api.schema_indirizzo import campi_indirizzo_madre
from apps.anagrafiche.services.soggetti_service import (
    DATI_SOCIETARI_KEYS,
    UPDATE_KEYS_SOGGETTO,
)
from apps.core.api.schema_da_contratto import (
    Tipi,
    booleano,
    data,
    decimale,
    intero,
    schema_da_contratto,
    testo,
)

TIPI_SOGGETTO: Tipi = {
    "tipo_soggetto_dettaglio_id": (intero, False),
    "cognome": (testo, True),
    "nome": (testo, True),
    "ragione_sociale": (testo, True),
    "codice_fiscale": (testo, True),
    "partita_iva": (testo, True),
    "stato_id": (intero, False),
    "sesso": (testo, True),
    "data_nascita": (data, True),
    # La colonna, e il nome con cui la chiama il form.
    "comune_id": (intero, True),
    "comune_nascita_id": (intero, True),
    "cliente_pa": (testo, False),
    "split_payment": (testo, False),
    # Solo alla creazione.
    "stato_iso2": (testo, True),
    "auto_clone": (booleano, True),
}

# La sezione e' a STATO INTERO: una chiave assente vale `null`.
TIPI_DATI_SOCIETARI: Tipi = {
    "forma_giuridica_id": (intero, True),
    "id_prov_iscri_rea": (intero, True),
    "iscrizione_rea": (testo, True),
    "capitale_sociale": (decimale, True),
    "socio_unico": (testo, True),
    "liquidazione": (testo, True),
    "destinatario_fe": (testo, True),
    "pec_fatturazione": (testo, True),
    "codice_sdi": (testo, True),
    "data_costituzione": (data, True),
}

TIPI_CONTATTO_NASCITA: Tipi = {
    "nominativo": (testo, False),
    "tipo_contatto_id": (intero, False),
    "email": (testo, True),
    "telefono": (testo, True),
    "cellulare": (testo, True),
    "pec": (testo, True),
    "unita_organizzativa_id": (intero, True),
    "note": (testo, True),
}

CREATE_KEYS_SOGGETTO: frozenset[str] = frozenset({
    "tipo_soggetto_dettaglio_id", "cognome", "nome", "ragione_sociale",
    "codice_fiscale", "partita_iva", "stato_iso2", "sesso", "data_nascita",
    "comune_nascita_id", "auto_clone", "contatto", "dati_societari",
    "indirizzi", "indirizzo",
})


# Scopo: la sezione dati societari, un campo nuovo per ogni schema che la usa.
def _dati_societari(nome: str) -> serializers.Field:
    schema = schema_da_contratto(nome, DATI_SOCIETARI_KEYS, tipi=TIPI_DATI_SOCIETARI)
    # ⚠️ Un'istanza nuova, non `schema.required = False`: DRF ricostruisce il
    #    campo dai parametri di nascita, e la sezione tornava obbligatoria.
    return type(schema)(required=False)


# Scopo: un elenco di indirizzi nella grammatica della madre del DB.
def _indirizzi(nome: str, *, required: bool = False) -> serializers.Field:
    return serializers.ListField(
        child=inline_serializer(name=nome, fields=campi_indirizzo_madre()), required=required,
    )


SOGGETTO_CREATE_REQUEST = schema_da_contratto(
    "SoggettoCreateReq", CREATE_KEYS_SOGGETTO, tipi=TIPI_SOGGETTO,
    # Il resto dipende dalla natura (cognome, nome e CF per la persona fisica,
    # ragione sociale per societa' ed enti): lo giudica il service.
    obbligatorie=("tipo_soggetto_dettaglio_id",),
    speciali={
        "contatto": schema_da_contratto(
            "SoggettoCreateContatto", TIPI_CONTATTO_NASCITA, tipi=TIPI_CONTATTO_NASCITA,
            obbligatorie=("nominativo", "tipo_contatto_id"),
        ),
        "dati_societari": _dati_societari("SoggettoCreateDatiSocietari"),
        # `auto_clone` (assente = vero) copia il primo sui tipi obbligatori
        # che mancano. `indirizzo`: la forma singola, in aggiunta all'elenco.
        "indirizzi": _indirizzi("SoggettoCreateIndirizzo"),
        "indirizzo": inline_serializer(
            name="SoggettoCreateIndirizzoSingolo", fields=campi_indirizzo_madre(), required=False,
        ),
    },
)

SOGGETTO_UPDATE_REQUEST = schema_da_contratto(
    "SoggettoUpdateReq", UPDATE_KEYS_SOGGETTO, tipi=TIPI_SOGGETTO,
    speciali={
        "dati_societari": _dati_societari("SoggettoUpdateDatiSocietari"),
        # Col cambio di natura (R-7, brief-db-fornitore-privato-indirizzi
        # §13.4): gli indirizzi che la natura nuova chiede, scritti dopo la
        # riga nella stessa transazione. Senza la natura sono un 400.
        "indirizzi": _indirizzi("SoggettoUpdateIndirizzo"),
        "indirizzi_ruoli": serializers.ListField(
            child=inline_serializer(name="SoggettoUpdateIndirizziRuolo", fields={
                "soggetto_ruolo_id": serializers.IntegerField(),
                "indirizzi": _indirizzi("SoggettoUpdateIndirizzoRuolo", required=True),
            }),
            required=False,
        ),
    },
)
