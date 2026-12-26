{% include-markdown "it/dbzero/script/manual/fn_log_error_only.md" %}
# ⚙️ Funzione `fn_log_error_only`

```sql
CREATE FUNCTION fn_log_error_only(p_area text, p_function_name text, p_error_code text, p_context jsonb, p_tx_id uuid, VARIADIC p_valori text[])
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `postgres`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_log_error_only(p_area text, p_function_name text, p_error_code text, p_context jsonb, p_tx_id uuid, VARIADIC p_valori text[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
  v_id     dbops.error_log.messaggio_errore_id%TYPE;
  v_ctx    dbops.error_log.context%TYPE := coalesce(p_context, '{}'::jsonb);
  -- text: SQL dinamico
  v_sql text;
  -- text: il tipo di current_setting, nessuna colonna lo porta
  v_dsn text;
  v_has_dblink boolean := false;
  v_has_logconn boolean := false;
  -- text[]: %TYPE non fa array
  v_vals text[] := coalesce(p_valori, ARRAY[]::text[]);
BEGIN
  -- =========================================================
  -- Scopo:
  --   Registrare errori in modo persistente anche quando la
  --   transazione chiamante viene rollbackata.
  --
  -- Regole:
  --   - usa solo connessione separata via dblink (out-of-tx)
  --   - se il canale e' acceso, e con quale stringa, lo dice
  --     script.fn_canale_log_stringa: spento o non configurato
  --     = WARNING e nessuna scrittura
  --   - non solleva eccezioni verso il chiamante
  --   - in caso di failure del canale di log emette WARNING
  --   - registra i VALORI, non la frase: la frase si ricompone
  --     alla lettura (script.fn_messaggio_errore_composto)
  --   - se il codice non e' a catalogo, il codice originale
  --     viene conservato in context->>'codice_errore_originale'
  --     e in testa ai valori, perche' e' il segnaposto di
  --     E_MESSAGGIO_NON_DEFINITO
  -- =========================================================

  IF p_tx_id IS NULL THEN
    p_tx_id := dbops.fn_get_or_create_session_tx_id();
  END IF;

  SELECT r.id INTO v_id
    FROM script.fn_messaggio_errore_riga(p_error_code) r;

  IF NOT FOUND THEN
    -- Il registro conserva solo l'id del messaggio: senza queste due
    -- righe il nome dell'errore si perderebbe per sempre.
    v_ctx  := v_ctx || jsonb_build_object('codice_errore_originale', p_error_code);
    v_vals := array_prepend(p_error_code, v_vals);

    SELECT r.id INTO v_id
      FROM script.fn_messaggio_errore_riga('E_MESSAGGIO_NON_DEFINITO') r;
  END IF;

  -- Se non abbiamo un messaggio_errore_id valido, non possiamo
  -- inserire in error_log (colonna NOT NULL). Warn e return.
  IF v_id IS NULL THEN
    RAISE WARNING 'script.fn_log_error_only: messaggio_errore_id non trovato per code=%, log non persistito.',
      p_error_code;
    RETURN;
  END IF;

  v_sql := format(
    'INSERT INTO dbops.error_log(occurred_at, area, function_name, messaggio_errore_id, context, tx_id, valori)
     VALUES (now(), %L, %L, %s, %L::jsonb, %L::uuid, %L::text[])',
    p_area,
    p_function_name,
    v_id::text,
    v_ctx::text,
    p_tx_id::text,
    v_vals::text
  );

  SELECT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'dblink')
    INTO v_has_dblink;

  IF NOT v_has_dblink THEN
    RAISE WARNING 'script.fn_log_error_only: estensione dblink non disponibile, log non persistito (code=%).',
      p_error_code;
    RETURN;
  END IF;

  -- Il canale: acceso, e con quale stringa, lo dice il building
  -- block (interruttore e precedenza fra le due GUC stanno li').
  v_dsn := script.fn_canale_log_stringa();

  IF v_dsn IS NULL THEN
    RAISE WARNING 'script.fn_log_error_only: canale di log spento (myapp.log_with_dblink = off) o non configurato, log non persistito (code=%).',
      p_error_code;
    RETURN;
  END IF;

  BEGIN
    PERFORM dblink_exec(v_dsn, v_sql, true);
    RETURN;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'script.fn_log_error_only: dblink_exec DSN fallita (code=%): %',
      p_error_code, SQLERRM;
  END;

  BEGIN
    PERFORM script.fn_ensure_logconn();
  EXCEPTION WHEN OTHERS THEN
    NULL;
  END;

  BEGIN
    WITH conns AS (
      SELECT unnest(dblink_get_connections()) AS name
    )
    SELECT EXISTS (SELECT 1 FROM conns WHERE name = 'logconn')
      INTO v_has_logconn;
  EXCEPTION WHEN OTHERS THEN
    v_has_logconn := false;
  END;

  IF v_has_logconn THEN
    BEGIN
      PERFORM dblink_exec('logconn', v_sql, true);
      RETURN;
    EXCEPTION WHEN OTHERS THEN
      RAISE WARNING 'script.fn_log_error_only: dblink_exec logconn fallita (code=%): %',
        p_error_code, SQLERRM;
    END;
  END IF;

  RAISE WARNING 'script.fn_log_error_only: nessuna connessione dblink valida, log non persistito (code=%).',
    p_error_code;
END;
$function$

COMMENT ON FUNCTION script.fn_log_error_only(p_area text, p_function_name text, p_error_code text, p_context jsonb, p_tx_id uuid, VARIADIC p_valori text[])
IS 'Registra un errore in dbops.error_log su una connessione dblink separata (fuori transazione), cosi'' che sopravviva al rollback del chiamante; non solleva mai. La riga porta l''id del messaggio e i valori dei segnaposto, non la frase: la ricompone alla lettura script.fn_messaggio_errore_composto. Se il canale di log e'' acceso, e con quale stringa, lo dice script.fn_canale_log_stringa: spento o non configurato, un WARNING e nessuna scrittura. Se il codice non e'' a catalogo la riga punta a E_MESSAGGIO_NON_DEFINITO, e il codice originale resta in context->>''codice_errore_originale'' e in testa ai valori. SECURITY DEFINER di postgres, perche'' dblink rifiuta a un non-superuser una connessione senza password.';
```

</div>

---
{% include-markdown "signature-core.md" %}
