{% include-markdown "it/dbzero/script/manual/uuid_nil.md" %}
# ⚙️ Funzione `uuid_nil`

```sql
CREATE FUNCTION uuid_nil()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.uuid_nil()
 RETURNS uuid
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT '00000000-0000-0000-0000-000000000000'::uuid;
$function$

COMMENT ON FUNCTION script.uuid_nil()
IS 'L''UUID di soli zeri, che vuol dire «nessun identificativo». Lo usano dbops.trgfn_tx_id_managed e dbops.fn_get_or_create_session_tx_id per riconoscere un tx_id non assegnato. IMMUTABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
