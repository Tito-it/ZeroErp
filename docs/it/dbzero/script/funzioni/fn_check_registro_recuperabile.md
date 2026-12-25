{% include-markdown "it/dbzero/script/manual/fn_check_registro_recuperabile.md" %}
# ⚙️ Funzione `fn_check_registro_recuperabile`

```sql
CREATE FUNCTION fn_check_registro_recuperabile(p_registro_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_registro_recuperabile(p_registro_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public'
AS $function$
-- Scopo: dire se la procedura di recupero dei numeri vale per un registro.
--   Funzione PURA (fn_check_*): nessuna scrittura, nessun raise di dominio.
-- Ritorna: [] se vale; altrimenti un array con un motivo
--   {codice, reason, reason_key, dettaglio, valori}.
-- ⚠️ Non dice se c'e' qualcosa da liberare (vendite.
--   fn_recupero_fatture_punti_di_partenza) ne' se chi chiede ha il permesso
--   (azione recupera_numeri_fatture).
DECLARE
    v_famiglia vendite.registri_fatturazione.famiglia_documento%TYPE;
    v_codice   vendite.registri_fatturazione.codice%TYPE;
BEGIN
    IF p_registro_id IS NULL OR p_registro_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_check_registro_recuperabile',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_registro_id',
                               'valore', p_registro_id),
            NULL::uuid,
            'script.fn_check_registro_recuperabile',
            'identificativo del registro non valido');
    END IF;

    SELECT r.famiglia_documento, r.codice
      INTO v_famiglia, v_codice
      FROM vendite.registri_fatturazione r
     WHERE r.id = p_registro_id;

    -- Non si risponde []: sarebbe «vale» su un registro che non c'e'.
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_check_registro_recuperabile',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('registro_id', p_registro_id),
            NULL::uuid,
            'script.fn_check_registro_recuperabile',
            concat('registro ', p_registro_id, ' inesistente'));
    END IF;

    -- ⛔ Solo i registri delle fatture: gli altri documenti non vanno allo
    --   SDI, e per loro «uscito» e' un'altra cosa.
    IF v_famiglia IS DISTINCT FROM 'FATTURA' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RECUPERO_REGISTRO_NON_DI_FATTURE',
            'reason',     'NON_DI_FATTURE',
            'reason_key', 'amministrazione.registri_fatturazione.recupero_blocco.non_di_fatture',
            'dettaglio',  jsonb_build_object('registro_id', p_registro_id,
                                             'codice',      v_codice,
                                             'famiglia',    v_famiglia),
            'valori',     jsonb_build_array(v_codice)));
    END IF;

    RETURN '[]'::jsonb;
END;
$function$

COMMENT ON FUNCTION script.fn_check_registro_recuperabile(p_registro_id bigint)
IS 'Funzione pura (fn_check_*): la procedura di recupero dei numeri vale per questo registro? Ritorna [] se vale, altrimenti un array con un motivo {codice, reason, reason_key, dettaglio, valori}: E_RECUPERO_REGISTRO_NON_DI_FATTURE, il registro numera un''altra famiglia di documenti (dettaglio: registro_id, codice, famiglia; valore: il codice del registro). Il contatore delle altre famiglie va solo avanti. Non dice se c''e'' qualcosa da liberare, che e'' vendite.fn_recupero_fatture_punti_di_partenza, ne'' se chi chiede ha il permesso, che e'' l''azione recupera_numeri_fatture. La legge vendite.fn_recupero_fatture_contatore per rifiutare, e l''applicazione la puo'' leggere anche in lista, una riga per registro. Registro assente, non positivo o inesistente: E_VENDITE_CHIAMATA_NON_VALIDA. STABLE, SECURITY INVOKER: legge solo vendite.registri_fatturazione, che non ha RLS.';
```

</div>

---
{% include-markdown "signature-core.md" %}
