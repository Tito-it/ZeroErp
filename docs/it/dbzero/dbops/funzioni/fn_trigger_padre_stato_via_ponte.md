# ⚙️ Funzione `fn_trigger_padre_stato_via_ponte`

```sql
CREATE FUNCTION fn_trigger_padre_stato_via_ponte(p_tabella oid, p_trigger name, p_valore text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_trigger_padre_stato_via_ponte(p_tabella oid, p_trigger name, p_valore text)
 RETURNS TABLE(configurato boolean, trovato boolean, padre_ref text, valore jsonb, dettaglio text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi          CONSTANT dbops.error_log.function_name%TYPE := 'dbops.fn_trigger_padre_stato_via_ponte';
    v_funzione     pg_catalog.pg_proc.proname%TYPE;
    v_schema_fn    pg_catalog.pg_namespace.nspname%TYPE;
    v_tgargs       pg_catalog.pg_trigger.tgargs%TYPE;
    v_proprietario pg_catalog.pg_class.relowner%TYPE;
    v_g            record;  -- riga di dbops.fn_trigger_ponte_argomenti
    v_ponte        pg_catalog.pg_class.oid%TYPE;
    v_padre        pg_catalog.pg_class.oid%TYPE;
    v_chiave_num   pg_catalog.pg_attribute.attnum%TYPE;
    -- il tipo della chiave del ponte, stampato per il cast: testo
    v_tipo_chiave  text;
    -- gli stessi tipi delle colonne del risultato: tabelle e colonne le nomina il montaggio
    v_trovato      boolean;
    v_padre_ref    text;
    v_valore       jsonb;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Lo stato di ritiro del padre che il PONTE nomina, e se la
    --   riga del ponte esiste, letti fuori dalla row security.
    --
    -- Uso (dalla funzione trigger):
    --   SELECT * FROM dbops.fn_trigger_padre_stato_via_ponte(TG_RELID, TG_NAME, v_fk);
    -- =========================================================

    SELECT p.proname, n.nspname, t.tgargs, c.relowner
      INTO v_funzione, v_schema_fn, v_tgargs, v_proprietario
      FROM pg_catalog.pg_trigger t
      JOIN pg_catalog.pg_proc p      ON p.oid = t.tgfoid
      JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      JOIN pg_catalog.pg_class c     ON c.oid = t.tgrelid
     WHERE t.tgrelid = p_tabella
       AND t.tgname  = p_trigger;

    IF v_funzione IS NULL
       OR v_schema_fn <> 'dbops'
       OR v_funzione <> 'trgfn_child_requires_non_obsolete_via_ponte' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('campo', 'p_trigger',
                               'tabella', p_tabella::text, 'trigger', p_trigger),
            NULL::uuid,
            v_chi, format('%s su %s non e'' un guard del ritiro a due passi', p_trigger, p_tabella));
    END IF;

    -- Gli argomenti li ha scritti chi possiede la tabella: solo cosi'
    -- si possono eseguire con gli occhi del proprietario.
    IF NOT pg_catalog.pg_has_role(current_user, v_proprietario, 'USAGE') THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('campo', 'p_tabella', 'tabella', p_tabella::text,
                               'proprietario', pg_catalog.pg_get_userbyid(v_proprietario)),
            NULL::uuid,
            v_chi, format('la tabella %s non e'' del proprietario del database', p_tabella));
    END IF;

    SELECT * INTO v_g
      FROM dbops.fn_trigger_ponte_argomenti(dbops.fn_trigger_argomenti(v_tgargs));

    IF NOT v_g.valido THEN
        RETURN QUERY SELECT false, NULL::boolean, NULL::text, NULL::jsonb, v_g.dettaglio;
        RETURN;
    END IF;

    SELECT c.oid INTO v_ponte
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE n.nspname = v_g.ponte_schema AND c.relname = v_g.ponte_tabella
       AND c.relkind IN ('r', 'p');

    SELECT c.oid INTO v_padre
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE n.nspname = v_g.padre_schema AND c.relname = v_g.padre_tabella
       AND c.relkind IN ('r', 'p');

    IF v_ponte IS NULL OR v_padre IS NULL THEN
        RETURN QUERY SELECT false, NULL::boolean, NULL::text, NULL::jsonb,
            format('la tabella %s non esiste',
                   CASE WHEN v_ponte IS NULL
                        THEN v_g.ponte_schema || '.' || v_g.ponte_tabella
                        ELSE v_g.padre_schema || '.' || v_g.padre_tabella END);
        RETURN;
    END IF;

    -- Dentro una DEFINER risponde per il proprietario: vero solo se
    -- la lettura sarebbe filtrata anche per lui.
    IF pg_catalog.row_security_active(v_ponte) OR pg_catalog.row_security_active(v_padre) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('campo', 'p_trigger', 'tabella', p_tabella::text,
                               'trigger', p_trigger,
                               'ponte', v_ponte::regclass::text, 'padre', v_padre::regclass::text),
            NULL::uuid,
            v_chi, format('il ponte %s o il padre %s sono sotto row security anche per il proprietario: la lettura sarebbe parziale',
                          v_ponte::regclass, v_padre::regclass));
    END IF;

    SELECT a.attnum, a.atttypid::regtype::text
      INTO v_chiave_num, v_tipo_chiave
      FROM pg_catalog.pg_attribute a
     WHERE a.attrelid = v_ponte AND a.attname = v_g.ponte_chiave
       AND a.attnum > 0 AND NOT a.attisdropped;

    IF v_tipo_chiave IS NULL
       OR NOT EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                       WHERE a.attrelid = v_ponte AND a.attname = v_g.ponte_fk_col
                         AND a.attnum > 0 AND NOT a.attisdropped)
       OR NOT EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                       WHERE a.attrelid = v_padre AND a.attname = v_g.ref_col
                         AND a.attnum > 0 AND NOT a.attisdropped)
       OR NOT EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                       WHERE a.attrelid = v_padre AND a.attname = v_g.stato_col
                         AND a.attnum > 0 AND NOT a.attisdropped) THEN
        RETURN QUERY SELECT false, NULL::boolean, NULL::text, NULL::jsonb,
            format('il montaggio nomina una colonna che non esiste (%s.%s.%s, %s, %s.%s.%s, %s)',
                   v_g.ponte_schema, v_g.ponte_tabella, v_g.ponte_chiave, v_g.ponte_fk_col,
                   v_g.padre_schema, v_g.padre_tabella, v_g.ref_col, v_g.stato_col);
        RETURN;
    END IF;

    -- Una chiave del ponte che non e' unica darebbe un padre a caso.
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_index i
                    WHERE i.indrelid = v_ponte
                      AND i.indisunique
                      AND i.indpred IS NULL
                      AND i.indnatts = 1
                      AND i.indkey[0] = v_chiave_num) THEN
        RETURN QUERY SELECT false, NULL::boolean, NULL::text, NULL::jsonb,
            format('la chiave del ponte %s.%s.%s non e'' unica',
                   v_g.ponte_schema, v_g.ponte_tabella, v_g.ponte_chiave);
        RETURN;
    END IF;

    -- Zero righe: v_trovato resta NULL. Non FOUND: EXECUTE non lo aggiorna.
    EXECUTE format('SELECT true, p.%I::text, to_jsonb(p.%I)
                      FROM %I.%I b
                      LEFT JOIN %I.%I p ON p.%I = b.%I
                     WHERE b.%I = ($1)::%s',
                   v_g.ref_col, v_g.stato_col,
                   v_g.ponte_schema, v_g.ponte_tabella,
                   v_g.padre_schema, v_g.padre_tabella, v_g.ref_col, v_g.ponte_fk_col,
                   v_g.ponte_chiave, v_tipo_chiave)
       INTO v_trovato, v_padre_ref, v_valore
      USING p_valore;

    RETURN QUERY SELECT true, COALESCE(v_trovato, false), v_padre_ref, v_valore, NULL::text;
END
$function$

COMMENT ON FUNCTION dbops.fn_trigger_padre_stato_via_ponte(p_tabella oid, p_trigger name, p_valore text)
IS 'Lo stato di ritiro del padre che il ponte nomina, per un guard del ritiro a due passi (dbops.trgfn_child_requires_non_obsolete_via_ponte), letto fuori dalla row security: configurato, trovato (la riga del ponte esiste), padre_ref (la chiave del padre come la scrive il ponte), valore (jsonb: la colonna di stato che il montaggio dichiara) e dettaglio. Riceve il trigger (tabella e nome) e la chiave del ponte come la scrive la figlia; gli argomenti li legge dal montaggio con dbops.fn_trigger_ponte_argomenti, mai dal chiamante. configurato = false, col motivo in dettaglio, se il montaggio nomina una tabella o una colonna che non esiste o se la chiave del ponte non ha un indice unico su lei sola. Solleva E_DBOPS_CHIAMATA_NON_VALIDA se il trigger non e'' del BB, se la sua tabella non e'' del proprietario di questa funzione, o se ponte o padre sono sotto row security anche per il proprietario. ⚠️ DEFINER del PROPRIETARIO, non di un superuser, come dbops.fn_trigger_padre_stato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
