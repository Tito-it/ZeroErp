# ⚙️ Funzione `fn_trigger_lettura_ammessa`

```sql
CREATE FUNCTION fn_trigger_lettura_ammessa(p_chi text, p_tabella oid, p_trigger name, p_funzioni text[], p_che_cosa text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_trigger_lettura_ammessa(p_chi text, p_tabella oid, p_trigger name, p_funzioni text[], p_che_cosa text)
 RETURNS TABLE(funzione name, tgargs bytea)
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_funzione     pg_catalog.pg_proc.proname%TYPE;
    v_schema_fn    pg_catalog.pg_namespace.nspname%TYPE;
    v_tgargs       pg_catalog.pg_trigger.tgargs%TYPE;
    v_proprietario pg_catalog.pg_class.relowner%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il controllo che una lettura «con gli occhi del
    --   proprietario» fa prima di leggere: il trigger e' uno di
    --   quelli per cui la lettura esiste, e la sua tabella e' del
    --   proprietario. Restituisce la funzione e gli argomenti del
    --   montaggio.
    --
    -- Uso (dalla lettura SECURITY DEFINER):
    --   SELECT * INTO v_m FROM dbops.fn_trigger_lettura_ammessa(
    --       v_chi, p_tabella, p_trigger,
    --       ARRAY['dbops.trgfn_…'], 'un trigger …');
    --
    -- Solleva E_DBOPS_CHIAMATA_NON_VALIDA (a nome di p_chi):
    --   - il trigger non c'e' o non e' montato con una delle
    --     funzioni ammesse;
    --   - chi esegue non ha il ruolo del proprietario della tabella.
    -- =========================================================

    SELECT p.proname, n.nspname, t.tgargs, c.relowner
      INTO v_funzione, v_schema_fn, v_tgargs, v_proprietario
      FROM pg_catalog.pg_trigger t
      JOIN pg_catalog.pg_proc p      ON p.oid = t.tgfoid
      JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      JOIN pg_catalog.pg_class c     ON c.oid = t.tgrelid
     WHERE t.tgrelid = p_tabella
       AND t.tgname  = p_trigger;

    IF v_funzione IS NULL
       OR NOT (v_schema_fn || '.' || v_funzione) = ANY (COALESCE(p_funzioni, ARRAY[]::text[])) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('campo', 'p_trigger',
                               'tabella', p_tabella::text, 'trigger', p_trigger),
            NULL::uuid,
            p_chi, format('%s su %s non e'' %s', p_trigger, p_tabella, p_che_cosa));
    END IF;

    -- Gli argomenti li ha scritti chi possiede la tabella: solo cosi'
    -- si possono eseguire con gli occhi del proprietario.
    IF NOT pg_catalog.pg_has_role(current_user, v_proprietario, 'USAGE') THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('campo', 'p_tabella', 'tabella', p_tabella::text,
                               'proprietario', pg_catalog.pg_get_userbyid(v_proprietario)),
            NULL::uuid,
            p_chi, format('la tabella %s non e'' del proprietario del database', p_tabella));
    END IF;

    RETURN QUERY SELECT v_funzione, v_tgargs;
END
$function$

COMMENT ON FUNCTION dbops.fn_trigger_lettura_ammessa(p_chi text, p_tabella oid, p_trigger name, p_funzioni text[], p_che_cosa text)
IS 'Il controllo che una lettura con gli occhi del proprietario (una funzione SECURITY DEFINER chiamata da un trigger) fa prima di leggere: il trigger (tabella e nome) e'' montato con una delle funzioni ammesse (p_funzioni, nella forma schema.funzione), e chi esegue ha il ruolo del proprietario della tabella, perche'' gli argomenti del montaggio li ha scritti chi possiede la tabella. Restituisce la funzione e gli argomenti (tgargs) del montaggio. Altrimenti solleva E_DBOPS_CHIAMATA_NON_VALIDA a nome di p_chi; p_che_cosa completa la frase («un trigger require ATTIVO»). SECURITY INVOKER di proposito: deve vedere il current_user della DEFINER che la chiama; chiamata dall''applicazione, la tabella non e'' sua e solleva. La usano dbops.fn_trigger_padre_stato, dbops.fn_trigger_padre_stato_via_ponte, dbops.fn_trigger_figlie_presenti e dbops.fn_trigger_padri_mancanti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
