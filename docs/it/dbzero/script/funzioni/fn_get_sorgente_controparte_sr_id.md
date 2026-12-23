{% include-markdown "it/dbzero/script/manual/fn_get_sorgente_controparte_sr_id.md" %}
# ⚙️ Funzione `fn_get_sorgente_controparte_sr_id`

```sql
CREATE FUNCTION fn_get_sorgente_controparte_sr_id(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_sorgente_controparte_sr_id(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid)
 RETURNS TABLE(soggetto_ruolo_id bigint, billing_account_id bigint)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER ROWS 1
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_colonna   config.sorgenti.controparte_selector%TYPE;
    v_relid     pg_catalog.pg_class.oid%TYPE;
    v_schema    pg_catalog.pg_namespace.nspname%TYPE;
    v_tabella   pg_catalog.pg_class.relname%TYPE;
    v_porta     text;      -- 'RUOLO' o 'CONTO': il verdetto di fn_sorgente_colonna_parte
    v_ha_conto  boolean;   -- la tabella ha billing_account_id, ed e' un conto
    v_doc_id    bigint;    -- id del documento: polimorfo, la tabella la dice il tipo
    v_valore    bigint;    -- la colonna dichiarata: un ruolo o un conto, secondo v_porta
    v_conto     anagrafiche.billing_account.id%TYPE;
    v_ruolo     anagrafiche.soggetti_ruoli.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dato (tipo sorgente, chiave del documento) dire DI CHI E'
    --   quel documento: la controparte, in convenzione
    --   soggetto_ruolo, e il suo conto quando il documento lo ha.
    --   La colonna la dichiara config.sorgenti.controparte_selector;
    --   tipo, chiave e documento li giudica il preambolo comune,
    --   script.fn_sorgente_documento_richiesto.
    --
    -- ⚠️ SECURITY DEFINER: le tabelle dei documenti hanno la RLS.
    --   Da INVOKER il documento di un'altra azienda sarebbe
    --   invisibile, e chi chiama concluderebbe «non esiste»
    --   invece di «e' di un altro».
    --
    -- ⛔ Solleva sul catalogo incoerente e sul documento che non
    --   c'e'. Risponde NULL solo per «nessuna controparte».
    -- =========================================================
    soggetto_ruolo_id  := NULL;
    billing_account_id := NULL;

    -- Tipo, chiave e documento: dal preambolo comune, che solleva.
    SELECT r.documento_relid, r.documento_schema, r.documento_tabella, r.documento_id
      INTO v_relid, v_schema, v_tabella, v_doc_id
      FROM script.fn_sorgente_documento_richiesto(
               p_sorgente_tipo_id, p_sorgente_id, p_sorgente_uid,
               'fn_get_sorgente_controparte_sr_id') r;

    SELECT s.controparte_selector INTO v_colonna
      FROM config.sorgenti s
     WHERE s.id = p_sorgente_tipo_id;

    -- Il tipo non ha una controparte: e' una risposta.
    IF v_colonna IS NULL THEN
        RETURN NEXT;
        RETURN;
    END IF;

    -- Che cosa porta la colonna dichiarata: lo dice la sua FK.
    v_porta := script.fn_sorgente_colonna_parte(v_relid, v_colonna::name);

    -- ⚠️ Le porte si nominano: il BB conosce anche EMITTENTE, che non e' una
    --   controparte.
    IF v_porta IS NULL OR v_porta NOT IN ('RUOLO', 'CONTO') THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_get_sorgente_controparte_sr_id', 'E_SORG_CONF',
            jsonb_build_object('detail', 'controparte_selector: la colonna non esiste o non porta ne'' un ruolo ne'' un conto',
                               'sorgente_tipo_id', p_sorgente_tipo_id,
                               'target_table', v_schema || '.' || v_tabella,
                               'controparte_selector', v_colonna),
            NULL::uuid, p_sorgente_tipo_id::text);
    END IF;

    -- Il conto del documento quando la controparte e' un ruolo: dalla
    -- colonna billing_account_id, per presenza, se e' davvero un conto.
    v_ha_conto := v_porta = 'RUOLO'
                  AND script.fn_sorgente_colonna_parte(v_relid, 'billing_account_id'::name)
                      IS NOT DISTINCT FROM 'CONTO';

    IF v_ha_conto THEN
        EXECUTE format('SELECT t.%I::bigint, t.billing_account_id::bigint FROM %I.%I t WHERE t.id = $1',
                       v_colonna, v_schema, v_tabella)
           INTO v_valore, v_conto
          USING v_doc_id;
    ELSE
        EXECUTE format('SELECT t.%I::bigint FROM %I.%I t WHERE t.id = $1',
                       v_colonna, v_schema, v_tabella)
           INTO v_valore
          USING v_doc_id;
    END IF;

    -- Il documento ha la colonna dichiarata vuota: nessuna controparte.
    IF v_valore IS NULL THEN
        RETURN NEXT;
        RETURN;
    END IF;

    IF v_porta = 'CONTO' THEN
        v_conto := v_valore;
        SELECT ba.soggetto_ruolo_id INTO v_ruolo
          FROM anagrafiche.billing_account ba
         WHERE ba.id = v_valore;
    ELSE
        v_ruolo := v_valore;
    END IF;

    soggetto_ruolo_id  := v_ruolo;
    billing_account_id := v_conto;
    RETURN NEXT;
    RETURN;
END;
$function$

COMMENT ON FUNCTION script.fn_get_sorgente_controparte_sr_id(p_sorgente_tipo_id bigint, p_sorgente_id bigint, p_sorgente_uid uuid)
IS '«Di chi e'' questo documento», per la sorgente polimorfa: dato il tipo (config.sorgenti) e la chiave del documento (sorgente_id o sorgente_uid) risponde la controparte, come soggetto_ruolo, e il suo conto (billing_account_id) quando il documento lo ha. Gemella di script.fn_get_sorgente_emittente_sr_id. La colonna della controparte non si indovina: la dichiara config.sorgenti.controparte_selector, e che cosa porti (un ruolo o un conto) lo dice la sua FK, letta da script.fn_sorgente_colonna_parte. Accetta quei due verdetti soli: una colonna che porta altro, per esempio un emittente, non e'' una controparte. Se la colonna e'' un conto, il ruolo e'' quello del conto; se e'' un ruolo, il conto e'' la colonna billing_account_id della stessa tabella, quando c''e'' ed e'' valorizzata (su bolle e resi puo'' mancare). Il conto serve a chi propone i contatti: l''istanza sta sul conto. Risponde sempre una riga; tutta NULL quando il tipo non ha una controparte o il documento ha la colonna vuota. Solleva quando a essere sbagliato e'' il catalogo o la domanda: tipo mancante, spento o senza target_table, colonna dichiarata che non esiste o non porta ne'' un ruolo ne'' un conto -> E_SORG_CONF; nessuna chiave -> E_SORG_KEY_MISSING; documento che non esiste -> E_SORG_NOT_FOUND. Tipo, chiave e documento li giudica script.fn_sorgente_documento_richiesto, prima della colonna: di un documento che non esiste si dice che non esiste. SECURITY DEFINER: da INVOKER il documento di un''altra azienda sarebbe invisibile sotto RLS, e chi chiama concluderebbe «non esiste» invece di «e'' di un altro». Le altre parti del documento (vettore, agente) le da'' script.fn_get_sorgente_altre_parti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
