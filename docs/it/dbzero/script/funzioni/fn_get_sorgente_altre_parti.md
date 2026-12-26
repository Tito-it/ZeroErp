{% include-markdown "it/dbzero/script/manual/fn_get_sorgente_altre_parti.md" %}
# ⚙️ Funzione `fn_get_sorgente_altre_parti`

```sql
CREATE FUNCTION fn_get_sorgente_altre_parti(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_sorgente_altre_parti(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid)
 RETURNS TABLE(colonna name, soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER ROWS 2
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_colonne   config.sorgenti.altre_parti_selector%TYPE;
    v_col       text;      -- una voce della lista dichiarata
    v_relid     pg_catalog.pg_class.oid%TYPE;
    v_schema    pg_catalog.pg_namespace.nspname%TYPE;
    v_tabella   pg_catalog.pg_class.relname%TYPE;
    v_doc_id    bigint;    -- id del documento: polimorfo, la tabella la dice il tipo
    v_valore    anagrafiche.soggetti_ruoli.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dato (tipo sorgente, chiave del documento) dare i ruoli
    --   delle ALTRE parti del documento, quelle che non sono la
    --   controparte: una riga per colonna dichiarata in
    --   config.sorgenti.altre_parti_selector e valorizzata.
    --
    -- ⚠️ SECURITY DEFINER: come la gemella della controparte, i
    --   documenti hanno la RLS.
    -- ⛔ Solleva sul catalogo incoerente e sul documento che non
    --   c'e'; nessuna riga vuol dire «nessun'altra parte».
    -- =========================================================
    -- Tipo, chiave e documento: dal preambolo comune, che solleva.
    SELECT r.documento_relid, r.documento_schema, r.documento_tabella, r.documento_id
      INTO v_relid, v_schema, v_tabella, v_doc_id
      FROM script.fn_sorgente_documento_richiesto(
               p_sorgente_tipo_id, p_sorgente_id, p_sorgente_uid,
               'fn_get_sorgente_altre_parti') r;

    SELECT s.altre_parti_selector INTO v_colonne
      FROM config.sorgenti s
     WHERE s.id = p_sorgente_tipo_id;

    -- Il tipo non dichiara altre parti: nessuna riga.
    IF v_colonne IS NULL THEN
        RETURN;
    END IF;

    -- Ogni colonna dichiarata porta un ruolo: si giudicano tutte
    -- prima di leggerne una, perche' e' un difetto del catalogo.
    FOREACH v_col IN ARRAY v_colonne LOOP
        IF script.fn_sorgente_colonna_parte(v_relid, v_col::name)
           IS DISTINCT FROM 'RUOLO' THEN
            PERFORM script.fn_log_and_raise_error(
                'script', 'fn_get_sorgente_altre_parti', 'E_SORG_CONF',
                jsonb_build_object('detail', 'altre_parti_selector: la colonna non esiste o non porta un ruolo',
                                   'sorgente_tipo_id', p_sorgente_tipo_id,
                                   'target_table', v_schema || '.' || v_tabella,
                                   'colonna', v_col),
                NULL::uuid, p_sorgente_tipo_id::text);
        END IF;
    END LOOP;

    FOREACH v_col IN ARRAY v_colonne LOOP
        EXECUTE format('SELECT t.%I::bigint FROM %I.%I t WHERE t.id = $1',
                       v_col, v_schema, v_tabella)
           INTO v_valore
          USING v_doc_id;

        CONTINUE WHEN v_valore IS NULL;

        colonna           := v_col::name;
        soggetto_ruolo_id := v_valore;
        RETURN NEXT;
    END LOOP;

    RETURN;
END;
$function$

COMMENT ON FUNCTION script.fn_get_sorgente_altre_parti(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid)
IS 'Le altre parti di un documento, quelle che non sono la controparte (il vettore della bolla, l''agente dell''ordine): dato il tipo (config.sorgenti) e la chiave del documento (sorgente_id o sorgente_uid) risponde una riga per ogni colonna dichiarata in config.sorgenti.altre_parti_selector e valorizzata sul documento, col nome della colonna e il soggetto_ruolo che porta. Nessuna riga se il tipo non dichiara altre parti o il documento le ha vuote. Sono destinatari possibili di una comunicazione sul documento, e non decidono di chi e'': quello lo dice script.fn_get_sorgente_controparte_sr_id. Ogni colonna dichiarata deve portare un ruolo (script.fn_sorgente_colonna_parte, che ammette anche la FK verso la specializzazione del ruolo, come anagrafiche.vettori.soggetto_ruolo_id): se non esiste o porta altro solleva E_SORG_CONF. Tipo mancante, spento o senza target_table -> E_SORG_CONF; nessuna chiave -> E_SORG_KEY_MISSING; documento che non esiste -> E_SORG_NOT_FOUND: li giudica script.fn_sorgente_documento_richiesto, prima delle colonne. SECURITY DEFINER: i documenti hanno la row level security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
