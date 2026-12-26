{% include-markdown "it/dbzero/script/manual/fn_get_testata_id_di_riga.md" %}
# ⚙️ Funzione `fn_get_testata_id_di_riga`

```sql
CREATE FUNCTION fn_get_testata_id_di_riga(p_documento character varying, p_riga_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_testata_id_di_riga(p_documento character varying, p_riga_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$

-- ⚠️ Tipi nudi DICHIARATI: p_riga_id e il ritorno sono POLIMORFI
--   (l'id della tabella di righe e l'id della testata di ogni tipo
--   di documento): non c'e' UNA colonna da ancorare.
DECLARE
  v_tipo_id    config.sorgenti.id%TYPE;
  v_doc_relid  pg_catalog.pg_class.oid%TYPE;
  v_relid      pg_catalog.pg_class.oid%TYPE;
  v_schema     pg_catalog.pg_namespace.nspname%TYPE;
  v_tabella    pg_catalog.pg_class.relname%TYPE;
  v_colonna    config.sorgenti.righe_fk_column%TYPE;
  v_testata_id bigint;   -- polimorfo come il ritorno: la testata del tipo
BEGIN
  -- =========================================================
  -- Scopo:
  --   Rispondere a «di quale testata e' questa riga?» SENZA
  --   passare dalla RLS delle righe. Serve ai guard montati
  --   sulle tabelle NIPOTI (componenti, rientri, legami), che
  --   hanno la FK verso la riga e non verso la testata.
  --
  -- Contratto:
  --   - NULL     -> la riga NON esiste (cascade partito dalla
  --     riga, o FK che parlera'). Il chiamante la tratta come
  --     il gemello tratta la testata assente: passa.
  --   - un id    -> la testata della riga.
  --
  -- ⛔ Elenco CHIUSO di tabelle, e sta nel CATALOGO: la tabella
  --    delle righe e la colonna che punta alla testata le
  --    dichiara config.sorgenti (righe_table, righe_fk_column),
  --    lette con config.fn_sorgente_livelli. Nessun nome arriva
  --    dal chiamante: lui passa il CODICE del tipo.
  -- ⛔ Il catalogo lo scrive anche l'applicazione, dal pannello
  --    di configurazione: la dichiarazione non basta. La colonna
  --    si legge solo se e' la FK, a una colonna sola, dalla
  --    tabella delle righe verso l'id della tabella del
  --    documento dello STESSO tipo; altrimenti E_SORG_CONF. Un
  --    DEFINER che leggesse la colonna che il catalogo nomina,
  --    senza giudicarla, sarebbe una porta su ogni colonna
  --    bigint del database, e i guard risalirebbero alla
  --    testata di un altro documento.
  -- ⚠️ Non guarda `attivo`: il lucchetto di un documento vale
  --    anche quando il suo tipo e' spento.
  -- =========================================================
  IF p_riga_id IS NULL OR p_riga_id <= 0 THEN
    RETURN NULL;   -- il chiamante lo legge come «assente»
  END IF;

  SELECT s.id, l.documento_relid, l.righe_relid,
         l.righe_schema, l.righe_tabella, l.righe_fk_column
    INTO v_tipo_id, v_doc_relid, v_relid,
         v_schema, v_tabella, v_colonna
    FROM config.sorgenti s
   CROSS JOIN LATERAL config.fn_sorgente_livelli(s.id) l
   WHERE s.codice_interno = p_documento;

  -- Tipo che non c'e', o che non dichiara le righe: errore di
  -- CHIAMANTE, non di dato. Nessuna persona sceglie questo valore
  -- (stesso codice del gemello script.fn_get_stato_testata_documento).
  IF v_tabella IS NULL OR v_colonna IS NULL THEN
    PERFORM script.fn_log_and_raise_error(
      'script',
      'fn_get_testata_id_di_riga',
      'E_DOC_TIPO_NON_GESTITO',
      jsonb_build_object('documento', p_documento,
                         'riga_id',   p_riga_id),
      NULL::uuid,
      COALESCE(p_documento, '<null>'));
  END IF;

  -- La colonna dichiarata e' davvero quella che lega la riga alla
  -- testata di questo tipo: lo dice la sua FK, non il catalogo.
  IF NOT EXISTS (
         SELECT 1
           FROM pg_constraint c
           JOIN pg_attribute a
             ON a.attrelid = c.conrelid
            AND a.attnum   = c.conkey[1]
           JOIN pg_attribute fa
             ON fa.attrelid = c.confrelid
            AND fa.attnum   = c.confkey[1]
          WHERE c.contype   = 'f'
            AND c.conrelid  = v_relid
            AND c.confrelid = v_doc_relid
            AND cardinality(c.conkey) = 1
            AND a.attname   = v_colonna::name
            AND fa.attname  = 'id') THEN
    PERFORM script.fn_log_and_raise_error(
      'script',
      'fn_get_testata_id_di_riga',
      'E_SORG_CONF',
      jsonb_build_object('detail', 'righe_fk_column: la colonna non e'' la FK dalla tabella delle righe all''id della tabella del documento',
                         'documento', p_documento,
                         'righe_table', v_schema || '.' || v_tabella,
                         'righe_fk_column', v_colonna),
      NULL::uuid,
      v_tipo_id::text);
  END IF;

  EXECUTE format('SELECT r.%I::bigint FROM %I.%I r WHERE r.id = $1',
                 v_colonna, v_schema, v_tabella)
     INTO v_testata_id
    USING p_riga_id;

  RETURN v_testata_id;
END;
$function$

COMMENT ON FUNCTION script.fn_get_testata_id_di_riga(p_documento character varying, p_riga_id bigint)
IS 'Lettore SECURITY DEFINER della testata di una riga di documento: risponde a «di quale testata e'' questa riga?» senza passare dalla RLS delle righe. Serve ai guard montati sulle tabelle nipoti (i componenti di una riga, i rientri di una riga di reso, i legami fra righe), che hanno la FK verso la riga e non verso la testata: vendite.trgfn_doc_righe_lock_fuori_bozza a livello RIGA, script.trgfn_componenti_guard_obbligatorio, vendite.trgfn_ddt_riga_legame_guard. SECURITY DEFINER del proprietario, non di un superuser: le righe hanno RLS, e un guard che le leggesse da invoker non distinguerebbe «la riga non c''e'' piu''» (cascade) da «non la vedo», diventando fail-open per chi sta fuori perimetro; e'' la stessa ragione del gemello script.fn_get_stato_testata_documento. Risponde NULL se la riga non esiste, altrimenti l''id della sua testata. Perimetro: p_documento e'' il codice del tipo (config.sorgenti.codice_interno); la tabella delle righe e la colonna che punta alla testata sono quelle che il catalogo dichiara (righe_table, righe_fk_column, lette con config.fn_sorgente_livelli). L''elenco e'' chiuso e sta nel catalogo: nessun nome di tabella arriva dal chiamante. Il catalogo lo scrive anche l''applicazione, dal pannello di configurazione, quindi la dichiarazione non basta: la colonna si legge solo se e'' la FK, a una colonna sola, dalla tabella delle righe verso l''id della tabella del documento dello stesso tipo, altrimenti E_SORG_CONF; cosi'' i guard non risalgono alla testata di un altro documento. Un tipo che non esiste o non dichiara le righe e'' un errore di chiamante (E_DOC_TIPO_NON_GESTITO, TECNICO). Non guarda attivo: il lucchetto vale anche sul tipo spento. Un tipo nuovo entra dichiarando le sue righe nel catalogo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
