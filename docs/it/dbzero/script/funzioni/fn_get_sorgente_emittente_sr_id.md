{% include-markdown "it/dbzero/script/manual/fn_get_sorgente_emittente_sr_id.md" %}
# ⚙️ Funzione `fn_get_sorgente_emittente_sr_id`

```sql
CREATE FUNCTION fn_get_sorgente_emittente_sr_id(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_sorgente_emittente_sr_id(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_codice    config.sorgenti.codice_interno%TYPE;
    v_colonna   config.sorgenti.emittente_selector%TYPE;
    v_relid     pg_catalog.pg_class.oid%TYPE;
    v_schema    pg_catalog.pg_namespace.nspname%TYPE;
    v_tabella   pg_catalog.pg_class.relname%TYPE;
    v_porta     text;      -- 'RUOLO', 'EMITTENTE' o 'CONTO': il verdetto di fn_sorgente_colonna_parte
    v_doc_id    bigint;    -- id del documento: polimorfo, la tabella la dice il tipo
    v_valore    bigint;    -- la colonna dichiarata: un ruolo, un emittente o un conto, secondo v_porta
    v_sr_id     anagrafiche.soggetti_ruoli.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dato (tipo sorgente, chiave del documento) dire CHI EMETTE
    --   quel documento, in convenzione soggetto_ruolo.
    --   La colonna la dichiara config.sorgenti.emittente_selector;
    --   tipo, chiave e documento li giudica il preambolo comune,
    --   script.fn_sorgente_documento_richiesto.
    --
    -- ⛔ La colonna non si indovina dalla presenza: un documento ne
    --   ha piu' d'una che puo' dire l'emittente (i documenti di
    --   vendita hanno emittente_fiscale_id, NOT NULL, e il billing
    --   account, che su bolle e resi puo' mancare ed e' uno stato
    --   legale). Quale si legge e' un dato del tipo.
    --
    -- ⚠️ SECURITY DEFINER: le tabelle documento hanno la RLS. Da
    --   INVOKER la sorgente di un altro emittente sarebbe invisibile e
    --   il chiamante concluderebbe «non esiste» invece di «e' di un
    --   altro». Il preambolo e' INVOKER: chiamato da qui legge come il
    --   proprietario.
    --
    -- ⛔ Fail-closed ovunque: mai un NULL silenzioso. Anche il tipo
    --   che non dichiara un emittente solleva: chi chiede non puo'
    --   proseguire senza.
    -- =========================================================
    SELECT r.codice_interno, r.documento_relid, r.documento_schema, r.documento_tabella, r.documento_id
      INTO v_codice, v_relid, v_schema, v_tabella, v_doc_id
      FROM script.fn_sorgente_documento_richiesto(
               p_sorgente_tipo_id, p_sorgente_id, p_sorgente_uid,
               'fn_get_sorgente_emittente_sr_id') r;

    SELECT s.emittente_selector INTO v_colonna
      FROM config.sorgenti s
     WHERE s.id = p_sorgente_tipo_id;

    IF v_colonna IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_get_sorgente_emittente_sr_id', 'E_SORG_CONF',
            jsonb_build_object('detail', 'emittente_selector: il tipo non dichiara chi lo emette',
                               'sorgente_tipo_id', p_sorgente_tipo_id,
                               'target_table', v_schema || '.' || v_tabella),
            NULL::uuid, p_sorgente_tipo_id::text);
    END IF;

    -- Che cosa porta la colonna dichiarata: lo dice la sua FK. Le porte
    -- si nominano.
    v_porta := script.fn_sorgente_colonna_parte(v_relid, v_colonna::name);

    IF v_porta IS NULL OR v_porta NOT IN ('RUOLO', 'EMITTENTE', 'CONTO') THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_get_sorgente_emittente_sr_id', 'E_SORG_CONF',
            jsonb_build_object('detail', 'emittente_selector: la colonna non esiste o non porta ne'' un ruolo, ne'' un emittente, ne'' un conto',
                               'sorgente_tipo_id', p_sorgente_tipo_id,
                               'target_table', v_schema || '.' || v_tabella,
                               'emittente_selector', v_colonna),
            NULL::uuid, p_sorgente_tipo_id::text);
    END IF;

    EXECUTE format('SELECT t.%I::bigint FROM %I.%I t WHERE t.id = $1',
                   v_colonna, v_schema, v_tabella)
       INTO v_valore
      USING v_doc_id;

    IF v_porta = 'RUOLO' THEN
        -- ⛔ Un ruolo e' la risposta solo se e' quello di un emittente:
        --    il catalogo potrebbe nominare la colonna di un'altra parte
        --    (il cliente, il fornitore), che la FK direbbe «ruolo» lo
        --    stesso.
        SELECT ef.soggetto_ruolo_id INTO v_sr_id
          FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.soggetto_ruolo_id = v_valore;
    ELSIF v_porta = 'EMITTENTE' THEN
        SELECT ef.soggetto_ruolo_id INTO v_sr_id
          FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.id = v_valore;
    ELSIF v_valore IS NOT NULL THEN
        -- Un conto: l'emittente e' quello che fattura il conto.
        v_sr_id := anagrafiche.fn_get_emittente_fiscale_id(v_valore);
    END IF;

    -- ⛔ Il documento c'e', ma non ha un emittente risolvibile: un NULL
    --    qui disarmerebbe il guard a valle.
    IF v_sr_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_get_sorgente_emittente_sr_id', 'E_SORG_EMITTENTE_NON_RISOLTO',
            jsonb_build_object('detail', 'documento senza emittente risolvibile',
                               'sorgente_tipo_id', p_sorgente_tipo_id,
                               'sorgente_id', p_sorgente_id,
                               'sorgente_uid', p_sorgente_uid,
                               'target_table', v_schema || '.' || v_tabella),
            NULL::uuid, COALESCE(v_codice, p_sorgente_tipo_id::text),
            COALESCE(p_sorgente_id::text, p_sorgente_uid::text));
    END IF;

    RETURN v_sr_id;
END;
$function$

COMMENT ON FUNCTION script.fn_get_sorgente_emittente_sr_id(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid)
IS '«Chi emette questo documento», per la sorgente polimorfa, sulle colonne del modello: dato il tipo (config.sorgenti) e la chiave del documento (sorgente_id o sorgente_uid) restituisce il soggetto_ruolo dell''emittente. Tipo, chiave e documento li giudica script.fn_sorgente_documento_richiesto, il preambolo che ha in comune con script.fn_get_sorgente_controparte_sr_id e script.fn_get_sorgente_altre_parti. La colonna dell''emittente non si indovina: la dichiara config.sorgenti.emittente_selector, e che cosa porti lo dice la sua FK, letta da script.fn_sorgente_colonna_parte. Tre porte: un ruolo, che deve essere quello di un emittente (commessa, fattura, distinta d''incasso); un emittente fiscale, tradotto nel suo soggetto_ruolo (i documenti di vendita, dove e'' NOT NULL, mentre il billing account puo'' mancare su bolle e resi); un conto, con anagrafiche.fn_get_emittente_fiscale_id (consumi, ricevuta). Fail-closed, mai un NULL silenzioso: tipo mancante, assente, spento o senza target_table -> E_SORG_CONF; nessuna chiave -> E_SORG_KEY_MISSING; documento che non esiste -> E_SORG_NOT_FOUND; tipo che non dichiara l''emittente, o colonna dichiarata che non esiste o non ha una FK di quelle -> E_SORG_CONF; documento che c''e'' ma senza un emittente risolvibile, compreso il ruolo che non e'' di un emittente -> E_SORG_EMITTENTE_NON_RISOLTO. SECURITY DEFINER: da INVOKER la sorgente di un altro emittente sarebbe invisibile sotto RLS, e il chiamante concluderebbe «non esiste» invece di «e'' di un altro». La leggono vendite.fn_check_commessa_sorgente_emittente_omogeneo e vendite.fn_guard_commessa_sorgente_emittente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
