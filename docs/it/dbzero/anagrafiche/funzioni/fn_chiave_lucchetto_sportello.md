{% include-markdown "it/dbzero/anagrafiche/manual/fn_chiave_lucchetto_sportello.md" %}
# ⚙️ Funzione `fn_chiave_lucchetto_sportello`

```sql
CREATE FUNCTION fn_chiave_lucchetto_sportello(p_stato_id integer, p_bank_code text, p_branch_code text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_chiave_lucchetto_sportello(p_stato_id integer, p_bank_code text, p_branch_code text)
 RETURNS bigint
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    -- Non concat_ws, che e' STABLE: i cast a testo e || sono IMMUTABLE.
    SELECT pg_catalog.hashtextextended(
               'anagrafiche.sportello:' || coalesce(p_stato_id::text, '')
               || '|' || coalesce(p_bank_code, '') || '|' || coalesce(p_branch_code, ''), 0);
$function$

COMMENT ON FUNCTION anagrafiche.fn_chiave_lucchetto_sportello(p_stato_id integer, p_bank_code text, p_branch_code text)
IS 'La chiave del lucchetto di transazione (pg_advisory_xact_lock) di uno sportello nel paese: paese,
codice della banca e codice della filiale, nella forma della normalizzazione. Lo prendono
anagrafiche.trgfn_bank_branches_guard_unica_per_paese e
anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese prima di cercare lo stesso sportello
(anagrafiche.fn_filiale_stessi_codici): due scritture dello stesso sportello si mettono in fila. Resta
eseguibile dall''app: e'' un calcolo che non legge tabelle, e la RLS non ne cambia la risposta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
