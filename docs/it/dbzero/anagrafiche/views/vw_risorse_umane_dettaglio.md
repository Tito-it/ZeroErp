{% include-markdown "it/dbzero/anagrafiche/manual/vw_risorse_umane_dettaglio.md" %}
# 🔍 View `vw_risorse_umane_dettaglio`

> 📝 **Descrizione**
>
> Una riga per rapporto di lavoro (anagrafiche.risorse_umane), col soggetto della persona, il suo contatto predefinito di soggetto (default_contatto_id), la qualifica e il reparto; le colonne del rapporto portano il prefisso risorsa_umana_ dove il nome si ripete. Non e' security_invoker: le tabelle che legge non hanno la RLS.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_risorse_umane_dettaglio
WITH (security_invoker=true) AS
SELECT ru.id AS risorsa_umana_id,
    ru.soggetto_id AS risorsa_umana_soggetto_id,
    ru.soggetto_ruolo_id,
    ru.qualifica_id,
    ru.unita_organizzativa_id,
    ru.valido_dal,
    ru.valido_al,
    ru.attivo AS risorsa_umana_attivo,
    ru.meta AS risorsa_umana_meta,
    ru.tx_id AS risorsa_umana_tx_id,
    ru.data_insert AS risorsa_umana_data_insert,
    ru.user_insert AS risorsa_umana_user_insert,
    ru.data_update AS risorsa_umana_data_update,
    ru.user_update AS risorsa_umana_user_update,
    s.id AS soggetto_id,
    s.codice AS soggetto_codice,
    s.ragione_sociale,
    s.ragione_sociale_completa,
    s.cognome,
    s.nome,
    s.id_fiscale_univoco_cf_piva,
    s.partita_iva,
    s.codice_fiscale,
    s.stato_id,
    s.comune_id,
    s.titolo_cortesia_id,
    cps.contatto_id AS default_contatto_id,
    s.tipo_soggetto_dettaglio_id,
    s.tx_id AS soggetto_tx_id,
    s.attivo AS soggetto_attivo,
    q.id AS qualifica_id_anagrafica,
    q.codice AS qualifica_codice,
    q.codice_interno AS qualifica_codice_interno,
    q.descrizione AS qualifica_descrizione,
    q.attivo AS qualifica_attivo,
    uo.id AS unita_organizzativa_id_anagrafica,
    uo.codice AS unita_organizzativa_codice,
    uo.codice_interno AS unita_organizzativa_codice_interno,
    uo.descrizione AS unita_organizzativa_descrizione,
    uo.parent_id AS unita_organizzativa_parent_id,
    uo.attivo AS unita_organizzativa_attivo
   FROM ((((anagrafiche.risorse_umane ru
     JOIN anagrafiche.soggetti s ON ((s.id = ru.soggetto_id)))
     LEFT JOIN config.qualifiche q ON ((q.id = ru.qualifica_id)))
     LEFT JOIN config.unita_organizzative uo ON ((uo.id = ru.unita_organizzativa_id)))
     LEFT JOIN anagrafiche.vw_contatti_predefiniti_soggetto cps ON ((cps.soggetto_id = s.id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
