{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_clienti_guard_pdp_in_servizio.md" %}
# ⚙️ Funzione `trgfn_clienti_guard_pdp_in_servizio`

```sql
CREATE FUNCTION trgfn_clienti_guard_pdp_in_servizio()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_clienti_guard_pdp_in_servizio()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_gruppo     config.stati_cliente.codice%TYPE;
    v_a          config.stati_cliente.codice_interno%TYPE;
    v_da         config.stati_cliente.codice_interno%TYPE;
BEGIN
    IF NEW.pdp_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT sc.codice, sc.codice_interno
      INTO v_gruppo, v_a
      FROM config.stati_cliente sc
     WHERE sc.id = NEW.stato_cliente_id;

    IF TG_OP = 'UPDATE' THEN
        SELECT sc.codice_interno
          INTO v_da
          FROM config.stati_cliente sc
         WHERE sc.id = OLD.stato_cliente_id;
    END IF;

    -- Nasce, o cambia PDP, in uno stato che occupa da oggi in poi.
    IF (TG_OP = 'INSERT' OR NEW.pdp_id IS DISTINCT FROM OLD.pdp_id)
       AND v_gruppo IS DISTINCT FROM 'CH'
       AND v_gruppo IS DISTINCT FROM 'AN' THEN
        PERFORM anagrafiche.fn_guard_pdp_in_servizio(NEW.pdp_id, 'istanza_utility_id');
    -- Si attiva o si riattiva.
    ELSIF TG_OP = 'UPDATE'
       AND v_a = 'AT'
       AND v_da IS DISTINCT FROM 'AT'
       AND v_da IS DISTINCT FROM 'RS' THEN
        PERFORM anagrafiche.fn_guard_pdp_in_servizio(NEW.pdp_id, 'stato_cliente_id');
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_clienti_guard_pdp_in_servizio()
IS 'BEFORE INSERT OR UPDATE su anagrafiche.clienti: un cliente non nasce, non passa a un altro
PDP e non si attiva o riattiva (verso AT da uno stato diverso da AT e RS) su un punto di prelievo
staccato o dismesso (anagrafiche.fn_guard_pdp_in_servizio, E_PDP_FUORI_SERVIZIO). Chi nasce
chiuso o annullato passa: non occupa da oggi in poi. Il cliente che c''e'' gia'' resta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
