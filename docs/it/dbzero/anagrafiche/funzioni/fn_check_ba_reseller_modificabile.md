{% include-markdown "it/dbzero/anagrafiche/manual/fn_check_ba_reseller_modificabile.md" %}
# ⚙️ Funzione `fn_check_ba_reseller_modificabile`

```sql
CREATE FUNCTION fn_check_ba_reseller_modificabile(p_billing_account_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_check_ba_reseller_modificabile(p_billing_account_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    -- l'array dei motivi: nessuna colonna dietro
    v_motivi    jsonb := '[]'::jsonb;
    v_codice_ba anagrafiche.billing_account.codice%TYPE;
    -- l'elenco «famiglia: n» e il totale, per la frase
    v_elenco    text;    -- la frase composta: nessuna colonna
    v_totale    bigint;  -- un conteggio: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dire se il reseller del billing account si puo' ancora
    --   cambiare: si', finche' il billing account non ha
    --   documenti. Risponde coi motivi (fn_check_*), vuoto se
    --   si puo'.
    --
    -- ⚠️ SECURITY DEFINER: i documenti hanno la row level
    --   security, e una storia fuori dal perimetro di chi
    --   chiede direbbe «nessun documento» proprio nel caso da
    --   fermare. Risponde i soli conteggi per famiglia.
    -- =========================================================
    IF p_billing_account_id IS NULL THEN
        RETURN v_motivi;
    END IF;

    IF NOT anagrafiche.fn_ba_ha_storia_emittente(p_billing_account_id) THEN
        RETURN v_motivi;
    END IF;

    SELECT ba.codice INTO v_codice_ba
      FROM anagrafiche.billing_account ba
     WHERE ba.id = p_billing_account_id;

    SELECT string_agg(s.famiglia_descrizione || ': ' || s.n_documenti::text,
                      ', ' ORDER BY s.ord),
           sum(s.n_documenti)
      INTO v_elenco, v_totale
      FROM anagrafiche.fn_get_storia_emittente_ba(p_billing_account_id)
           WITH ORDINALITY AS s(famiglia_documento, famiglia_descrizione,
                                n_documenti, ord);

    v_motivi := v_motivi || jsonb_build_object(
        'codice',    'E_BA_RESELLER_CON_STORIA',
        'reason',    'BA_CON_STORIA',
        'reason_key', 'anagrafiche.clienti.reseller_blocco.ba_con_storia',
        'dettaglio', jsonb_build_object(
                         'billing_account_id', p_billing_account_id,
                         'codice',             v_codice_ba,
                         'n_documenti',        COALESCE(v_totale, 0)),
        'valori',    jsonb_build_array(
                         COALESCE(v_codice_ba::text, p_billing_account_id::text),
                         COALESCE(v_elenco, '')));

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_check_ba_reseller_modificabile(p_billing_account_id bigint)
IS 'Check: il reseller del billing account si puo'' ancora cambiare? Si'', finche'' il billing account non ha documenti (la stessa storia del cambio d''azienda, anagrafiche.fn_ba_ha_storia_emittente: ogni documento di vendita col billing account, in qualunque stato, anche in bozza). Risponde coi motivi: vuoto se si puo'', altrimenti E_BA_RESELLER_CON_STORIA (reason BA_CON_STORIA, reason_key anagrafiche.clienti.reseller_blocco.ba_con_storia): nel dettaglio il codice del billing account e il numero dei documenti, nei valori l''elenco dei documenti per famiglia (anagrafiche.fn_get_storia_emittente_ba). Non solleva. La chiama il guard anagrafiche.trgfn_billing_account_guard_reseller_storia; la capability del pulsante la legge uguale. SECURITY DEFINER, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
