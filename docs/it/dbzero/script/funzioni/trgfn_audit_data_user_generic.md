{% include-markdown "it/dbzero/script/manual/trgfn_audit_data_user_generic.md" %}
# ⚙️ Funzione `trgfn_audit_data_user_generic`

```sql
CREATE FUNCTION trgfn_audit_data_user_generic()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_audit_data_user_generic()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  -- =========================================================
  -- Scopo:
  --   Audit automatico su INSERT e UPDATE.
  --   Chi scrive lo dice script.fn_nome_utente_di_sessione: la GUC
  --   app.jwt_user del backend, altrimenti l'utente di connessione
  --   (script, cron, psql, un verbo DEFINER chiamato senza GUC).
  --
  -- Regole:
  --   - INSERT: imposta user_insert + data_update/user_update
  --   - UPDATE: imposta solo data_update/user_update
  --   - current_setting(..., true): no errore se GUC assente
  -- =========================================================

  IF TG_OP = 'INSERT' THEN
    NEW.user_insert := script.fn_nome_utente_di_sessione();
  END IF;

  NEW.data_update := CURRENT_TIMESTAMP;
  NEW.user_update := script.fn_nome_utente_di_sessione();
  RETURN NEW;
END
$function$

COMMENT ON FUNCTION script.trgfn_audit_data_user_generic()
IS 'Audit di chi e quando, su INSERT e UPDATE: all''INSERT scrive user_insert, a ogni scrittura data_update e user_update. Il nome viene da script.fn_nome_utente_di_sessione (la GUC app.jwt_user del backend, altrimenti l''utente di connessione). Lo monta l''automazione AUDIT_UPDATE (dbops.fn_run_automations_audit_update) sulle tabelle che hanno le colonne.';
```

</div>

---
{% include-markdown "signature-core.md" %}
