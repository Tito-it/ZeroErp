{% include-markdown "it/dbzero/script/manual/fn_check_scadenza_di_fattura.md" %}
# ⚙️ Funzione `fn_check_scadenza_di_fattura`

```sql
CREATE FUNCTION fn_check_scadenza_di_fattura(p_scadenza_id bigint, p_fattura_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_scadenza_di_fattura(p_scadenza_id bigint, p_fattura_id bigint)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Rispondere a UNA domanda di fatto — «la rata indicata
    --   appartiene alla fattura indicata?» — senza che la row
    --   security la trasformi in «...e riesco a vederla?».
    --
    -- ⚠️ NON solleva mai: e' una fn_check_*. Chi la chiama sa
    --    quale messaggio dare, questa sa solo il fatto.
    --
    -- ℹ️ Su un parametro nullo risponde NULL: «la domanda non si
    --    pone» non e' ne' vero ne' falso, e chi chiama non la fa
    --    mai con un nullo.
    -- =========================================================
    IF p_scadenza_id IS NULL OR p_fattura_id IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN EXISTS (
        SELECT 1
          FROM vendite.fatture_scadenze s
         WHERE s.id = p_scadenza_id
           AND s.fattura_id = p_fattura_id
    );
END;
$function$

COMMENT ON FUNCTION script.fn_check_scadenza_di_fattura(p_scadenza_id bigint, p_fattura_id bigint)
IS 'Questa rata appartiene a questa fattura? Risposta letta fuori dalla RLS. vendite.fatture_scadenze ha la RLS, e un guard che leggesse sotto RLS non distinguerebbe «non appartiene», che e'' un''incoerenza da rifiutare, da «non la vedo», che e'' una riga legittima di un''altra azienda. La chiave esterna sa che la rata esiste, questa sa di chi e''. Non allarga nessun perimetro: risponde un booleano su una coppia che il chiamante ha gia'' nominato. Un parametro NULL -> NULL: la domanda non si pone. Non solleva: decide il guard che la chiama, pagamenti.trgfn_vendite_contabili_righe_guard_rata. SECURITY DEFINER del proprietario, search_path bloccato. STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
