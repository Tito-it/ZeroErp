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
    v_relid     pg_catalog.pg_class.oid%TYPE;
    v_schema    pg_catalog.pg_namespace.nspname%TYPE;
    v_tabella   pg_catalog.pg_class.relname%TYPE;
    v_colonna   pg_catalog.pg_attribute.attname%TYPE;
    v_doc_id    bigint;    -- id del documento: polimorfo, la tabella la dice il tipo
    v_valore    bigint;    -- la colonna letta: SR, emittente o BA, secondo la strada
    v_sr_id     anagrafiche.soggetti_ruoli.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dato (tipo sorgente, chiave del documento) dire CHI EMETTE
    --   quel documento, in convenzione soggetto_ruolo.
    --   La chiave e' quella delle colonne del modello: sorgente_id o
    --   sorgente_uid. Tipo, chiave e documento li giudica il preambolo
    --   comune, script.fn_sorgente_documento_richiesto: qui si legge
    --   solo l'emittente, per id.
    --
    -- ⛔ NON si passa dal billing account se il documento ha un
    --   emittente: emittente_fiscale_id e' NOT NULL, mentre il BA puo'
    --   mancare su bolle (ddt) e resi, ed e' uno stato LEGALE. Su
    --   ordini e preventivi il BA e' obbligatorio.
    --
    -- ⚠️ SECURITY DEFINER: le tabelle documento hanno la RLS. Da
    --   INVOKER la sorgente di un altro emittente sarebbe invisibile e
    --   il chiamante concluderebbe «non esiste» invece di «e' di un
    --   altro». Il preambolo e' INVOKER: chiamato da qui legge come il
    --   proprietario.
    --
    -- ⛔ Fail-closed ovunque: mai un NULL silenzioso.
    -- =========================================================
    SELECT r.codice_interno, r.documento_relid, r.documento_schema, r.documento_tabella, r.documento_id
      INTO v_codice, v_relid, v_schema, v_tabella, v_doc_id
      FROM script.fn_sorgente_documento_richiesto(
               p_sorgente_tipo_id, p_sorgente_id, p_sorgente_uid,
               'fn_get_sorgente_emittente_sr_id') r;

    -- La strada, dal catalogo: prima la colonna SR (commesse, fatture,
    -- lotti: e' gia' la risposta), poi l'emittente del documento (i sei
    -- documenti, NOT NULL), poi il billing account (attivita_consumi,
    -- attivita_fatturabili). Nessuna delle tre: la sorgente non e'
    -- interrogabile.
    SELECT a.attname INTO v_colonna
      FROM pg_catalog.pg_attribute a
     WHERE a.attrelid = v_relid
       AND a.attname IN ('emittente_soggetto_ruolo_id', 'emittente_fiscale_id', 'billing_account_id')
       AND a.attnum > 0 AND NOT a.attisdropped
     ORDER BY array_position(ARRAY['emittente_soggetto_ruolo_id', 'emittente_fiscale_id',
                                   'billing_account_id']::name[], a.attname)
     LIMIT 1;

    IF v_colonna IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_get_sorgente_emittente_sr_id', 'E_SORG_CONF',
            jsonb_build_object('detail', 'target_table senza colonna emittente ne'' billing account',
                               'sorgente_tipo_id', p_sorgente_tipo_id,
                               'target_table', v_schema || '.' || v_tabella),
            NULL::uuid, p_sorgente_tipo_id::text);
    END IF;

    EXECUTE format('SELECT t.%I::bigint FROM %I.%I t WHERE t.id = $1',
                   v_colonna, v_schema, v_tabella)
       INTO v_valore
      USING v_doc_id;

    IF v_colonna = 'emittente_soggetto_ruolo_id' THEN
        v_sr_id := v_valore;
    ELSIF v_colonna = 'emittente_fiscale_id' THEN
        SELECT ef.soggetto_ruolo_id INTO v_sr_id
          FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.id = v_valore;
    ELSIF v_valore IS NOT NULL THEN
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
IS '«Chi emette questo documento», per la sorgente polimorfa, sulle colonne del modello: dato il tipo (config.sorgenti) e la chiave del documento (sorgente_id o sorgente_uid) restituisce il soggetto_ruolo dell''emittente. Tipo, chiave e documento li giudica script.fn_sorgente_documento_richiesto, il preambolo che ha in comune con script.fn_get_sorgente_controparte_sr_id e script.fn_get_sorgente_altre_parti; qui si legge solo l''emittente, per id, per tre strade in ordine di direttezza: (1) emittente_soggetto_ruolo_id se la tabella del tipo ce l''ha (commessa, fattura, distinta d''incasso); (2) emittente_fiscale_id tradotto in soggetto_ruolo (i documenti di vendita, dove e'' NOT NULL, mentre il billing account puo'' mancare su bolle e resi); (3) billing_account_id con anagrafiche.fn_get_emittente_fiscale_id (i consumi). Fail-closed, mai un NULL silenzioso: tipo mancante, assente, spento o senza target_table -> E_SORG_CONF; nessuna chiave -> E_SORG_KEY_MISSING; documento che non esiste -> E_SORG_NOT_FOUND; tabella senza nessuna delle tre colonne -> E_SORG_CONF; documento che c''e'' ma senza un emittente risolvibile -> E_SORG_EMITTENTE_NON_RISOLTO. SECURITY DEFINER: da INVOKER la sorgente di un altro emittente sarebbe invisibile sotto RLS, e il chiamante concluderebbe «non esiste» invece di «e'' di un altro». La leggono vendite.fn_check_commessa_sorgente_emittente_omogeneo e vendite.fn_guard_commessa_sorgente_emittente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
