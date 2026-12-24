# ⚙️ Funzione `fn_porta_recupero_numeri_aperta`

```sql
CREATE FUNCTION fn_porta_recupero_numeri_aperta(p_tabella regclass)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_porta_recupero_numeri_aperta(p_tabella regclass)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: dire se la porta della procedura di recupero dei numeri e'
    --   aperta per la scrittura su p_tabella (in un trigger: TG_RELID).
    --   Due condizioni in AND: la GUC zeroerp.recupero_numeri_fatture
    --   accesa, e chi scrive e' il proprietario della tabella.
    -- ⚠️ INVOKER, ed e' portante: script.fn_is_proprietario_tabella guarda
    --   current_user, cioe' chi scrive davvero.
    -- ⚠️ La GUC e' un interruttore: che cosa lascia passare lo decide
    --   ogni guard, non lei.
    SELECT COALESCE(lower(current_setting('zeroerp.recupero_numeri_fatture', true)), '')
               IN ('on', 'true', '1')
           AND script.fn_is_proprietario_tabella(p_tabella)
$function$

COMMENT ON FUNCTION vendite.fn_porta_recupero_numeri_aperta(p_tabella regclass)
IS 'La porta della procedura di recupero dei numeri di fattura: vera se la GUC zeroerp.recupero_numeri_fatture e'' accesa (on, true, 1) e chi scrive e'' il proprietario della tabella (script.fn_is_proprietario_tabella). La leggono tre guard: vendite.trgfn_fatture_guard_numero_fiscale (passa solo il numero che torna vuoto), vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra (il contatore di un registro di fatture scende, mai sotto il seme) e anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_append_only (passa la cancellazione del movimento di un documento). La GUC la accende e la spegne vendite.fn_recupera_numeri_fatture, verbo SECURITY DEFINER: per l''applicazione la porta e'' sempre chiusa. INVOKER: deve vedere chi scrive.';
```

</div>

---
{% include-markdown "signature-core.md" %}
