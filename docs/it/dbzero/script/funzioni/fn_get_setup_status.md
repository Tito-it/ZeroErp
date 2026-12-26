{% include-markdown "it/dbzero/script/manual/fn_get_setup_status.md" %}
# ⚙️ Funzione `fn_get_setup_status`

```sql
CREATE FUNCTION fn_get_setup_status()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_setup_status()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_result jsonb;  -- oggetto composto qui: nessuna colonna dietro
BEGIN
    -- =========================================================
    -- Scopo:
    --   Stato di setup operatore-emittente per il banner di
    --   amministrazione (pattern advise, don't enforce).
    --
    -- Regole:
    --   - operatore = veste OPERATORE utilizzabile oggi
    --     (script.fn_veste_utilizzabile), account acceso;
    --   - admin globale = super admin senza azienda;
    --   - da assegnare = le persone di
    --     dbops.vw_operatori_senza_emittente, sede unica: non e'
    --     totali meno assegnati, perche' un admin globale non e'
    --     da assegnare.
    -- =========================================================

    WITH sub_emittenti AS (
        SELECT COUNT(*)::bigint AS emittenti_attivi
          FROM anagrafiche.emittenti_fiscali
         WHERE attivo = true
    ),
    sub_op AS (
        SELECT
            COUNT(*)::bigint AS operatori_totali,
            COUNT(*) FILTER (WHERE uef.auth_user_id IS NOT NULL)::bigint
                AS operatori_assegnati,
            COUNT(*) FILTER (
                WHERE uef.auth_user_id IS NULL
                  AND script.fn_is_super_admin(id.auth_user_id)
            )::bigint AS operatori_admin_globali
          FROM anagrafiche.identita_digitali id
          JOIN django.auth_user au
            ON au.id = id.auth_user_id
          LEFT JOIN config.user_emittenti_fiscali uef
            ON uef.auth_user_id = id.auth_user_id
         WHERE id.ruolo_applicativo = 'OPERATORE'
           AND script.fn_veste_utilizzabile(id.id)
           AND au.is_active = true
    ),
    sub_da_assegnare AS (
        SELECT COUNT(DISTINCT v.auth_user_id)::bigint AS operatori_non_assegnati
          FROM dbops.vw_operatori_senza_emittente v
    )
    SELECT jsonb_build_object(
        'emittenti_attivi',         sub_emittenti.emittenti_attivi,
        'operatori_totali',         sub_op.operatori_totali,
        'operatori_assegnati',      sub_op.operatori_assegnati,
        'operatori_admin_globali',  sub_op.operatori_admin_globali,
        'operatori_non_assegnati',  sub_da_assegnare.operatori_non_assegnati
    )
      INTO v_result
      FROM sub_emittenti, sub_op, sub_da_assegnare;

    RETURN v_result;
END
$function$

COMMENT ON FUNCTION script.fn_get_setup_status()
IS 'Stato di setup fra operatori e aziende in un solo jsonb, per il banner di amministrazione: emittenti_attivi, operatori_totali (le vesti OPERATORE utilizzabili oggi, script.fn_veste_utilizzabile, con l''account acceso), operatori_assegnati (quelle con un''azienda in config.user_emittenti_fiscali), operatori_admin_globali (super admin senza azienda) e operatori_non_assegnati, le persone di dbops.vw_operatori_senza_emittente. Un admin globale non e'' da assegnare: per questo l''ultimo numero non e'' totali meno assegnati.';
```

</div>

---
{% include-markdown "signature-core.md" %}
