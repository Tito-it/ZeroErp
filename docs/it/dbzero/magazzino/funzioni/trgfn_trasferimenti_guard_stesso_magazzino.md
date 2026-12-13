{% include-markdown "it/dbzero/magazzino/manual/trgfn_trasferimenti_guard_stesso_magazzino.md" %}
# ⚙️ Funzione `trgfn_trasferimenti_guard_stesso_magazzino`

```sql
CREATE FUNCTION trgfn_trasferimenti_guard_stesso_magazzino()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.trgfn_trasferimenti_guard_stesso_magazzino()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_usa_ubicazioni magazzino.magazzini.usa_ubicazioni%TYPE;
    v_codice         magazzino.magazzini.codice%TYPE;
BEGIN
    -- Scopo: un trasferimento da un magazzino a se' stesso sposta merce fra due
    --   scaffali; in un magazzino senza ubicazioni non sposterebbe niente e non si
    --   registrerebbe mai.
    IF NEW.magazzino_id_from IS NULL
       OR NEW.magazzino_id_from IS DISTINCT FROM NEW.magazzino_id_to THEN
        RETURN NEW;
    END IF;
    -- Una coppia che non cambia e' gia' stata giudicata.
    IF TG_OP = 'UPDATE'
       AND OLD.magazzino_id_from IS NOT DISTINCT FROM NEW.magazzino_id_from
       AND OLD.magazzino_id_to   IS NOT DISTINCT FROM NEW.magazzino_id_to THEN
        RETURN NEW;
    END IF;

    -- FOR SHARE: la grana non cambia finche' questa transazione non finisce.
    SELECT m.usa_ubicazioni, m.codice
      INTO v_usa_ubicazioni, v_codice
      FROM magazzino.magazzini m
     WHERE m.id = NEW.magazzino_id_from
       FOR SHARE;
    IF NOT FOUND OR v_usa_ubicazioni THEN      -- assente: lo giudica il guard dei padri
        RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'magazzino', 'magazzino.trgfn_trasferimenti_guard_stesso_magazzino',
        'E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI',
        jsonb_build_object('campo',             'magazzino_id_to',
                           'magazzino_id_from', NEW.magazzino_id_from,
                           'magazzino_id_to',   NEW.magazzino_id_to),
        NULL::uuid,
        v_codice::text);
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION magazzino.trgfn_trasferimenti_guard_stesso_magazzino()
IS 'Guard della testata di magazzino.trasferimenti: partenza e arrivo uguali (lo spostamento fra due scaffali dello stesso magazzino) sono ammessi solo se il magazzino usa le ubicazioni; altrimenti E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI, campo magazzino_id_to. Senza ubicazioni la riga non puo'' indicarne (script.fn_check_riga_magazzino) e la registrazione le chiede tutte e due (script.fn_check_documento_interno_registrabile): il documento non si registrerebbe mai. I due magazzini non cambiano dopo la nascita, quindi la regola si giudica alla nascita. Prende FOR SHARE sulla riga del magazzino quando partenza e arrivo coincidono: chi spegne le ubicazioni aspetta, e magazzino.trgfn_magazzini_guard_usa_ubicazioni vede il trasferimento. SECURITY DEFINER: legge il magazzino senza la RLS di chi scrive. Magazzino assente: lo giudica il guard dei padri.';
```

</div>

---
{% include-markdown "signature-core.md" %}
