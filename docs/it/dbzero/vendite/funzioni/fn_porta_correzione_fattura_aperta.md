# ⚙️ Funzione `fn_porta_correzione_fattura_aperta`

```sql
CREATE FUNCTION fn_porta_correzione_fattura_aperta(p_tabella regclass)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_porta_correzione_fattura_aperta(p_tabella regclass)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: dire se la porta della correzione di una fattura numerata e'
    --   aperta per la scrittura su p_tabella (in un trigger: TG_RELID): la GUC
    --   zeroerp.correzione_fattura accesa, e chi scrive e' il proprietario.
    -- ⚠️ INVOKER, ed e' portante: script.fn_is_proprietario_tabella guarda
    --   current_user, cioe' chi scrive davvero.
    SELECT COALESCE(lower(current_setting('zeroerp.correzione_fattura', true)), '')
               IN ('on', 'true', '1')
           AND script.fn_is_proprietario_tabella(p_tabella)
$function$

COMMENT ON FUNCTION vendite.fn_porta_correzione_fattura_aperta(p_tabella regclass)
IS 'La porta della correzione di una fattura numerata: vera se la GUC zeroerp.correzione_fattura e'' accesa (on, true, 1) e chi scrive e'' il proprietario della tabella (script.fn_is_proprietario_tabella). La legge un guard solo, la sola aggiunta di anagrafiche.soggetti_titoli_iva_movimenti, che lascia cancellare i movimenti di un documento. La GUC la accende e la spegne vendite.fn_apri_correzione_fattura, verbo SECURITY DEFINER: per l''applicazione la porta e'' sempre chiusa. Il numero della fattura e il contatore non passano da qui. INVOKER: deve vedere chi scrive.';
```

</div>

---
{% include-markdown "signature-core.md" %}
