{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_ba_reseller_azienda.md" %}
# ⚙️ Funzione `fn_guard_ba_reseller_azienda`

```sql
CREATE FUNCTION fn_guard_ba_reseller_azienda(p_billing_account_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_ba_reseller_azienda(p_billing_account_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_ba_codice          anagrafiche.billing_account.codice%TYPE;
    v_reseller_id        anagrafiche.billing_account.reseller_id%TYPE;
    v_reseller_azienda   anagrafiche.resellers.emittente_soggetto_ruolo_id%TYPE;
    v_ba_azienda         anagrafiche.emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il reseller di un billing account e' della sua azienda
    --   (D-R-15). E_BA_RESELLER_ALTRA_AZIENDA col codice del
    --   billing account; il reseller dell'altra azienda non si
    --   nomina, perche' chi scrive non lo vede.
    --
    -- Regole:
    --   - billing account inesistente o senza reseller: niente;
    --   - l'azienda del billing account e' quella del suo
    --     collegamento, per l'installazione
    --     (script.fn_get_ba_emittente_sr_id_installazione): la
    --     risposta non dipende da chi agisce;
    --   - SECURITY DEFINER: il reseller e il collegamento si
    --     leggono fuori dalla row level security.
    -- =========================================================
    SELECT ba.codice, ba.reseller_id, r.emittente_soggetto_ruolo_id
      INTO v_ba_codice, v_reseller_id, v_reseller_azienda
      FROM anagrafiche.billing_account ba
      JOIN anagrafiche.resellers r ON r.id = ba.reseller_id
     WHERE ba.id = p_billing_account_id;

    IF NOT FOUND THEN
        RETURN;
    END IF;

    v_ba_azienda := script.fn_get_ba_emittente_sr_id_installazione(p_billing_account_id);

    IF v_ba_azienda IS DISTINCT FROM v_reseller_azienda THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_guard_ba_reseller_azienda',
            'E_BA_RESELLER_ALTRA_AZIENDA',
            jsonb_build_object(
                'billing_account_id', p_billing_account_id,
                'reseller_id',        v_reseller_id,
                'campo',              'reseller_id'),
            NULL::uuid,
            v_ba_codice::text);
    END IF;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_ba_reseller_azienda(p_billing_account_id bigint)
IS 'Guard: il reseller di un billing account (anagrafiche.billing_account.reseller_id) e'' della sua azienda, cioe'' la riga di anagrafiche.resellers ha emittente_soggetto_ruolo_id uguale all''azienda del collegamento del billing account (script.fn_get_ba_emittente_sr_id_installazione, che non guarda chi agisce). Rifiuto: E_BA_RESELLER_ALTRA_AZIENDA, campo reseller_id, col codice del billing account; il reseller dell''altra azienda non entra nella frase. Billing account inesistente o senza reseller: niente. Lo chiama il trigger differito anagrafiche.trgfn_guard_ba_reseller_azienda, montato sul billing account (il reseller dato o cambiato) e sul suo collegamento d''azienda (il billing account che cambia azienda): l''azienda di un billing account nuovo si conosce al COMMIT. SECURITY DEFINER: legge il reseller e il collegamento fuori dalla row level security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
