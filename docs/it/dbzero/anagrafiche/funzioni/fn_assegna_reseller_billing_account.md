{% include-markdown "it/dbzero/anagrafiche/manual/fn_assegna_reseller_billing_account.md" %}
# ⚙️ Funzione `fn_assegna_reseller_billing_account`

```sql
CREATE FUNCTION fn_assegna_reseller_billing_account(p_billing_account_id bigint, p_reseller_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_assegna_reseller_billing_account(p_billing_account_id bigint, p_reseller_soggetto_ruolo_id bigint)
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_radice_id anagrafiche.billing_account.id%TYPE;
    -- quante righe ha scritto l'UPDATE: nessuna colonna dietro
    v_scritti   integer;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dare il reseller p_reseller_soggetto_ruolo_id (NULL:
    --   toglierlo) alla famiglia del billing account: il padre,
    --   o lui se non ne ha, e tutti i figli, in una sola
    --   istruzione. Ritorna quanti billing account ha scritto
    --   (0 se la famiglia ha gia' quel reseller).
    --
    -- Regole:
    --   - billing account mancante o non positivo:
    --     E_SCRIPT_CHIAMATA_NON_VALIDA; che non si vede:
    --     E_BILLING_ACCOUNT_NOT_FOUND;
    --   - il resto lo dicono i trigger di billing_account.
    -- =========================================================
    IF p_billing_account_id IS NULL OR p_billing_account_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_assegna_reseller_billing_account',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('billing_account_id', p_billing_account_id),
            NULL::uuid,
            'anagrafiche.fn_assegna_reseller_billing_account',
            'billing account mancante');
    END IF;

    SELECT COALESCE(ba.parent_account_id, ba.id)
      INTO v_radice_id
      FROM anagrafiche.billing_account ba
     WHERE ba.id = p_billing_account_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_assegna_reseller_billing_account',
            'E_BILLING_ACCOUNT_NOT_FOUND',
            jsonb_build_object('billing_account_id', p_billing_account_id),
            NULL::uuid,
            p_billing_account_id::text);
    END IF;

    -- Padre e figli insieme: il guard della famiglia, AFTER, li
    -- giudica a istruzione finita.
    UPDATE anagrafiche.billing_account ba
       SET reseller_soggetto_ruolo_id = p_reseller_soggetto_ruolo_id
     WHERE (ba.id = v_radice_id OR ba.parent_account_id = v_radice_id)
       AND ba.reseller_soggetto_ruolo_id IS DISTINCT FROM p_reseller_soggetto_ruolo_id;

    GET DIAGNOSTICS v_scritti = ROW_COUNT;
    RETURN v_scritti;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_assegna_reseller_billing_account(p_billing_account_id bigint, p_reseller_soggetto_ruolo_id bigint)
IS 'Madre: da'' il reseller p_reseller_soggetto_ruolo_id (NULL: lo toglie) alla famiglia del billing account p_billing_account_id, cioe'' al padre (o a lui, se non ne ha) e a tutti i figli, in una sola istruzione: il guard della famiglia (anagrafiche.fn_guard_albero_ba_reseller) li giudica insieme. Ritorna quanti billing account ha scritto (0 se avevano gia'' quel reseller). Un billing account con documenti non cambia reseller (E_BA_RESELLER_CON_STORIA); un reseller ritirato non si da'' (E_CATALOGO_OBSOLETO_NUOVA_ISTANZA), uno spento nemmeno (E_ATTIVO_PADRE_NON_ATTIVO, al commit). Billing account mancante: E_SCRIPT_CHIAMATA_NON_VALIDA; che chi agisce non vede: E_BILLING_ACCOUNT_NOT_FOUND. Un membro della famiglia fuori dal perimetro di chi agisce non si scrive, e il guard della famiglia rifiuta. Non controlla il permesso (dominio anagrafiche). INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
