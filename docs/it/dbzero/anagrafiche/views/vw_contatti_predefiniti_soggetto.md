{% include-markdown "it/dbzero/anagrafiche/manual/vw_contatti_predefiniti_soggetto.md" %}
# 🔍 View `vw_contatti_predefiniti_soggetto`

> 📝 **Descrizione**
>
> Il contatto predefinito del contesto del soggetto: per ogni soggetto, il contatto con is_default che non appartiene a un ruolo ne' a un'istanza. Una riga al piu' per soggetto, per l'indice unico uq_contatti_predefinito_contesto (un predefinito per contesto): chi la mette in join non moltiplica le righe. E' la sola sede di «quale contatto e' il predefinito del soggetto»: la leggono in join anagrafiche.vw_soggetti_ruoli_dettaglio, anagrafiche.vw_risorse_umane_dettaglio e script.fn_get_soggetto_dati_by_ruolo, che lo espongono come default_contatto_id. Non e' il predefinito piu' specifico fra i contesti (ruolo, istanza): quello lo risolve script.fn_get_contatto_default.

> 🔒 **Opzioni di sicurezza**: `security_invoker=on` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_contatti_predefiniti_soggetto
WITH (security_invoker=on) AS
SELECT soggetto_id,
    id AS contatto_id
   FROM anagrafiche.contatti c
  WHERE ((soggetto_ruolo_id IS NULL) AND (istanza_utility_id IS NULL) AND is_default);
```

</div>


---
{% include-markdown "signature-core.md" %}
