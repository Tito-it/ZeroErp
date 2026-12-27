{% include-markdown "it/dbzero/script/manual/fn_sqlstate_di_ambiente.md" %}
# ⚙️ Funzione `fn_sqlstate_di_ambiente`

```sql
CREATE FUNCTION fn_sqlstate_di_ambiente(p_sqlstate text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_sqlstate_di_ambiente(p_sqlstate text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    -- =========================================================
    -- Scopo:
    --   Dire se un SQLSTATE e' un guasto dell'AMBIENTE, cioe' una
    --   cosa che rimedia chi gestisce il server o il database, e
    --   non lo sviluppo. NULL -> false.
    -- =========================================================
    SELECT COALESCE(
               left(p_sqlstate, 2) IN ('08', '53', '57', '58')
               OR p_sqlstate IN ('42501', '55P03'),
               false);
$function$

COMMENT ON FUNCTION script.fn_sqlstate_di_ambiente(p_sqlstate text)
IS 'Uno SQLSTATE e'' un guasto dell''ambiente, cioe'' una cosa che rimedia chi gestisce il server o il database? true per le classi 08 (connessione), 53 (risorse), 57 (intervento dell''operatore), 58 (sistema), e per 42501 (privilegio mancante) e 55P03 (lock non ottenuto). Il deadlock 40P01 e gli altri codici della classe 42 restano fuori: sono difetti del programma. NULL -> false. Sede unica della lista: la usano la causa di maintenance.vw_job_run_da_guardare, i gestori d''errore delle automazioni (dbops.fn_run_automations_*), che rilanciano l''errore originale quando risponde si'', e il backend. IMMUTABLE, PARALLEL SAFE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
