{% include-markdown "it/dbzero/config/manual/vw_listini_tipologie_utilities_seed.md" %}
# 🔍 View `vw_listini_tipologie_utilities_seed`

> 📝 **Descrizione**
>
> Il segno del seed di primo impianto sulle righe della matrice utility / tipi di listino (config.listini_tipologie_utilities): una riga per riga (listini_tipologie_utilities_id), con il giudizio di dbops.fn_seed_superficie. nata_dal_seed: la coppia l'ha proposta il software (dbops.fn_seed_riga), non l'installazione; finché nessuno la modifica segue il CSV, dopo non riceve più aggiornamenti. campi_del_software: sulla forma per riga è vuoto, mai NULL. Non elenca le colonne che altri meccanismi tengono ferme: utility e tipo, la chiave della riga, le ferma il lucchetto di colonna (script.trgfn_lock_columns). Nessuna azione di eliminazione: una coppia si spegne con attivo, dal verbo config.fn_imposta_tipo_listino_utility. security_invoker. Si filtra per listini_tipologie_utilities_id.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW config.vw_listini_tipologie_utilities_seed
WITH (security_invoker=true) AS
SELECT ltu.id AS listini_tipologie_utilities_id,
    seed.nata_dal_seed,
    seed.campi_del_software
   FROM (config.listini_tipologie_utilities ltu
     CROSS JOIN LATERAL dbops.fn_seed_superficie('config.listini_tipologie_utilities'::regclass, (ltu.id)::text, ( SELECT dbops.fn_seed_colonne_del_software('config.listini_tipologie_utilities'::regclass) AS fn_seed_colonne_del_software)) seed(nata_dal_seed, campi_del_software));
```

</div>


---
{% include-markdown "signature-core.md" %}
