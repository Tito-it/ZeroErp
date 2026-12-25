{% include-markdown "it/dbzero/vendite/manual/trgfn_ddt_guard_destinatario.md" %}
# ⚙️ Funzione `trgfn_ddt_guard_destinatario`

```sql
CREATE FUNCTION trgfn_ddt_guard_destinatario()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_ddt_guard_destinatario()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_chi dbops.error_log.function_name%TYPE := 'vendite.trgfn_ddt_guard_destinatario';
BEGIN
    -- Scopo: la bolla senza cliente non va al ruolo cliente di un'azienda
    --   che chi scrive non vede (script.fn_ruolo_in_perimetro).
    -- Col billing account il destinatario ne e' la copia: non si giudica.
    IF NEW.billing_account_id IS NOT NULL THEN
        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE'
       AND NEW.destinatario_soggetto_ruolo_id IS NOT DISTINCT FROM OLD.destinatario_soggetto_ruolo_id
       AND NEW.billing_account_id IS NOT DISTINCT FROM OLD.billing_account_id THEN
        RETURN NEW;
    END IF;

    -- Nessuno in sessione, e la row security non filtra: il proprietario.
    IF script.fn_utente_di_sessione(v_chi) IS NULL
       AND NOT row_security_active(TG_RELID) THEN
        RETURN NEW;
    END IF;

    IF NOT script.fn_ruolo_in_perimetro(NEW.destinatario_soggetto_ruolo_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', v_chi, 'E_PADRE_INESISTENTE',
            jsonb_build_object(
                'campo',        'destinatario_soggetto_ruolo_id',
                'parent_table', 'anagrafiche.soggetti_ruoli',
                'child_table',  TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'ref_col',      'id',
                'ref_val',      NEW.destinatario_soggetto_ruolo_id,
                'motivo',       'FUORI_PERIMETRO'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_ddt_guard_destinatario()
IS 'Guard della bolla senza cliente (billing_account_id vuoto): il destinatario non puo'' essere il ruolo cliente di un''azienda che chi scrive non vede (script.fn_ruolo_in_perimetro). Risponde E_PADRE_INESISTENTE sul campo destinatario_soggetto_ruolo_id, come per un id che non esiste. Giudica alla nascita, quando il destinatario cambia e quando il cliente si toglie. Col billing account il destinatario ne e'' la copia, e l''azienda la controlla il guard dell''emittente. Senza nessuno in sessione tace solo dove la row security non filtra.';
```

</div>

---
{% include-markdown "signature-core.md" %}
