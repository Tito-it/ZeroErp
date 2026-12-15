{% include-markdown "it/dbzero/anagrafiche/manual/fn_chiave_lucchetto_catena_pdp.md" %}
# ⚙️ Funzione `fn_chiave_lucchetto_catena_pdp`

```sql
CREATE FUNCTION fn_chiave_lucchetto_catena_pdp(p_pdp_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_chiave_lucchetto_catena_pdp(p_pdp_id bigint)
 RETURNS bigint
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    SELECT hashtextextended('anagrafiche.catena_istanze_pdp:' || p_pdp_id::text, 0);
$function$

COMMENT ON FUNCTION anagrafiche.fn_chiave_lucchetto_catena_pdp(p_pdp_id bigint)
IS 'La chiave del lucchetto di transazione (pg_advisory_xact_lock) della catena delle istanze di un
punto di prelievo. Sede unica: la legge anagrafiche.fn_ricalcola_catena_istanze_pdp, e chi prende piu''
lucchetti di catena in un''istruzione la passa ad anagrafiche.fn_prendi_lucchetti_catena. Un PDP NULL da''
NULL (nessun lucchetto). Resta eseguibile dall''app: e'' un calcolo che non legge tabelle, e la RLS non ne
cambia la risposta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
