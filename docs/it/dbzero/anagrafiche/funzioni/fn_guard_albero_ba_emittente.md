{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_albero_ba_emittente.md" %}
# ⚙️ Funzione `fn_guard_albero_ba_emittente`

```sql
CREATE FUNCTION fn_guard_albero_ba_emittente(p_billing_account_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_albero_ba_emittente(p_billing_account_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_padre_id anagrafiche.billing_account.id%TYPE;
    r          record;
BEGIN
    -- ⚠️ SECURITY DEFINER: legge anagrafiche.billing_account, che ha
    --   la RLS. Da SECURITY INVOKER un padre o un figlio di un altro
    --   emittente sarebbe INVISIBILE, e il guard direbbe «a posto»
    --   proprio nel caso che deve bloccare (brief §11.1).
    IF p_billing_account_id IS NULL THEN
        RETURN;
    END IF;

    SELECT ba.parent_account_id
      INTO v_padre_id
      FROM anagrafiche.billing_account ba
     WHERE ba.id = p_billing_account_id;

    -- BA inesistente: non e' compito di questo guard (lo dice la FK,
    -- o E_PARENT_NON_RAGGIUNGIBILE del guard di coerenza).
    IF NOT FOUND THEN
        RETURN;
    END IF;

    -- a) verso il PADRE
    IF v_padre_id IS NOT NULL
       AND NOT anagrafiche.fn_check_ba_coppia_emittente_omogenea(
                 p_billing_account_id, v_padre_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'fn_guard_albero_ba_emittente',
            'E_ALBERO_EMITTENTE_MISTO',
            jsonb_build_object(
                'verso', 'padre',
                'billing_account_id', p_billing_account_id,
                'parent_account_id', v_padre_id,
                'campo',  'parent_account_id',
                'emittente_sr_figlio', anagrafiche.fn_get_emittente_fiscale_id(p_billing_account_id),
                'emittente_sr_padre',  anagrafiche.fn_get_emittente_fiscale_id(v_padre_id)
            ),
            NULL::uuid,
            p_billing_account_id::text,
            v_padre_id::text,
            anagrafiche.fn_get_emittente_fiscale_id(p_billing_account_id)::text,
            anagrafiche.fn_get_emittente_fiscale_id(v_padre_id)::text
        );
    END IF;

    -- b) verso i FIGLI
    --    ⚠️ Il movimento che si dimentica sempre: cambiare
    --    l'emittente di un BA non spacca solo il legame verso
    --    l'alto, spacca anche quelli verso il basso.
    FOR r IN
        SELECT ba.id
          FROM anagrafiche.billing_account ba
         WHERE ba.parent_account_id = p_billing_account_id
         ORDER BY ba.id
    LOOP
        IF NOT anagrafiche.fn_check_ba_coppia_emittente_omogenea(
                 r.id, p_billing_account_id) THEN
            PERFORM script.fn_log_and_raise_error(
                'anagrafiche', 'fn_guard_albero_ba_emittente',
                'E_ALBERO_EMITTENTE_MISTO',
                jsonb_build_object(
                    'verso', 'figlio',
                    'billing_account_id', r.id,
                    'parent_account_id', p_billing_account_id,
                    'campo',  'parent_account_id',
                    'emittente_sr_figlio', anagrafiche.fn_get_emittente_fiscale_id(r.id),
                    'emittente_sr_padre',  anagrafiche.fn_get_emittente_fiscale_id(p_billing_account_id)
                ),
                NULL::uuid,
                r.id::text,
                p_billing_account_id::text,
                anagrafiche.fn_get_emittente_fiscale_id(r.id)::text,
                anagrafiche.fn_get_emittente_fiscale_id(p_billing_account_id)::text
            );
        END IF;
    END LOOP;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_albero_ba_emittente(p_billing_account_id bigint)
IS 'Guard fail-fast: il billing account indicato e'' della stessa azienda del PADRE e di TUTTI i FIGLI (anagrafiche.fn_check_ba_coppia_emittente_omogenea). Solleva E_ALBERO_EMITTENTE_MISTO nominando i due billing account e le due aziende. SECURITY DEFINER perche'' legge anagrafiche.billing_account, che ha la RLS: da INVOKER un padre o un figlio di un''altra azienda sarebbe invisibile, e il guard tacerebbe proprio nel caso da fermare. Nessuna eccezione e nessuna GUC di override. Risponde a una domanda diversa da quella della storia: il cambio d''azienda di un billing account che ha documenti lo ferma anagrafiche.trgfn_efba_guard_storia_emittente, e i due controlli si sommano.';
```

</div>

---
{% include-markdown "signature-core.md" %}
