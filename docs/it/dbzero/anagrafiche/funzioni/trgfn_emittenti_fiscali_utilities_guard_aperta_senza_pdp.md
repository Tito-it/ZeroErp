{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp.md" %}
# ⚙️ Funzione `trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp`

```sql
CREATE FUNCTION trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_pdp         config.utilities.richiede_pdp%TYPE;
    v_descrizione config.utilities.descrizione%TYPE;
BEGIN
    SELECT u.richiede_pdp, u.descrizione
      INTO v_pdp, v_descrizione
      FROM config.utilities u
     WHERE u.id = NEW.utility_id;

    IF v_pdp THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp',
            'E_UTILITY_PDP_NON_APRIBILE',
            jsonb_build_object('campo', 'aperta_iscrizione',
                               'utility_id', NEW.utility_id,
                               'emittente_soggetto_ruolo_id', NEW.emittente_soggetto_ruolo_id),
            NULL::uuid,
            v_descrizione::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp()
IS 'Guard di anagrafiche.emittenti_fiscali_utilities: un''utility che chiede il PDP (config.utilities.richiede_pdp) non si apre all''iscrizione, perche'' chi si iscrive da se'' non ne ha uno e il suo cliente non potrebbe nascere. E_UTILITY_PDP_NON_APRIBILE, campo aperta_iscrizione, con la descrizione dell''utility. L''altro verso, il PDP chiesto da un''utility gia'' aperta, lo ferma config.trgfn_utilities_guard_pdp_su_aperta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
