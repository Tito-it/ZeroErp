{% include-markdown "it/dbzero/script/manual/fn_note_riga_testata.md" %}
# ⚙️ Funzione `fn_note_riga_testata`

```sql
CREATE FUNCTION fn_note_riga_testata(p_tabella oid, p_trigger name, p_riga_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_note_riga_testata(p_tabella oid, p_trigger name, p_riga_id bigint)
 RETURNS TABLE(configurato boolean, testata_id bigint, dettaglio text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi     CONSTANT dbops.error_log.function_name%TYPE := 'script.fn_note_riga_testata';
    v_m       record;    -- riga di dbops.fn_trigger_lettura_ammessa
    v_args    text[];    -- gli argomenti del montaggio: nessuna colonna
    v_righe   regclass;  -- la tabella delle righe del montaggio: nessuna colonna
    v_testata bigint;    -- la FK della riga verso la testata, in nove tabelle diverse
BEGIN
    -- =========================================================
    -- Scopo:
    --   La testata di una riga a cui si ancora una nota, letta fuori
    --   dalla row security: il validatore delle note decide «la riga e'
    --   di questa testata» su una riga che chi scrive puo' non vedere.
    -- Uso (dalla funzione trigger):
    --   SELECT * FROM script.fn_note_riga_testata(TG_RELID, TG_NAME, NEW.target_riga_id);
    -- La tabella delle righe e la sua FK si leggono dal montaggio, mai
    --   dal chiamante. configurato = false (con dettaglio) se il
    --   montaggio nomina una tabella o una colonna che non c'e'.
    -- =========================================================
    SELECT * INTO v_m
      FROM dbops.fn_trigger_lettura_ammessa(
               v_chi, p_tabella, p_trigger,
               ARRAY['script.trgfn_note_validate_generic'],
               'un validatore delle note');

    v_args  := dbops.fn_trigger_argomenti(v_m.tgargs);
    v_righe := to_regclass(v_args[1]);

    IF v_righe IS NULL THEN
        RETURN QUERY SELECT false, NULL::bigint,
            format('la tabella delle righe %s non esiste', COALESCE(v_args[1], 'NULL'));
        RETURN;
    END IF;

    IF NOT EXISTS (SELECT 1
                     FROM pg_catalog.pg_attribute a
                    WHERE a.attrelid = v_righe
                      AND a.attname  = v_args[2]
                      AND a.attnum   > 0
                      AND NOT a.attisdropped) THEN
        RETURN QUERY SELECT false, NULL::bigint,
            format('la colonna %s non esiste su %s', COALESCE(v_args[2], 'NULL'), v_righe);
        RETURN;
    END IF;

    EXECUTE format('SELECT %I FROM %s WHERE id = $1', v_args[2], v_righe)
       INTO v_testata
      USING p_riga_id;

    RETURN QUERY SELECT true, v_testata, NULL::text;
END
$function$

COMMENT ON FUNCTION script.fn_note_riga_testata(p_tabella oid, p_trigger name, p_riga_id bigint)
IS 'La testata di una riga a cui si ancora una nota, letta fuori dalla row security: configurato, testata_id (NULL se la riga non esiste) e dettaglio. Riceve il trigger (tabella e nome) e l''id della riga; la tabella delle righe e la sua colonna verso la testata le legge dal montaggio di script.trgfn_note_validate_generic, mai dal chiamante. configurato = false, col motivo in dettaglio, se il montaggio nomina una tabella o una colonna che non esiste: il codice lo sceglie il trigger. Solleva E_DBOPS_CHIAMATA_NON_VALIDA se il trigger non è un validatore delle note o se la sua tabella non è del proprietario di questa funzione (dbops.fn_trigger_lettura_ammessa). Fuori dalla row security perché la testata di una riga non dipende da chi guarda: letta da chi scrive, una riga che non vede sembrerebbe di un''altra testata. DEFINER del proprietario delle tabelle, che ha la row security abilitata e non forzata. La chiama script.trgfn_note_validate_generic.';
```

</div>

---
{% include-markdown "signature-core.md" %}
