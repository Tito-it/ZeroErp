{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_pdp_set_default_stato.md" %}
# ⚙️ Funzione `trgfn_pdp_set_default_stato`

```sql
CREATE FUNCTION trgfn_pdp_set_default_stato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_pdp_set_default_stato()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_stato_ese_id config.stati_pdp.id%TYPE;
BEGIN
    -- Lo stato di nascita, se chi scrive non lo dice: ESE.
    -- Uno stato esplicito (DTEC, DISM) passa com'e'.
    IF NEW.stato_pdp_id IS NOT NULL THEN
        RETURN NEW;
    END IF;

    SELECT sp.id
      INTO v_stato_ese_id
      FROM config.stati_pdp sp
     WHERE sp.codice_interno = 'ESE';

    IF v_stato_ese_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.trgfn_pdp_set_default_stato',
            'E_CODICE',
            jsonb_build_object('codice_interno', 'ESE',
                               'tabella',        'config.stati_pdp'),
            NULL::uuid,
            'ESE', 'config.stati_pdp');
    END IF;

    NEW.stato_pdp_id := v_stato_ese_id;
    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_pdp_set_default_stato()
IS 'BEFORE INSERT su anagrafiche.pdp: senza stato il punto di prelievo nasce in ESE (in
esercizio); uno stato esplicito passa com''e''. Senza la riga ESE in config.stati_pdp risponde
E_CODICE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
