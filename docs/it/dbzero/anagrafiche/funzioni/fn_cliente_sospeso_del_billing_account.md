# ⚙️ Funzione `fn_cliente_sospeso_del_billing_account`

```sql
CREATE FUNCTION fn_cliente_sospeso_del_billing_account(p_billing_account_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_cliente_sospeso_del_billing_account(p_billing_account_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: il cliente del conto e' sospeso. Tre stati: sospeso fatturabile,
    --   sospeso non fatturabile, richiesta di sospensione.
    SELECT EXISTS (
               SELECT 1
                 FROM anagrafiche.clienti c
                 JOIN config.stati_cliente s ON s.id = c.stato_cliente_id
                WHERE c.billing_account_id = p_billing_account_id
                  AND s.codice_interno IN ('SF', 'SC', 'RS'))
$function$

COMMENT ON FUNCTION anagrafiche.fn_cliente_sospeso_del_billing_account(p_billing_account_id bigint)
IS 'Vero se il cliente del billing account e'' sospeso: il suo stato (config.stati_cliente.codice_interno) e'' SF, sospeso fatturabile, SC, sospeso non fatturabile, o RS, richiesta di sospensione. Falso se il conto non ha un cliente, non c''e'' o l''id e'' NULL: mai NULL, non solleva. Sede unica di «sospeso» per i freni dei documenti: la legge script.fn_check_ddt_emittibile. SECURITY DEFINER: legge anche il cliente fuori dal perimetro di chi chiama, e risponde solo si'' o no.';
```

</div>

---
{% include-markdown "signature-core.md" %}
