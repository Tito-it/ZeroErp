{% include-markdown "it/dbzero/dbops/manual/fn_lucchetto_colonne_origine.md" %}
# ⚙️ Funzione `fn_lucchetto_colonne_origine`

```sql
CREATE FUNCTION fn_lucchetto_colonne_origine(p_tabella regclass, p_id text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_lucchetto_colonne_origine(p_tabella regclass, p_id text)
 RETURNS TABLE(colonna text, origine text, codice_errore text, trigger_nome text)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: le colonne di p_tabella che non si modificano sulla riga
--   p_id, una riga per colonna e per origine. LOCK: un trigger di
--   lock vivo la blocca (dbops.vw_non_editable_fields, codice_interno
--   compreso), col codice d'errore che il trigger solleva e il suo
--   nome, in ordine di trigger. REGOLA: una regola condizionale
--   attiva di dbops.lock_columns_conditional vale per la riga.
--   Ogni condition_expr si valuta con EXECUTE ... USING p_id: il $1
--   e' un parametro, il cast al tipo della chiave lo scrive
--   l'espressione ($1::uuid, $1::bigint).
--   p_id NULL e' una domanda senza riga (sullo stato, su una
--   tabella): una regola condizionale attiva conta come bloccata.
--   Una tabella che non esiste: nessuna riga.
DECLARE
    v_schema  pg_catalog.pg_namespace.nspname%TYPE;
    v_tabella pg_catalog.pg_class.relname%TYPE;
    v_colonna dbops.lock_columns_conditional.column_name%TYPE;
    v_expr    dbops.lock_columns_conditional.condition_expr%TYPE;
    -- L'esito di una condition_expr: calcolato, nessuna colonna.
    v_vale    boolean;
BEGIN
    SELECT n.nspname, c.relname
      INTO v_schema, v_tabella
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE c.oid = p_tabella;

    IF NOT FOUND THEN
        RETURN;
    END IF;

    -- 1. Il lucchetto incondizionato, vivo.
    RETURN QUERY
        SELECT f.column_name, 'LOCK'::text, f.error_code, f.trigger_name
          FROM dbops.vw_non_editable_fields f
         WHERE f.target_schema = v_schema::text
           AND f.target_table  = v_tabella::text
         ORDER BY f.trigger_name, f.column_name;

    -- 2. Le regole condizionali attive, sulla riga.
    FOR v_colonna, v_expr IN
        SELECT l.column_name, l.condition_expr
          FROM dbops.lock_columns_conditional l
         WHERE l.schema_name = v_schema::text
           AND l.table_name  = v_tabella::text
           AND l.enabled IS TRUE
         ORDER BY l.column_name, l.id
    LOOP
        IF p_id IS NULL THEN
            v_vale := true;
        ELSE
            -- Concatenazione diretta: un % nell'espressione
            -- romperebbe format(). $1 e' parametrico (USING).
            EXECUTE 'SELECT (' || v_expr || ')'
               USING p_id
                INTO v_vale;
        END IF;

        IF v_vale IS TRUE THEN
            colonna       := v_colonna;
            origine       := 'REGOLA';
            codice_errore := NULL;
            trigger_nome  := NULL;
            RETURN NEXT;
        END IF;
    END LOOP;
END;
$function$

COMMENT ON FUNCTION dbops.fn_lucchetto_colonne_origine(p_tabella regclass, p_id text)
IS 'Il lucchetto di colonna di una riga, con l''origine: una riga per ogni colonna di p_tabella che non si modifica sulla riga p_id e per ogni motivo che la ferma. origine LOCK: un trigger di lock vivo la blocca (dbops.vw_non_editable_fields, codice_interno compreso); codice_errore e'' il codice che il trigger solleva, trigger_nome il trigger, e le righe LOCK vengono in ordine di trigger, l''ordine in cui scattano. origine REGOLA: una regola condizionale attiva di dbops.lock_columns_conditional vale per la riga (codice_errore e trigger_nome NULL: il rifiuto lo fa il guard della tabella). Ogni condition_expr si valuta con EXECUTE ... USING p_id (il $1 dell''espressione e'' un parametro; il cast al tipo della chiave lo scrive l''espressione, per esempio $1::uuid o $1::bigint). p_id NULL e'' una domanda senza riga: una regola condizionale attiva conta come bloccata, senza valutarla. Una tabella che non esiste non da'' righe. STABLE, SECURITY INVOKER: una condition_expr legge e non scrive. La proietta dbops.fn_lucchetto_colonne (l''array, per il form e le capability dei documenti); la legge per origine script.fn_check_ordine_data_consegna_confermata (il lock vivo ferma il gesto, la regola ferma la riga).';
```

</div>

---
{% include-markdown "signature-core.md" %}
