{% include-markdown "it/dbzero/pagamenti/manual/vw_saldi_rate.md" %}
# 🔍 View `vw_saldi_rate`

> 📝 **Descrizione**
>
> Il saldo di tutte le rate visibili a chi legge: saldo, in_lavorazione, incassato e has_movimenti per scadenza_id. E' pagamenti.fn_get_saldi_rate chiamata su tutte le rate, non una seconda formula. Serve a uno scadenzario, e aggrega tutto: per le rate di una pagina si chiama la funzione coi loro id. security_invoker: ognuno vede le rate del suo perimetro; l'opzione va ripetuta a ogni CREATE OR REPLACE VIEW, che altrimenti la toglie.

> 🔒 **Opzioni di sicurezza**: `security_invoker=on` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW pagamenti.vw_saldi_rate
WITH (security_invoker=on) AS
SELECT scadenza_id,
    saldo,
    in_lavorazione,
    incassato,
    has_movimenti
   FROM pagamenti.fn_get_saldi_rate(ARRAY( SELECT s.id
           FROM vendite.fatture_scadenze s), NULL::bigint) r(scadenza_id, saldo, in_lavorazione, incassato, has_movimenti);
```

</div>


---
{% include-markdown "signature-core.md" %}
