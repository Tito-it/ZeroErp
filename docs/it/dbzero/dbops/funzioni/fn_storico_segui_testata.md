# ⚙️ Funzione `fn_storico_segui_testata`

```sql
CREATE FUNCTION fn_storico_segui_testata(p_tabella regclass, p_ids text[], p_apri boolean, p_profondita integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_storico_segui_testata(p_tabella regclass, p_ids text[], p_apri boolean, p_profondita integer DEFAULT 0)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
    c_max_profondita CONSTANT integer := 8;
    -- L'istante della versione, lo stesso del trigger che chiama. timestamptz:
    -- il valid_from di shadow diverse, nessuna colonna sola ne e' il riflesso.
    v_ora       CONSTANT timestamptz := CURRENT_TIMESTAMP;
    -- text: va nello user_insert di shadow diverse, nessuna e' la sua sede
    v_operatore text := script.fn_nome_utente_di_sessione();
    -- Nomi di tabella, colonna e tipo dal catalogo: nessuna colonna ne e' il riflesso.
    v_figlia    regclass;
    v_colonna   text;
    v_schema    text;
    v_tab       text;
    v_sto       regclass;
    v_fk_hist   text;
    v_tipo_fk   text;
    v_tipo_id   text;
    -- Gli id delle righe figlie, di madri diverse: testo.
    v_ids       text[];
BEGIN
    IF p_profondita > c_max_profondita OR p_ids IS NULL
       OR pg_catalog.cardinality(p_ids) = 0 THEN
        RETURN;
    END IF;

    FOR v_figlia, v_colonna IN
        SELECT a.figlia, a.colonna FROM dbops.fn_storico_appartenenze() a
         WHERE a.padre = p_tabella
    LOOP
        SELECT n.nspname, c.relname INTO v_schema, v_tab
          FROM pg_catalog.pg_class c
          JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
         WHERE c.oid = v_figlia;
        SELECT pg_catalog.format_type(a.atttypid, a.atttypmod) INTO v_tipo_fk
          FROM pg_catalog.pg_attribute a
         WHERE a.attrelid = v_figlia AND a.attname = v_colonna AND NOT a.attisdropped;
        SELECT pg_catalog.format_type(a.atttypid, a.atttypmod) INTO v_tipo_id
          FROM pg_catalog.pg_attribute a
         WHERE a.attrelid = v_figlia AND a.attname = 'id' AND NOT a.attisdropped;

        EXECUTE pg_catalog.format(
            'SELECT pg_catalog.array_agg(t.id::text) FROM %s t WHERE t.%I = ANY ($1::%s[])',
            v_figlia, v_colonna, v_tipo_fk)
           INTO v_ids USING p_ids;
        CONTINUE WHEN v_ids IS NULL;

        -- La shadow della figlia: senza (provisioning non ancora passato)
        -- non c'e' niente da scrivere, ma le nipoti si seguono lo stesso.
        v_sto := pg_catalog.to_regclass(pg_catalog.format('storico.%I', v_tab));
        IF v_sto IS NOT NULL THEN
            v_fk_hist := dbops.fn_get_override_col(v_schema, v_tab, 'STORICO_FK', v_tab || '_id');
            EXECUTE pg_catalog.format(
                'UPDATE %s s SET valid_to = $1
                  WHERE s.%I = ANY ($2::%s[]) AND s.valid_to IS NULL AND s.origine_schema = $3',
                v_sto, v_fk_hist, v_tipo_id)
              USING v_ora, v_ids, v_schema;
            IF p_apri THEN
                EXECUTE pg_catalog.format(
                    'INSERT INTO %s (%I, valid_from, data_insert, user_insert, ruolo_sessione,
                                     snapshot, tipo_operazione, origine_schema, scope_emittente_fiscale_id)
                     SELECT t.id, $1, pg_catalog.now(), $2, session_user, pg_catalog.to_jsonb(t), 1, $3,
                            dbops.fn_storico_risolvi_scope($3, $4, pg_catalog.to_jsonb(t))
                       FROM %s t WHERE t.id = ANY ($5::%s[])',
                    v_sto, v_fk_hist, v_figlia, v_tipo_id)
                  USING v_ora, v_operatore, v_schema, v_tab, v_ids;
            END IF;
        END IF;

        PERFORM dbops.fn_storico_segui_testata(v_figlia, v_ids, p_apri, p_profondita + 1);
    END LOOP;
END;
$function$

COMMENT ON FUNCTION dbops.fn_storico_segui_testata(p_tabella regclass, p_ids text[], p_apri boolean, p_profondita integer)
IS 'Le righe di un documento seguono la testata nello storico (classe E). Per le righe di p_tabella con id in p_ids, a ogni livello delle appartenenze di dbops.fn_storico_appartenenze: chiude la versione aperta e, con p_apri, ne apre una nuova (tipo_operazione 1, valida da adesso) con la riga com''è. Con p_apri = false le lascia senza versione aperta: il documento è tornato in bozza, e i cambi delle righe in bozza non si scrivono. Ogni versione porta origine_schema e lo scope risolto da dbops.fn_storico_risolvi_scope, come quelle del trigger. Una figlia senza shadow non si scrive, e le sue figlie si seguono lo stesso. La chiama script.trgfn_storico_generic quando la testata entra o esce dall''emissione, come proprietario: un altro ruolo non scrive le shadow.';
```

</div>

---
{% include-markdown "signature-core.md" %}
