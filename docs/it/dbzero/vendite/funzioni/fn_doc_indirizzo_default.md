{% include-markdown "it/dbzero/vendite/manual/fn_doc_indirizzo_default.md" %}
# ⚙️ Funzione `fn_doc_indirizzo_default`

```sql
CREATE FUNCTION fn_doc_indirizzo_default(p_documento character varying, p_testata_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_doc_indirizzo_default(p_documento character varying, p_testata_id bigint)
 RETURNS boolean
 LANGUAGE plpgsql
AS $function$
-- ⚠️ Tipi nudi DICHIARATI: p_testata_id e' POLIMORFO (l'id di cinque
--   testate); il boolean di ritorno e' un esito, non il riflesso di una
--   colonna.
DECLARE
    v_schema        pg_catalog.pg_namespace.nspname%TYPE;
    v_tabella       pg_catalog.pg_class.relname%TYPE;
    v_fk_col        pg_catalog.pg_attribute.attname%TYPE;
    v_ruolo         anagrafiche.soggetti_ruoli.id%TYPE;
    v_istanza       anagrafiche.indirizzi.istanza_utility_id%TYPE;
    v_slot_id       config.tipi_indirizzi_allowed.tipo_indirizzo_id%TYPE;
    v_occupato      boolean;
    v_snapshot      vendite.ddt_indirizzi.snapshot%TYPE;
    v_orig_ind      anagrafiche.indirizzi.id%TYPE;
    v_orig_ruolo    anagrafiche.soggetti_ruoli.id%TYPE;
    v_scritte       integer;
BEGIN
    IF p_testata_id IS NULL OR p_testata_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_doc_indirizzo_default', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'testata_id', 'valore', p_testata_id),
            NULL::uuid, 'testata_id obbligatorio (>0)');
    END IF;

    SELECT s.schema_tabella, s.tabella, s.colonna_fk
      INTO v_schema, v_tabella, v_fk_col
      FROM script.fn_doc_indirizzi_sede(p_documento) AS s;

    IF v_tabella IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_doc_indirizzo_default', 'E_DOC_TIPO_NON_GESTITO',
            jsonb_build_object('documento', p_documento, 'testata_id', p_testata_id),
            NULL::uuid,
            COALESCE(p_documento, '<null>'));
    END IF;

    -- Lo slot di default dell'ambito, che e' il documento stesso. Nessuna
    -- riga: l'ambito non ne ha uno (la fattura, il DDT d'acquisto).
    SELECT a.tipo_indirizzo_id
      INTO v_slot_id
      FROM config.tipi_indirizzi_allowed a
     WHERE a.ambito = p_documento
       AND a.slot_default
       AND a.attivo;

    IF v_slot_id IS NULL THEN
        RETURN false;
    END IF;

    -- Il cliente. Testata assente o senza ruolo: niente da scrivere.
    SELECT c.soggetto_ruolo_id, c.istanza_utility_id
      INTO v_ruolo, v_istanza
      FROM script.fn_get_cliente_testata_documento(p_documento, p_testata_id) AS c;

    IF v_ruolo IS NULL THEN
        RETURN false;
    END IF;

    -- Slot gia' pieno (la cascata dalla sorgente, una scelta
    -- dell'operatore): vince sempre.
    EXECUTE format(
        'SELECT EXISTS (SELECT 1 FROM %I.%I WHERE %I = $1 AND tipo_indirizzo_id = $2)',
        v_schema, v_tabella, v_fk_col)
       INTO v_occupato
      USING p_testata_id, v_slot_id;

    IF v_occupato THEN
        RETURN false;
    END IF;

    -- Dal tipo dello slot, poi dal suo ripiego, con la precedenza
    -- all'istanza del documento.
    SELECT r.snapshot, r.origine_indirizzo_id, r.origine_soggetto_ruolo_id
      INTO v_snapshot, v_orig_ind, v_orig_ruolo
      FROM script.fn_resolve_indirizzo_slot(
               p_documento, v_slot_id, v_ruolo, v_istanza) AS r;

    IF v_snapshot IS NULL THEN
        RETURN false;
    END IF;

    -- ON CONFLICT DO NOTHING: una scrittura concorrente sullo stesso
    -- slot vince, come la cascata.
    EXECUTE format(
        'INSERT INTO %I.%I (%I, tipo_indirizzo_id, snapshot, '
        '                   origine_indirizzo_id, origine_soggetto_ruolo_id) '
        'VALUES ($1, $2, $3, $4, $5) '
        'ON CONFLICT (%I, tipo_indirizzo_id) DO NOTHING',
        v_schema, v_tabella, v_fk_col, v_fk_col)
      USING p_testata_id, v_slot_id, v_snapshot, v_orig_ind, v_orig_ruolo;

    GET DIAGNOSTICS v_scritte = ROW_COUNT;
    RETURN v_scritte > 0;
END;
$function$

COMMENT ON FUNCTION vendite.fn_doc_indirizzo_default(p_documento character varying, p_testata_id bigint)
IS 'Riempie lo slot di default di un documento dall''anagrafica del suo cliente, SOLO se lo slot e'' vuoto: la cascata dalla sorgente e la scelta dell''operatore vincono sempre. p_documento e'' il codice della sorgente (config.sorgenti.codice_interno): PREVENTIVO, OFFERTA_COMMERCIALE, ORDINE_VENDITA, DDT_VENDITA, CONTRATTO; FATTURA e DDT_ACQUISTO non hanno slot di default e tornano false. Lo slot e'' un dato: config.tipi_indirizzi_allowed.slot_default. Tipo dello slot e ripiego li risolve script.fn_resolve_indirizzo_slot; il cliente viene da script.fn_get_cliente_testata_documento. Torna true se ha scritto. Nessun errore se non c''e'' niente da scrivere: l''obbligo lo dice l''emissione. La chiamano chi crea il documento e, al cambio di cliente in bozza, vendite.trgfn_doc_indirizzi_seguono_cliente. SECURITY INVOKER: scrive sotto la RLS di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
