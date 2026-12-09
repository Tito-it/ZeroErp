{% include-markdown "it/dbzero/magazzino/manual/trgfn_documento_interno_guard_stato_strada.md" %}
# ⚙️ Funzione `trgfn_documento_interno_guard_stato_strada`

```sql
CREATE FUNCTION trgfn_documento_interno_guard_stato_strada()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.trgfn_documento_interno_guard_stato_strada()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: i due rifiuti di stato e di strada dei documenti interni di
--   magazzino (inventari, rettifiche, trasferimenti):
--   - il DELETE solo in DRAFT (E_MAG_DOCUMENTO_NON_ELIMINABILE);
--   - POSTED solo dall'operazione, dentro un verbo
--     (E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE).
--   Fase a05: da CONFIRM si torna in DRAFT, e la porta POSTED dice la
--   strada. Parlano prima della chiave inesistente (a09) e della matrice
--   delle transizioni (a10, magazzino.trgfn_documento_interno_guard_transizione):
--   chi scrive POSTED fuori dall'operazione riceve la strada, anche se
--   dallo stato di partenza la transizione non e' ammessa.
-- TG_ARGV = (colonna di stato, nome della GUC di posting).
DECLARE
    v_col_stato    text := TG_ARGV[0];
    v_guc          text := TG_ARGV[1];
    v_old          text;
    v_new          text;
    v_guc_valore   text;
    v_dentro_verbo boolean;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_old := to_jsonb(OLD) ->> v_col_stato;
        IF v_old <> 'DRAFT' THEN
            PERFORM script.fn_log_and_raise_error(
                'magazzino', 'magazzino.trgfn_documento_interno_guard_stato_strada',
                'E_MAG_DOCUMENTO_NON_ELIMINABILE',
                jsonb_build_object('detail', 'DELETE di un documento interno non in DRAFT',
                                   'tabella', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                                   'documento_id', OLD.id, 'stato', v_old),
                NULL::uuid,
                v_old);
        END IF;
        RETURN OLD;
    END IF;

    v_old := to_jsonb(OLD) ->> v_col_stato;
    v_new := to_jsonb(NEW) ->> v_col_stato;
    IF v_new IS NOT DISTINCT FROM v_old OR v_new IS DISTINCT FROM 'POSTED' THEN
        RETURN NEW;
    END IF;

    -- La porta POSTED: la GUC porta NEW.id (quale operazione, quale
    --   documento) E chi esegue e' il proprietario della tabella (un verbo
    --   DEFINER, non l'app che accende la GUC da se').
    v_guc_valore   := current_setting(v_guc, true);
    v_dentro_verbo := script.fn_is_proprietario_tabella(TG_RELID);
    IF v_guc_valore IS DISTINCT FROM NEW.id::text OR NOT v_dentro_verbo THEN
        PERFORM script.fn_log_and_raise_error(
            'magazzino', 'magazzino.trgfn_documento_interno_guard_stato_strada',
            'E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE',
            jsonb_build_object('detail', 'POSTED senza la GUC dell''operazione o fuori da un verbo',
                               'tabella', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'documento_id', NEW.id, 'guc', v_guc,
                               'guc_valore', v_guc_valore,
                               'dentro_verbo', v_dentro_verbo,
                               'db_user', current_user),
            NULL::uuid,
            NEW.id::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION magazzino.trgfn_documento_interno_guard_stato_strada()
IS 'Guard di famiglia dei documenti interni di magazzino (inventari, rettifiche, trasferimenti), fase a05: il DELETE solo in DRAFT (E_MAG_DOCUMENTO_NON_ELIMINABILE) e POSTED solo dall''operazione (E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE). La porta POSTED chiede le DUE condizioni: la GUC porta NEW.id (quale operazione, quale documento) E chi esegue e'' il proprietario della tabella, script.fn_is_proprietario_tabella(TG_RELID) (un verbo DEFINER, non l''app che accende la GUC da se''). Monta su BEFORE DELETE OR UPDATE OF <colonna stato> con TG_ARGV = (colonna di stato, nome della GUC di posting). Parla prima della matrice delle transizioni (magazzino.trgfn_documento_interno_guard_transizione, a10): la strada prima del valore.';
```

</div>

---
{% include-markdown "signature-core.md" %}
