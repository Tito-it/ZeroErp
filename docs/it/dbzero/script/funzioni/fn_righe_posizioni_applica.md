{% include-markdown "it/dbzero/script/manual/fn_righe_posizioni_applica.md" %}
# ⚙️ Funzione `fn_righe_posizioni_applica`

```sql
CREATE FUNCTION fn_righe_posizioni_applica(p_tabella regclass, p_testata_id bigint, p_righe bigint[], p_posizioni integer[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_righe_posizioni_applica(p_tabella regclass, p_testata_id bigint, p_righe bigint[], p_posizioni integer[])
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_chi     CONSTANT dbops.error_log.function_name%TYPE := 'script.fn_righe_posizioni_applica';
    v_fk      pg_catalog.pg_attribute.attname%TYPE;
    v_testata pg_catalog.pg_constraint.confrelid%TYPE;
    v_ref     pg_catalog.pg_attribute.attname%TYPE;
    v_porta   text;     -- nudo: '<oid tabella>:<id testata>', la chiave della porta
    v_n       integer;  -- nudo: un conteggio di righe
BEGIN
    -- =========================================================
    -- Scopo:
    --   Scrive le posizioni nuove (riga_nr) di righe di un
    --   documento: p_righe[i] va a p_posizioni[i]. Restituisce
    --   quante righe ha scritto.
    --
    -- Uso (da una SECURITY DEFINER del proprietario):
    --   PERFORM script.fn_righe_posizioni_applica(
    --       'vendite.ordini_righe', <ordine_id>, ARRAY[…], ARRAY[…]);
    --
    -- Solleva E_DBOPS_CHIAMATA_NON_VALIDA se gli elenchi non
    --   sono due elenchi della stessa lunghezza, senza vuoti ne'
    --   doppioni, con posizioni da 1; se la tabella non porta il
    --   guard della posizione; se una riga non e' del documento.
    --   L'indice univoco (testata, riga_nr) ferma una posizione
    --   finale gia' presa; il guard della posizione ferma chi
    --   non e' il proprietario.
    -- =========================================================
    IF p_tabella IS NULL OR p_testata_id IS NULL OR p_testata_id <= 0
       OR p_righe IS NULL OR p_posizioni IS NULL
       OR cardinality(p_righe) <> cardinality(p_posizioni)
       OR array_position(p_righe, NULL) IS NOT NULL
       OR array_position(p_posizioni, NULL) IS NOT NULL
       OR EXISTS (SELECT 1 FROM unnest(p_posizioni) AS x WHERE x < 1)
       OR (SELECT count(DISTINCT x) FROM unnest(p_righe) AS x) <> cardinality(p_righe)
       OR (SELECT count(DISTINCT x) FROM unnest(p_posizioni) AS x) <> cardinality(p_posizioni) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tabella',    p_tabella::text,
                               'testata_id', p_testata_id,
                               'righe',      to_jsonb(p_righe),
                               'posizioni',  to_jsonb(p_posizioni)),
            NULL::uuid,
            v_chi, 'righe e posizioni sono due elenchi della stessa lunghezza, senza vuoti ne'' doppioni, con posizioni da 1');
    END IF;

    IF cardinality(p_righe) = 0 THEN
        RETURN 0;
    END IF;

    -- La colonna FK verso la testata, dal montaggio del guard.
    SELECT (dbops.fn_trigger_argomenti(t.tgargs))[1]
      INTO v_fk
      FROM pg_catalog.pg_trigger t
     WHERE t.tgrelid = p_tabella
       AND t.tgfoid  = 'script.trgfn_righe_guard_posizione'::regproc
       AND NOT t.tgisinternal;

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
            jsonb_build_object('campo', 'p_tabella', 'tabella', p_tabella::text,
                               'colonna', v_fk),
            NULL::uuid,
            v_chi, format('%s non porta il guard della posizione (script.trgfn_righe_guard_posizione) su una FK verso la testata',
                          p_tabella));
    END IF;

    -- Il lucchetto della testata: chi inserisce e chi sposta
    -- sullo stesso documento si mettono in fila.
    EXECUTE format('SELECT 1 FROM %s WHERE %I = $1 FOR NO KEY UPDATE',
                   v_testata::regclass, v_ref)
      USING p_testata_id;

    v_porta := p_tabella::oid::text || ':' || p_testata_id::text;
    PERFORM pg_catalog.set_config('zeroerp.righe_posizione', v_porta, true);

    BEGIN
        -- Prima passata: in negativo, fuori dalla strada delle
        -- posizioni finali.
        EXECUTE format(
            'UPDATE %s r SET riga_nr = -u.k::integer
               FROM unnest($2::bigint[]) WITH ORDINALITY AS u(id, k)
              WHERE r.id = u.id AND r.%I = $1',
            p_tabella, v_fk)
          USING p_testata_id, p_righe;
        GET DIAGNOSTICS v_n = ROW_COUNT;

        IF v_n <> cardinality(p_righe) THEN
            PERFORM script.fn_log_and_raise_error(
                'database', v_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
                jsonb_build_object('campo', 'p_righe', 'tabella', p_tabella::text,
                                   'testata_id', p_testata_id,
                                   'righe', to_jsonb(p_righe),
                                   'trovate', v_n),
                NULL::uuid,
                v_chi, format('non tutte le righe indicate sono del documento %s di %s',
                              p_testata_id, p_tabella));
        END IF;

        -- Seconda passata: la posizione finale.
        EXECUTE format(
            'UPDATE %s r SET riga_nr = u.pos
               FROM unnest($2::bigint[], $3::integer[]) AS u(id, pos)
              WHERE r.id = u.id AND r.%I = $1',
            p_tabella, v_fk)
          USING p_testata_id, p_righe, p_posizioni;
    EXCEPTION WHEN OTHERS THEN
        PERFORM pg_catalog.set_config('zeroerp.righe_posizione', '', true);
        RAISE;
    END;

    PERFORM pg_catalog.set_config('zeroerp.righe_posizione', '', true);
    RETURN v_n;
END
$function$

COMMENT ON FUNCTION script.fn_righe_posizioni_applica(p_tabella regclass, p_testata_id bigint, p_righe bigint[], p_posizioni integer[])
IS 'Building block: scrive le posizioni nuove (riga_nr) di righe di un documento, p_righe[i] alla posizione p_posizioni[i], e restituisce quante righe ha scritto. La colonna FK verso la testata la legge dal montaggio di script.trgfn_righe_guard_posizione sulla tabella, la testata dalla sua FK; prende il lucchetto della testata (FOR NO KEY UPDATE). Scrive in due passate (prima in negativo, poi la posizione finale), perché l''indice univoco (testata, riga_nr) non è differibile. Accende la porta del guard della posizione (GUC zeroerp.righe_posizione) e la spegne, anche in errore. SECURITY INVOKER: la porta chiede anche il proprietario della tabella, quindi passa solo chiamato da una SECURITY DEFINER del proprietario (vendite.fn_documento_riga_scambia, script.trgfn_righe_rinumera_dopo_cancellazione); dall''app la ferma il guard. Gli altri guard delle righe restano, il lucchetto fuori bozza compreso. Solleva E_DBOPS_CHIAMATA_NON_VALIDA su elenchi sbagliati, su una tabella senza il guard o su una riga che non è del documento; l''indice univoco ferma una posizione finale già presa.';
```

</div>

---
{% include-markdown "signature-core.md" %}
