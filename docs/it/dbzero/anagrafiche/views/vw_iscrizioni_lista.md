{% include-markdown "it/dbzero/anagrafiche/manual/vw_iscrizioni_lista.md" %}
# 🔍 View `vw_iscrizioni_lista`

> 📝 **Descrizione**
>
> Una riga per domanda d'iscrizione (anagrafiche.iscrizioni), sorgente della lista configurabile anagrafiche.iscrizioni: la data, lo stato, la porta (porta_url) e la sua azienda (emittente_ragione_sociale), l'utility scelta, l'email, la natura dichiarata, il nominativo (script.fn_ragione_sociale_completa) e l'identificativo dichiarati (id_fiscale_univoco_cf_piva), il codice del motivo, il testo del rifiuto dell'operatore (motivo_rifiuto), l'esito: il soggetto che la conferma ha creato o agganciato, e il cliente solo se la conferma l'ha creato (un cliente che c'era gia' non si scrive, e cliente_id resta vuoto). stato_key e motivo_key sono le chiavi i18n dei due codici (motivo_key c'e' solo dove c'e' il codice). Porta, azienda, utility e natura in LEFT JOIN: la domanda resta anche quando il lettore non vede quella riga. security_invoker: l'operatore vede le domande delle aziende del suo perimetro.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_iscrizioni_lista
WITH (security_invoker=true) AS
SELECT i.id,
    i.data_insert,
    i.stato,
    ('anagrafiche.iscrizioni.stato.'::text || lower((i.stato)::text)) AS stato_key,
    i.porta_id,
    p.url AS porta_url,
    i.emittente_soggetto_ruolo_id,
    s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
    i.utility_id,
    u.descrizione AS utility_descrizione,
    i.email,
    i.tipo_soggetto_dettaglio_id,
    tsd.codice_interno AS natura_codice_interno,
    tsd.descrizione AS natura_descrizione,
    script.fn_ragione_sociale_completa(i.ragione_sociale, i.cognome, i.nome) AS ragione_sociale_completa,
    i.codice_fiscale,
    i.partita_iva,
    script.fn_id_fiscale_univoco_cf_piva(i.codice_fiscale, i.partita_iva) AS id_fiscale_univoco_cf_piva,
    i.motivo,
    ('anagrafiche.iscrizioni.motivo.'::text || lower(i.motivo)) AS motivo_key,
    i.motivo_rifiuto,
    i.esito_at,
    i.soggetto_id,
    i.cliente_id
   FROM (((((anagrafiche.iscrizioni i
     LEFT JOIN anagrafiche.emittenti_fiscali_porte p ON ((p.id = i.porta_id)))
     LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON ((sr_ef.id = i.emittente_soggetto_ruolo_id)))
     LEFT JOIN anagrafiche.soggetti s_ef ON ((s_ef.id = sr_ef.soggetto_id)))
     LEFT JOIN config.utilities u ON ((u.id = i.utility_id)))
     LEFT JOIN config.tipi_soggetto_dettaglio tsd ON ((tsd.id = i.tipo_soggetto_dettaglio_id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
