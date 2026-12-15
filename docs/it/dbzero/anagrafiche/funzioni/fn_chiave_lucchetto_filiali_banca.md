{% include-markdown "it/dbzero/anagrafiche/manual/fn_chiave_lucchetto_filiali_banca.md" %}
# ⚙️ Funzione `fn_chiave_lucchetto_filiali_banca`

```sql
CREATE FUNCTION fn_chiave_lucchetto_filiali_banca(p_soggetto_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_chiave_lucchetto_filiali_banca(p_soggetto_id uuid)
 RETURNS bigint
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    SELECT pg_catalog.hashtextextended('anagrafiche.filiali_banca:' || p_soggetto_id::text, 0);
$function$

COMMENT ON FUNCTION anagrafiche.fn_chiave_lucchetto_filiali_banca(p_soggetto_id uuid)
IS 'La chiave del lucchetto di transazione (pg_advisory_xact_lock) delle filiali di una banca (il
soggetto, che ne dice il paese). Lo prendono anagrafiche.trgfn_bank_branches_guard_unica_per_paese prima
di leggere il paese del soggetto, e anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese prima di
cercare le filiali, quando lo stato cambia: una filiale che nasce mentre la sua banca cambia paese si
giudica nel paese nuovo, oppure il soggetto la vede. Un id NULL da'' NULL. Resta eseguibile dall''app:
e'' un calcolo che non legge tabelle, e la RLS non ne cambia la risposta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
