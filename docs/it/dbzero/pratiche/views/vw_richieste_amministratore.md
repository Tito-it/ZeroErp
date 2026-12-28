{% include-markdown "it/dbzero/pratiche/manual/vw_richieste_amministratore.md" %}
# 🔍 View `vw_richieste_amministratore`

> 📝 **Descrizione**
>
> Le richieste all'amministratore, una riga per richiesta: oggetto, rifiuto, modifica voluta e nota (pratiche.richieste_amministratore), azienda, richiedente e scadenza della pratica, stato del suo unico step, esito e risposta. aperta: la pratica e' APERTA. ritirabile: aperta e con lo step ancora da eseguire. risposta_da_leggere: c'e' una risposta e chi ha chiesto non l'ha segnata come letta. security_invoker: un operatore legge le richieste che ha aperto lui, un SUPER_ADMIN quelle dell'azienda scelta, o tutte se non ne ha scelta una; con un'azienda scelta le altre le rende pratiche.fn_richieste_amministratore_di_tutte_le_aziende.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW pratiche.vw_richieste_amministratore
WITH (security_invoker=true) AS
SELECT p.id AS pratica_id,
    p.codice AS pratica_codice,
    p.emittente_fiscale_id,
    s.ragione_sociale_completa AS emittente_ragione_sociale,
    p.richiedente_auth_user_id,
    ( SELECT sq.ragione_sociale_completa
           FROM ((anagrafiche.identita_digitali idg
             JOIN anagrafiche.soggetti_ruoli srq ON ((srq.id = idg.soggetto_ruolo_id)))
             JOIN anagrafiche.soggetti sq ON ((sq.id = srq.soggetto_id)))
          WHERE ((idg.auth_user_id = p.richiedente_auth_user_id) AND (idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo))
          ORDER BY idg.attivo DESC, idg.id
         LIMIT 1) AS richiedente,
    r.target_tipo,
    te.etichetta_key AS target_etichetta_key,
    r.target_chiave,
    r.codice_rifiuto,
    r.campo,
    r.modifica_voluta,
    r.nota,
    r.data_insert AS inviata_il,
    p.data_scadenza,
    sp.codice_interno AS stato_pratica,
    f.id AS flusso_id,
    sf.codice_interno AS stato_flusso,
    f.risorsa_umana_id AS in_carico_risorsa_umana_id,
    f.esito,
    f.note_esito AS risposta,
    r.risposta_letta_il,
    ((sp.codice_interno)::text = 'APERTA'::text) AS aperta,
    (((sp.codice_interno)::text = 'APERTA'::text) AND ((sf.codice_interno)::text = 'DA_ESEGUIRE'::text)) AS ritirabile,
    (((sf.codice_interno)::text = 'COMPLETATO'::text) AND (r.risposta_letta_il IS NULL)) AS risposta_da_leggere
   FROM ((((((((pratiche.richieste_amministratore r
     JOIN pratiche.pratiche p ON ((p.id = r.pratica_id)))
     JOIN config.stati_pratiche sp ON ((sp.id = p.stato_id)))
     JOIN config.tipi_entita te ON ((te.codice = r.target_tipo)))
     JOIN pratiche.flussi f ON ((f.pratica_id = p.id)))
     JOIN config.stati_flussi_pratiche sf ON ((sf.id = f.stato_id)))
     JOIN anagrafiche.emittenti_fiscali ef ON ((ef.id = p.emittente_fiscale_id)))
     JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = ef.soggetto_ruolo_id)))
     JOIN anagrafiche.soggetti s ON ((s.id = sr.soggetto_id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
