# ⚙️ Funzione `trgfn_utilities_guard_pdp_su_aperta`

```sql
CREATE FUNCTION trgfn_utilities_guard_pdp_su_aperta()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_utilities_guard_pdp_su_aperta()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- integer nudo: un conteggio, non il riflesso di una colonna
    v_aziende integer;
BEGIN
    SELECT count(*)
      INTO v_aziende
      FROM anagrafiche.emittenti_fiscali_utilities efu
     WHERE efu.utility_id = NEW.id
       AND efu.aperta_iscrizione;

    IF v_aziende > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'config',
            'config.trgfn_utilities_guard_pdp_su_aperta',
            'E_UTILITY_APERTA_ISCRIZIONE',
            jsonb_build_object('campo', 'richiede_pdp',
                               'utility_id', NEW.id),
            NULL::uuid,
            NEW.descrizione::text,
            v_aziende::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION config.trgfn_utilities_guard_pdp_su_aperta()
IS 'Guard di config.utilities: un''utility che almeno un''azienda apre all''iscrizione (anagrafiche.emittenti_fiscali_utilities.aperta_iscrizione) non passa a chiedere il PDP, perche'' chi si iscrive da se'' non ne ha uno. E_UTILITY_APERTA_ISCRIZIONE, campo richiede_pdp, con la descrizione dell''utility e il numero delle aziende che la tengono aperta: prima si chiude, poi si chiede il PDP. Il verso gemello e'' anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp.';
```

</div>

---
{% include-markdown "signature-core.md" %}
