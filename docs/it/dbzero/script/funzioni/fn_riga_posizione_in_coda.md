{% include-markdown "it/dbzero/script/manual/fn_riga_posizione_in_coda.md" %}
# ⚙️ Funzione `fn_riga_posizione_in_coda`

```sql
CREATE FUNCTION fn_riga_posizione_in_coda(p_tabella oid, p_trigger name, p_testata_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_riga_posizione_in_coda(p_tabella oid, p_trigger name, p_testata_id bigint)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi      CONSTANT dbops.error_log.function_name%TYPE := 'script.fn_riga_posizione_in_coda';
    v_m        record;  -- riga di dbops.fn_trigger_lettura_ammessa
    v_fk       pg_catalog.pg_attribute.attname%TYPE;
    v_testata  pg_catalog.pg_constraint.confrelid%TYPE;
    v_ref      pg_catalog.pg_attribute.attname%TYPE;
    v_prossima integer;  -- nudo: come il risultato
BEGIN
    -- =========================================================
    -- Scopo:
    --   La prossima posizione (riga_nr) del documento a cui la
    --   riga appartiene: MAX + 1, sotto il lucchetto della testata.
    --   La chiama script.trgfn_righe_default_posizione_descrizione.
    --
    -- Uso (dalla funzione trigger):
    --   NEW.riga_nr := script.fn_riga_posizione_in_coda(TG_RELID, TG_NAME, <id testata>);
    --
    -- Solleva E_DBOPS_CHIAMATA_NON_VALIDA se il trigger non e' di
    --   questo building block o la sua tabella non e' del
    --   proprietario (dbops.fn_trigger_lettura_ammessa), se la
    --   colonna del montaggio non e' una FK verso la testata.
    -- Restituisce NULL se righe o testata sono sotto row security
    --   anche per il proprietario (FORCE): la coda sarebbe
    --   parziale, e la riga la giudica la policy.
    -- =========================================================
    SELECT * INTO v_m
      FROM dbops.fn_trigger_lettura_ammessa(
               v_chi, p_tabella, p_trigger,
               ARRAY['script.trgfn_righe_default_posizione_descrizione'],
               'un trigger della posizione di riga');

    v_fk := (dbops.fn_trigger_argomenti(v_m.tgargs))[1];

    -- La testata: la FK di una colonna sola che parte da v_fk.
    SELECT con.confrelid, ra.attname
      INTO v_testata, v_ref
      FROM pg_catalog.pg_constraint con
      JOIN pg_catalog.pg_attribute fa
        ON fa.attrelid = con.conrelid AND fa.attnum = con.conkey[1]
      JOIN pg_catalog.pg_attribute ra
        ON ra.attrelid = con.confrelid AND ra.attnum = con.confkey[1]
     WHERE con.conrelid = p_tabella
       AND con.contype = 'f'
       AND cardinality(con.conkey) = 1
       AND fa.attname = v_fk;

    IF v_testata IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('campo', 'p_trigger',
                               'tabella', p_tabella::regclass::text,
                               'trigger', p_trigger, 'colonna', v_fk),
            NULL::uuid,
            v_chi, format('la colonna %s di %s non e'' una FK verso la testata',
                          COALESCE(v_fk, 'NULL'), p_tabella::regclass));
    END IF;

    -- Dentro una DEFINER risponde per il proprietario: vero solo se
    -- la lettura sarebbe filtrata anche per lui (FORCE). La coda
    -- sarebbe parziale: tace, e parla la policy (il WITH CHECK
    -- viene dopo i BEFORE e prima dei vincoli), poi il NOT NULL e
    -- l'indice univoco (testata, riga_nr).
    IF pg_catalog.row_security_active(p_tabella)
       OR pg_catalog.row_security_active(v_testata) THEN
        RETURN NULL;
    END IF;

    -- Il lucchetto della testata: gli inserimenti sullo stesso
    -- documento si mettono in fila. Testata assente: la FK parlera'.
    EXECUTE format('SELECT 1 FROM %s WHERE %I = $1 FOR NO KEY UPDATE',
                   v_testata::regclass, v_ref)
      USING p_testata_id;

    EXECUTE format('SELECT COALESCE(max(r.riga_nr), 0) + 1 FROM %s r WHERE r.%I = $1',
                   p_tabella::regclass, v_fk)
       INTO v_prossima
      USING p_testata_id;

    RETURN v_prossima;
END
$function$

COMMENT ON FUNCTION script.fn_riga_posizione_in_coda(p_tabella oid, p_trigger name, p_testata_id bigint)
IS 'La prossima posizione (riga_nr = MAX + 1) del documento a cui appartiene una riga, sotto il lucchetto della testata (FOR NO KEY UPDATE: due inserimenti sullo stesso documento si mettono in fila). La chiama script.trgfn_righe_default_posizione_descrizione. Letta con gli occhi del proprietario: sotto la row security di chi scrive il MAX vedrebbe solo le righe del suo perimetro. Riceve il trigger (tabella e nome) e l''id della testata, mai nomi di tabelle o colonne: la colonna FK la legge dal montaggio (dbops.fn_trigger_lettura_ammessa: solo questo building block, solo tabelle del proprietario) e la testata dalla FK. VOLATILE: vede le righe inserite prima nella stessa istruzione. Solleva E_DBOPS_CHIAMATA_NON_VALIDA se il montaggio non e'' del building block o se la colonna non e'' una FK. Se righe o testata sono sotto row security anche per il proprietario (FORCE) la coda sarebbe parziale: restituisce NULL e la riga la giudica la policy, poi il NOT NULL e l''indice univoco (testata, riga_nr). DEFINER del PROPRIETARIO, search_path fissato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
