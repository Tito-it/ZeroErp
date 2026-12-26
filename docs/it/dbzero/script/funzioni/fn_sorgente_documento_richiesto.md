{% include-markdown "it/dbzero/script/manual/fn_sorgente_documento_richiesto.md" %}
# ⚙️ Funzione `fn_sorgente_documento_richiesto`

```sql
CREATE FUNCTION fn_sorgente_documento_richiesto(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_sorgente_documento_richiesto(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid, p_chi text)
 RETURNS TABLE(codice_interno character varying, documento_relid oid, documento_schema name, documento_tabella name, documento_id bigint)
 LANGUAGE plpgsql
 STABLE ROWS 1
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi       text := COALESCE(p_chi, 'fn_sorgente_documento_richiesto');
    v_attivo    config.sorgenti.attivo%TYPE;
    v_selector  config.sorgenti.key_selector%TYPE;
    v_chiave    text;      -- la chiave ricevuta resa a testo, per i messaggi
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il preambolo di chi chiede una parte di un documento
    --   (emittente, controparte, altre parti): il tipo e' buono, la
    --   chiave c'e', il documento esiste. Risponde il documento e la
    --   sua tabella; la colonna da leggere resta a chi chiama.
    --
    -- ⛔ Solleva sempre, mai una riga vuota: chi chiama non deve
    --   ricontrollare.
    -- ⚠️ INVOKER: le funzioni che la usano sono SECURITY DEFINER, e
    --   chiamata da li' legge come il proprietario.
    -- =========================================================
    IF p_sorgente_tipo_id IS NULL OR p_sorgente_tipo_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'script', v_chi, 'E_SORG_CONF',
            jsonb_build_object('detail', 'Tipo sorgente non valorizzato',
                               'sorgente_tipo_id', p_sorgente_tipo_id),
            NULL::uuid, COALESCE(p_sorgente_tipo_id::text, '<nessuno>'));
    END IF;

    SELECT l.codice_interno, l.attivo, l.key_selector,
           l.documento_relid, l.documento_schema, l.documento_tabella
      INTO codice_interno, v_attivo, v_selector,
           documento_relid, documento_schema, documento_tabella
      FROM config.fn_sorgente_livelli(p_sorgente_tipo_id) l;

    IF v_attivo IS NOT TRUE OR documento_tabella IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', v_chi, 'E_SORG_CONF',
            jsonb_build_object('detail', 'Sorgente non attiva o senza target_table',
                               'sorgente_tipo_id', p_sorgente_tipo_id,
                               'target_table', COALESCE(documento_schema || '.' || documento_tabella, '<NULL>')),
            NULL::uuid, p_sorgente_tipo_id::text);
    END IF;

    v_chiave := COALESCE(p_sorgente_id::text, p_sorgente_uid::text);
    IF v_chiave IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', v_chi, 'E_SORG_KEY_MISSING',
            jsonb_build_object('sorgente_tipo_id', p_sorgente_tipo_id,
                               'key_selector', v_selector),
            NULL::uuid, p_sorgente_tipo_id::text, v_selector);
    END IF;

    -- Il documento, dal BB che risolve: legge la chiave che riceve.
    SELECT d.documento_id INTO documento_id
      FROM script.fn_sorgente_documento(p_sorgente_tipo_id, p_sorgente_id, p_sorgente_uid) d;

    IF documento_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', v_chi, 'E_SORG_NOT_FOUND',
            jsonb_build_object('sorgente_tipo_id', p_sorgente_tipo_id,
                               'sorgente_id', p_sorgente_id,
                               'sorgente_uid', p_sorgente_uid,
                               'target_table', documento_schema || '.' || documento_tabella),
            NULL::uuid, COALESCE(codice_interno, p_sorgente_tipo_id::text) || ' ' || v_chiave);
    END IF;

    RETURN NEXT;
    RETURN;
END;
$function$

COMMENT ON FUNCTION script.fn_sorgente_documento_richiesto(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid, p_chi text)
IS 'Il documento di una sorgente, quando chi chiede ne ha bisogno per forza: dato il tipo (config.sorgenti) e la chiave (sorgente_id o sorgente_uid) risponde una riga col codice del tipo, la tabella del documento (oid, schema, nome) e l''id del documento, oppure solleva. E'' il preambolo comune delle funzioni che dicono una parte del documento: script.fn_get_sorgente_emittente_sr_id, script.fn_get_sorgente_controparte_sr_id, script.fn_get_sorgente_altre_parti. Quale colonna leggere, e come tradurla, resta a loro. Solleva: tipo non valorizzato, assente, spento o senza target_table -> E_SORG_CONF; nessuna chiave -> E_SORG_KEY_MISSING; documento che non esiste -> E_SORG_NOT_FOUND, un codice solo qualunque parte si chieda. p_chi e'' il nome della funzione che chiede, per il log. Il documento lo risolve script.fn_sorgente_documento, che invece risponde NULL e non solleva: quella e'' per chi disegna una lista, questa per chi non puo'' proseguire senza il documento. INVOKER, STABLE: chiamata da una funzione SECURITY DEFINER legge come il proprietario; chiamata sotto la row level security, il documento non visibile e'' E_SORG_NOT_FOUND come quello che non esiste.';
```

</div>

---
{% include-markdown "signature-core.md" %}
