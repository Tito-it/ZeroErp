# ⚙️ Funzione `fn_storico_emesso`

```sql
CREATE FUNCTION fn_storico_emesso(p_tabella regclass, p_riga jsonb, p_profondita integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_storico_emesso(p_tabella regclass, p_riga jsonb, p_profondita integer DEFAULT 0)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
    -- Tetto contro un ciclo di appartenenze: la catena piu' lunga e' a due
    -- salti (la nipote). Non e' un limite di disegno.
    c_max_profondita CONSTANT integer := 8;
    -- Nomi di colonna e di tabella dal catalogo: nessuna colonna ne e' il riflesso.
    v_col_stato   text;
    v_vocabolario regclass;
    v_colonna     text;
    v_padre       regclass;
    v_padre_sch   text;
    v_padre_tab   text;
    v_sto         regclass;
    v_fk_hist     text;
    v_tipo_id     text;
    -- Valori letti dal JSON della riga, di tabelle diverse: testo.
    v_stato_id    text;
    v_chiave      text;
    v_padre_riga  jsonb;
    -- Un conteggio e un esito: nessuna colonna ne e' il riflesso.
    v_n           integer;
    v_esito       boolean;
    -- smallint: il tipo_operazione della shadow del padre, una fra tante
    -- (storico.<tabella>), nessuna colonna sola di cui sia il riflesso
    v_tipo_op     smallint;
BEGIN
    IF p_profondita > c_max_profondita THEN
        RETURN NULL;
    END IF;

    -- 1) Una testata del modello: lo dice lo stato della riga.
    SELECT m.colonna_stato, m.vocabolario
      INTO v_col_stato, v_vocabolario
      FROM script.fn_doc_stato_modello(p_tabella) m;
    IF FOUND THEN
        v_stato_id := NULLIF(p_riga ->> v_col_stato, '');
        IF v_stato_id IS NULL THEN
            RETURN NULL;
        END IF;
        -- La soglia sta nel vocabolario: congela_fiscale dove c'e' (da li'
        -- il documento non si rifa' piu'), altrimenti ogni stato che non e'
        -- quello in cui si nasce. Nessun codice di stato qui.
        IF EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                    WHERE a.attrelid = v_vocabolario AND a.attname = 'congela_fiscale'
                      AND a.attnum > 0 AND NOT a.attisdropped) THEN
            EXECUTE pg_catalog.format(
                'SELECT v.congela_fiscale FROM %s v WHERE v.id = $1::bigint', v_vocabolario)
               INTO v_esito USING v_stato_id;
        ELSE
            EXECUTE pg_catalog.format(
                'SELECT NOT v.iniziale FROM %s v WHERE v.id = $1::bigint', v_vocabolario)
               INTO v_esito USING v_stato_id;
        END IF;
        RETURN v_esito;
    END IF;

    -- 2) Una riga: la sua appartenenza, che dev'essere una sola.
    SELECT a.colonna, a.padre, pg_catalog.count(*) OVER ()
      INTO v_colonna, v_padre, v_n
      FROM dbops.fn_storico_appartenenze() a
     WHERE a.figlia = p_tabella
     LIMIT 1;
    IF NOT FOUND OR v_n > 1 THEN
        RETURN NULL;
    END IF;
    v_chiave := NULLIF(p_riga ->> v_colonna, '');
    IF v_chiave IS NULL THEN
        RETURN NULL;
    END IF;

    SELECT pg_catalog.format_type(a.atttypid, a.atttypmod)
      INTO v_tipo_id
      FROM pg_catalog.pg_attribute a
     WHERE a.attrelid = v_padre AND a.attname = 'id' AND NOT a.attisdropped;
    IF v_tipo_id IS NULL THEN
        RETURN NULL;
    END IF;

    -- 2a) Il padre e' vivo: decide lui, risalendo.
    EXECUTE pg_catalog.format('SELECT pg_catalog.to_jsonb(t) FROM %s t WHERE t.id = $1::%s',
                              v_padre, v_tipo_id)
       INTO v_padre_riga USING v_chiave;
    IF v_padre_riga IS NOT NULL THEN
        RETURN dbops.fn_storico_emesso(v_padre, v_padre_riga, p_profondita + 1);
    END IF;

    -- 2b) Il padre non c'e' piu' (cancellazione a cascata: il suo trigger
    --     dello storico ha gia' scritto, o taciuto). La riga orfana si scrive
    --     se l'archivio del padre si chiude con una cancellazione; un padre
    --     senza archivio era lavoro, e tace. Senza shadow: non si sa dire.
    SELECT n.nspname, c.relname INTO v_padre_sch, v_padre_tab
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE c.oid = v_padre;
    v_sto := pg_catalog.to_regclass(pg_catalog.format('storico.%I', v_padre_tab));
    IF v_sto IS NULL THEN
        RETURN NULL;
    END IF;
    v_fk_hist := dbops.fn_get_override_col(v_padre_sch, v_padre_tab, 'STORICO_FK',
                                           v_padre_tab || '_id');
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_attribute a
                    WHERE a.attrelid = v_sto AND a.attname = v_fk_hist
                      AND a.attnum > 0 AND NOT a.attisdropped) THEN
        RETURN NULL;
    END IF;
    EXECUTE pg_catalog.format(
        'SELECT s.tipo_operazione FROM %s s
          WHERE s.%I = $1::%s AND s.origine_schema = $2
          ORDER BY s.valid_from DESC, s.id DESC LIMIT 1',
        v_sto, v_fk_hist, v_tipo_id)
       INTO v_tipo_op USING v_chiave, v_padre_sch;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n = 0 THEN
        RETURN false;
    END IF;
    RETURN v_tipo_op = 3;
END;
$function$

COMMENT ON FUNCTION dbops.fn_storico_emesso(p_tabella regclass, p_riga jsonb, p_profondita integer)
IS 'Per lo storico dei documenti (classe E): il documento a cui appartiene la riga p_riga della madre p_tabella è un fatto? Per una testata del modello del documento (script.fn_doc_stato_modello) lo dice lo stato della riga, letto dal vocabolario: dove il vocabolario ha congela_fiscale (la fattura) è quella colonna, altrimenti ogni stato che non è l''iniziale (anche l''annullato). Per una riga lo dice la testata, risalendo le appartenenze di dbops.fn_storico_appartenenze. Se il padre non c''è più (cancellazione a cascata) risponde dall''archivio del padre: true se la sua ultima versione è una cancellazione (tipo_operazione 3), false se non ha versioni. NULL quando non si sa dire: madre senza testata né appartenenza, o con due appartenenze, chiave o stato vuoti, padre senza shadow; il trigger dello storico allora scrive, come per la classe C. Non solleva. La chiama script.trgfn_storico_generic, che gira come proprietario: chiamata da un altro ruolo legge sotto la sua RLS.';
```

</div>

---
{% include-markdown "signature-core.md" %}
