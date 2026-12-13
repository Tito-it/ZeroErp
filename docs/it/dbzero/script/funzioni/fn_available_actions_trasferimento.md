{% include-markdown "it/dbzero/script/manual/fn_available_actions_trasferimento.md" %}
# ⚙️ Funzione `fn_available_actions_trasferimento`

```sql
CREATE FUNCTION fn_available_actions_trasferimento(p_trasferimento_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_available_actions_trasferimento(p_trasferimento_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: la capability di un trasferimento interno per il detail API.
--   Involucro: vedi fn_available_actions_inventario.
BEGIN
    RETURN script.fn_available_actions_documento_interno('TRASFERIMENTO', p_trasferimento_id);
END;
$function$

COMMENT ON FUNCTION script.fn_available_actions_trasferimento(p_trasferimento_id bigint)
IS 'Capability di un trasferimento interno di magazzino per il detail API: involucro di script.fn_available_actions_documento_interno(''TRASFERIMENTO'', id), dove sta la regola, una sola per le tre famiglie di documenti interni. Esiste perche'' il backend chiama la capability per entita''. NULL se il trasferimento non si legge.';
```

</div>

---
{% include-markdown "signature-core.md" %}
