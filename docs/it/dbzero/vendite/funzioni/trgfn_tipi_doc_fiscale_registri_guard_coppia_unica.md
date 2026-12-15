# ⚙️ Funzione `trgfn_tipi_doc_fiscale_registri_guard_coppia_unica`

```sql
CREATE FUNCTION trgfn_tipi_doc_fiscale_registri_guard_coppia_unica()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_tipi_doc_fiscale_registri_guard_coppia_unica()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_emittente  vendite.registri_fatturazione.emittente_soggetto_ruolo_id%TYPE;
    v_utility    vendite.registri_fatturazione.utility_id%TYPE;
    v_occupante  vendite.registri_fatturazione.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Un collegamento (tipo, natura) → registro non puo'
    --   affiancare un altro registro dello stesso emittente e
    --   della stessa utility sulla stessa coppia.
    --
    -- Regole:
    --   - uscita sul no-op: un UPDATE che non cambia tipo,
    --     natura ne' registro non e' un collegamento nuovo;
    --   - il registro si legge FOR SHARE: se qualcuno ne sta
    --     cambiando emittente o utility lo si aspetta, e si giudica
    --     sui valori nuovi. FOR KEY SHARE non basta: le due colonne
    --     non stanno in un indice unico intero, e cambiarle non lo
    --     ferma;
    --   - lucchetto per emittente, lo stesso del guard sul
    --     registro, prima di cercare l'occupante;
    --   - sull'UPDATE la riga stessa non conta: la tabella la
    --     mostra ancora com'era (OLD), sul registro di partenza.
    -- =========================================================
    IF TG_OP = 'UPDATE'
       AND NEW.tipo_doc_fiscale_id = OLD.tipo_doc_fiscale_id
       AND NEW.natura_doc_id       = OLD.natura_doc_id
       AND NEW.registro_id         = OLD.registro_id THEN
        RETURN NEW;
    END IF;

    SELECT r.emittente_soggetto_ruolo_id, r.utility_id
      INTO v_emittente, v_utility
      FROM vendite.registri_fatturazione r
     WHERE r.id = NEW.registro_id
       FOR SHARE;

    -- Registro inesistente: lo ferma la FK, non questo guard.
    IF NOT FOUND THEN
        RETURN NEW;
    END IF;

    PERFORM pg_advisory_xact_lock(
        vendite.fn_chiave_lucchetto_coppia_registro(v_emittente));

    v_occupante := vendite.fn_registro_che_copre_coppia(
        NEW.tipo_doc_fiscale_id, NEW.natura_doc_id,
        v_emittente, v_utility, NEW.registro_id,
        CASE WHEN TG_OP = 'UPDATE' THEN OLD.id END);

    IF v_occupante IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.trgfn_tipi_doc_fiscale_registri_guard_coppia_unica',
            'E_REGISTRO_COPPIA_GIA_COPERTA',
            jsonb_build_object(
                'campo', 'registro_id',
                'tipo_doc_fiscale_id', NEW.tipo_doc_fiscale_id,
                'natura_doc_id', NEW.natura_doc_id,
                'registro_id', NEW.registro_id,
                'registro_occupante_id', v_occupante,
                'emittente_soggetto_ruolo_id', v_emittente,
                'utility_id', v_utility),
            NULL::uuid,
            (SELECT n.descrizione FROM config.nature_doc_fiscale n WHERE n.id = NEW.natura_doc_id),
            (SELECT t.descrizione FROM config.tipi_doc_fiscale t WHERE t.id = NEW.tipo_doc_fiscale_id),
            (SELECT r.codice FROM vendite.registri_fatturazione r WHERE r.id = v_occupante));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_tipi_doc_fiscale_registri_guard_coppia_unica()
IS 'Guard BEFORE INSERT OR UPDATE OF tipo_doc_fiscale_id, natura_doc_id, registro_id su
vendite.tipi_doc_fiscale_registri: rifiuta un collegamento che affianca, sulla stessa coppia (tipo documento,
natura), un altro registro dello stesso emittente e della stessa utility (E_REGISTRO_COPPIA_GIA_COPERTA, campo
registro_id): fra due registri cosi'' vendite.fn_lookup_registro_id sceglierebbe il primo per id. Chi occupa la
coppia lo dice vendite.fn_registro_che_copre_coppia; sull''UPDATE le passa OLD.id, perche'' la riga che si sposta
non conta come occupante. Legge il registro FOR SHARE, cosi'' un cambio di emittente o utility in corso si
aspetta e si giudica sui valori nuovi, poi prende il lucchetto dell''emittente
(vendite.fn_chiave_lucchetto_coppia_registro). Il gemello sul registro e''
vendite.trgfn_registri_fatturazione_guard_coppia_unica. Esce sul no-op.';
```

</div>

---
{% include-markdown "signature-core.md" %}
