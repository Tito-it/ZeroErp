{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_guard_cf_coerente.md" %}
# ⚙️ Funzione `trgfn_soggetti_guard_cf_coerente`

```sql
CREATE FUNCTION trgfn_soggetti_guard_cf_coerente()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_guard_cf_coerente()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_iso2    config.stati.codice_iso2%TYPE;
    v_formato config.tipi_soggetto_dettaglio.formato_cf%TYPE;
    v_motivi  jsonb;  -- i motivi della check: nessuna colonna
BEGIN
    IF NEW.codice_fiscale IS NULL THEN
        RETURN NEW;
    END IF;

    -- Solo il codice fiscale italiano di persona (D-P9).
    SELECT st.codice_iso2 INTO v_iso2
      FROM config.stati st
     WHERE st.id = NEW.stato_id;

    SELECT tsd.formato_cf INTO v_formato
      FROM config.tipi_soggetto_dettaglio tsd
     WHERE tsd.id = NEW.tipo_soggetto_dettaglio_id;

    IF v_iso2 IS DISTINCT FROM 'IT' OR v_formato IS DISTINCT FROM 'ALFANUM_16' THEN
        RETURN NEW;
    END IF;

    -- Il SUPER_ADMIN scrive il codice della tessera, anche
    --   incoerente (Q-CF-3).
    IF coalesce(script.fn_is_super_admin(
                    script.fn_utente_di_sessione('anagrafiche.trgfn_soggetti_guard_cf_coerente')),
                false) THEN
        RETURN NEW;
    END IF;

    v_motivi := script.fn_check_codice_fiscale_coerente(
        NEW.codice_fiscale, NEW.cognome, NEW.nome, NEW.data_nascita, NEW.sesso, NEW.comune_id);

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche',
        'anagrafiche.trgfn_soggetti_guard_cf_coerente',
        v_motivi,
        NULL,
        NULL::uuid,
        jsonb_build_object('soggetto_id', NEW.id, 'operazione', TG_OP));

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_guard_cf_coerente()
IS 'Guard di anagrafiche.soggetti: un codice fiscale italiano di persona (stato con ISO2 IT, natura con formato_cf ALFANUM_16) e'' coerente con cognome, nome, data e comune di nascita e sesso; solleva il primo motivo di script.fn_check_codice_fiscale_coerente, col suo campo. Fuori dall''Italia, senza codice fiscale o con un''altra natura: tace. Il SUPER_ADMIN (script.fn_is_super_admin sull''utente di sessione) scrive un codice incoerente, quello vero della tessera; senza utente di sessione il guard giudica. Montaggi: all''INSERT con un codice fiscale; all''UPDATE quando cambiano il codice, cognome, nome, data o comune di nascita, sesso, stato o natura.';
```

</div>

---
{% include-markdown "signature-core.md" %}
