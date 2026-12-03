# ⚙️ Funzione `fn_padre_trovato`

```sql
CREATE FUNCTION fn_padre_trovato(p_chi text, p_padre oid, p_ref_col name, p_valore text, p_stato_col name)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_padre_trovato(p_chi text, p_padre oid, p_ref_col name, p_valore text, p_stato_col name)
 RETURNS TABLE(configurato boolean, trovato boolean, valore jsonb, dettaglio text)
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_schema    pg_catalog.pg_namespace.nspname%TYPE;
    v_tabella   pg_catalog.pg_class.relname%TYPE;
    -- il tipo della colonna referenziata, stampato per il cast: testo
    v_tipo_ref  text;
    -- esiti della lettura dinamica: nessuna colonna ne e' il riflesso
    v_trovato   boolean;
    v_valore    jsonb;
BEGIN
    -- =========================================================
    -- Scopo:
    --   La riga padre con quella chiave esiste? Con p_stato_col,
    --   anche il valore della colonna di stato (attivo,
    --   obsoleto_dal). Con gli occhi di chi esegue.
    --
    -- configurato = false (con dettaglio): la tabella, la colonna
    --   referenziata o quella di stato non esistono.
    -- Solleva E_DBOPS_CHIAMATA_NON_VALIDA (a nome di p_chi) se il
    --   padre e' sotto row security anche per chi esegue.
    -- =========================================================

    SELECT n.nspname, c.relname
      INTO v_schema, v_tabella
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE c.oid = p_padre
       AND c.relkind IN ('r', 'p');

    IF v_tabella IS NULL THEN
        RETURN QUERY SELECT false, NULL::boolean, NULL::jsonb,
            format('la tabella padre %s non esiste', p_padre);
        RETURN;
    END IF;

    -- Dentro una DEFINER risponde per il proprietario: vero solo se
    -- la lettura sarebbe filtrata anche per lui.
    IF pg_catalog.row_security_active(p_padre) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('campo', 'p_padre',
                               'padre', v_schema || '.' || v_tabella),
            NULL::uuid,
            p_chi, format('il padre %I.%I e'' sotto row security anche per il proprietario: la lettura sarebbe parziale',
                          v_schema, v_tabella));
    END IF;

    SELECT a.atttypid::regtype::text
      INTO v_tipo_ref
      FROM pg_catalog.pg_attribute a
     WHERE a.attrelid = p_padre
       AND a.attname  = p_ref_col
       AND a.attnum   > 0
       AND NOT a.attisdropped;

    IF v_tipo_ref IS NULL THEN
        RETURN QUERY SELECT false, NULL::boolean, NULL::jsonb,
            format('la colonna referenziata %s.%s.%s non esiste',
                   v_schema, v_tabella, p_ref_col);
        RETURN;
    END IF;

    IF p_stato_col IS NULL THEN
        -- Zero righe: v_trovato resta NULL. Non FOUND: EXECUTE non lo aggiorna.
        EXECUTE format('SELECT true FROM %I.%I WHERE %I = ($1)::%s LIMIT 1',
                       v_schema, v_tabella, p_ref_col, v_tipo_ref)
           INTO v_trovato
          USING p_valore;
    ELSE
        IF NOT EXISTS (SELECT 1
                         FROM pg_catalog.pg_attribute a
                        WHERE a.attrelid = p_padre
                          AND a.attname  = p_stato_col
                          AND a.attnum   > 0
                          AND NOT a.attisdropped) THEN
            RETURN QUERY SELECT false, NULL::boolean, NULL::jsonb,
                format('la colonna di stato %s.%s.%s non esiste',
                       v_schema, v_tabella, p_stato_col);
            RETURN;
        END IF;

        EXECUTE format('SELECT true, to_jsonb(%I) FROM %I.%I WHERE %I = ($1)::%s',
                       p_stato_col, v_schema, v_tabella, p_ref_col, v_tipo_ref)
           INTO v_trovato, v_valore
          USING p_valore;
    END IF;

    RETURN QUERY SELECT true, COALESCE(v_trovato, false), v_valore, NULL::text;
END
$function$

COMMENT ON FUNCTION dbops.fn_padre_trovato(p_chi text, p_padre oid, p_ref_col name, p_valore text, p_stato_col name)
IS 'Se la riga del padre (p_padre) con p_ref_col = p_valore esiste, e con p_stato_col anche il valore della sua colonna di stato (jsonb; NULL se p_stato_col e'' NULL). Il valore arriva come testo e si converte nel tipo della colonna referenziata. configurato = false, col motivo in dettaglio, se la tabella, la colonna referenziata o quella di stato non esistono: il codice lo sceglie il chiamante. Solleva E_DBOPS_CHIAMATA_NON_VALIDA a nome di p_chi se il padre e'' sotto row security anche per chi esegue, perche'' una lettura parziale direbbe che non esiste una riga che c''e''. VOLATILE: vede le righe gia'' scritte dall''istruzione in corso, come la FK che giudica a fine istruzione. SECURITY INVOKER: risponde con gli occhi di chi la chiama; la chiamano le letture SECURITY DEFINER dei guard (dbops.fn_trigger_padre_stato, dbops.fn_trigger_padri_mancanti), dove chi esegue e'' il proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
