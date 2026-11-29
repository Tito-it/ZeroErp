{% include-markdown "it/dbzero/dbops/manual/trgfn_child_requires_non_obsolete_via_ponte.md" %}
# ⚙️ Funzione `trgfn_child_requires_non_obsolete_via_ponte`

```sql
CREATE FUNCTION trgfn_child_requires_non_obsolete_via_ponte()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.trgfn_child_requires_non_obsolete_via_ponte()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_g            record;  -- riga di dbops.fn_trigger_ponte_argomenti
    v_p            record;  -- riga di dbops.fn_trigger_padre_stato_via_ponte
    -- jsonb: la riga NEW intera, letta per nome di colonna (la colonna la nomina il montaggio)
    v_nuova        jsonb;
    -- la chiave del ponte come la scrive la figlia: la nomina il montaggio, testo
    v_ponte_id     text;
    -- la colonna di stato la nomina il montaggio: il tipo e' quello di script.fn_e_obsoleto
    v_obsoleto_dal date;
BEGIN
    -- =========================================================
    -- Scopo: una riga nuova, o una riga che cambia ponte, non nasce
    --   se il padre che il ponte nomina e' ritirato alla data
    --   operativa (script.fn_e_obsoleto). Il padre lo legge
    --   dbops.fn_trigger_padre_stato_via_ponte, fuori dalla row
    --   security. Argomenti: dbops.fn_trigger_ponte_argomenti.
    -- =========================================================
    SELECT * INTO v_g FROM dbops.fn_trigger_ponte_argomenti(TG_ARGV);

    v_nuova := to_jsonb(NEW);

    IF NOT v_g.valido OR NOT jsonb_exists(v_nuova, v_g.fk_col) THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'trigger', TG_NAME,
                'table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'tg_argv', to_jsonb(TG_ARGV)
            ),
            NULL::uuid,
            format('%s su %s.%s: %s', TG_NAME, TG_TABLE_SCHEMA, TG_TABLE_NAME,
                   COALESCE(v_g.dettaglio, format('la tabella non ha la colonna %s', v_g.fk_col)))
        );
    END IF;

    v_ponte_id := v_nuova ->> v_g.fk_col;
    IF v_ponte_id IS NULL THEN
        RETURN NEW;
    END IF;

    -- Su UPDATE conta solo il cambio di ponte: le righe esistenti
    -- avanzano (stato, date) anche sul padre ritirato.
    IF TG_OP = 'UPDATE'
       AND (to_jsonb(OLD) ->> v_g.fk_col) IS NOT DISTINCT FROM v_ponte_id THEN
        RETURN NEW;
    END IF;

    SELECT * INTO v_p
      FROM dbops.fn_trigger_padre_stato_via_ponte(TG_RELID, TG_NAME, v_ponte_id);

    IF NOT v_p.configurato THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'trigger',      TG_NAME,
                'table',        TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'parent_table', v_g.padre_schema || '.' || v_g.padre_tabella,
                'tg_argv',      to_jsonb(TG_ARGV)
            ),
            NULL::uuid,
            format('%s su %s.%s: %s', TG_NAME, TG_TABLE_SCHEMA, TG_TABLE_NAME, v_p.dettaglio)
        );
    END IF;

    -- ponte assente, o senza padre: lo dicono la FK e il suo messaggio
    IF NOT v_p.trovato OR v_p.padre_ref IS NULL THEN
        RETURN NEW;
    END IF;

    v_obsoleto_dal := (v_p.valore #>> '{}')::date;

    IF script.fn_e_obsoleto(v_obsoleto_dal) THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
            jsonb_build_object(
                'parent_table',  v_g.padre_schema || '.' || v_g.padre_tabella,
                'ref_col',       v_g.ref_col,
                'ref_val',       v_p.padre_ref,
                'obsoleto_dal',  v_obsoleto_dal,
                'ponte_tabella', v_g.ponte_schema || '.' || v_g.ponte_tabella,
                'ponte_id',      v_ponte_id,
                'campo',         v_g.fk_col
            ) || jsonb_strip_nulls(jsonb_build_object(
                'bersaglio', script.fn_bersaglio_di_riga(v_g.padre_schema, v_g.padre_tabella,
                                                         v_g.ref_col, v_p.padre_ref))),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]
        );
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION dbops.trgfn_child_requires_non_obsolete_via_ponte()
IS 'Guard del ritiro a due passi (OBSOLETO, sulla figlia): una riga nuova, o una riga che cambia la colonna del ponte, non nasce se il padre che il ponte nomina e'' ritirato alla data operativa (script.fn_e_obsoleto) -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA, col bersaglio sul padre; contesto parent_table, ref_col, ref_val, obsoleto_dal, ponte_tabella, ponte_id, campo. Le righe che esistono avanzano: conta solo la nascita e il cambio del ponte. Ponte assente o senza padre: passa. Argomenti dal CREATE TRIGGER, nella grammatica di dbops.fn_trigger_ponte_argomenti (fk_col, ponte_schema, ponte_tabella, ponte_chiave, ponte_fk_col, padre_schema, padre_tabella, ref_col, stato_col); montaggio sbagliato -> E_TRIGGER_ARGOMENTI_INVALIDI. Il padre lo legge dbops.fn_trigger_padre_stato_via_ponte, fuori dalla row security. Montato su pagamenti.sepa_mandati e pagamenti.enti_incasso (il conto dietro il legame del ruolo) e su anagrafiche.clienti (l''azienda dietro il billing account). Si monta AFTER INSERT OR UPDATE OF <fk_col>.';
```

</div>

---
{% include-markdown "signature-core.md" %}
