{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_sync_auth_user_active.md" %}
# ⚙️ Funzione `trgfn_soggetti_sync_auth_user_active`

```sql
CREATE FUNCTION trgfn_soggetti_sync_auth_user_active()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_sync_auth_user_active()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_auth_user_id anagrafiche.identita_digitali.auth_user_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: dopo lo spegnimento o la riaccensione del soggetto,
    --   allinea auth_user.is_active di ogni credenziale con una veste
    --   su un ruolo del soggetto: «il soggetto e' attivo» e' una
    --   condizione di script.fn_veste_utilizzabile.
    -- =========================================================
    FOR v_auth_user_id IN
        SELECT DISTINCT idg.auth_user_id
          FROM anagrafiche.identita_digitali idg
          JOIN anagrafiche.soggetti_ruoli sr ON sr.id = idg.soggetto_ruolo_id
         WHERE sr.soggetto_id = NEW.id
         ORDER BY idg.auth_user_id
    LOOP
        PERFORM anagrafiche.fn_sync_auth_user_is_active(v_auth_user_id);
    END LOOP;

    RETURN NULL;  -- AFTER: ritorno ignorato
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_sync_auth_user_active()
IS 'Dopo lo spegnimento o la riaccensione di un soggetto, riallinea con anagrafiche.fn_sync_auth_user_is_active ogni credenziale che ha una veste su un ruolo del soggetto, in qualunque azienda: il soggetto attivo e'' una condizione di script.fn_veste_utilizzabile. Non scrive anagrafiche.soggetti. SECURITY DEFINER: le vesti sono sotto la row level security dello scope emittente, e le credenziali da riallineare sono tutte.';
```

</div>

---
{% include-markdown "signature-core.md" %}
