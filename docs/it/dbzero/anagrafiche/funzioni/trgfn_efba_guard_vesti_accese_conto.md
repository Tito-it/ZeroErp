{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_efba_guard_vesti_accese_conto.md" %}
# ⚙️ Funzione `trgfn_efba_guard_vesti_accese_conto`

```sql
CREATE FUNCTION trgfn_efba_guard_vesti_accese_conto()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_efba_guard_vesti_accese_conto()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_soggetto_ruolo_id anagrafiche.billing_account.soggetto_ruolo_id%TYPE;
    v_veste_id          anagrafiche.identita_digitali.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il collegamento del conto OLD.billing_account_id che
    --   lascia l'azienda OLD.emittente_soggetto_ruolo_id non
    --   lascia li' una veste CLIENTE accesa del ruolo del conto
    --   senza conti.
    --
    -- Regole:
    --   - differito: conti e vesti si leggono a fine
    --     transazione;
    --   - la veste spenta o revocata non conta: la giudica il
    --     guard della veste quando si riaccende;
    --   - E_VESTE_AZIENDA_SENZA_CONTO, campo
    --     emittente_soggetto_ruolo_id.
    -- =========================================================
    SELECT ba.soggetto_ruolo_id
      INTO v_soggetto_ruolo_id
      FROM anagrafiche.billing_account ba
     WHERE ba.id = OLD.billing_account_id;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    IF cardinality(script.fn_conti_soggetto_ruolo_azienda(
           v_soggetto_ruolo_id, OLD.emittente_soggetto_ruolo_id)) > 0 THEN
        RETURN NULL;
    END IF;

    SELECT idg.id
      INTO v_veste_id
      FROM anagrafiche.identita_digitali idg
     WHERE idg.soggetto_ruolo_id = v_soggetto_ruolo_id
       AND idg.ruolo_applicativo = 'CLIENTE'
       AND idg.emittente_soggetto_ruolo_id = OLD.emittente_soggetto_ruolo_id
       AND idg.attivo
     ORDER BY idg.id
     LIMIT 1;

    IF FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_VESTE_AZIENDA_SENZA_CONTO',
            jsonb_build_object(
                'campo', 'emittente_soggetto_ruolo_id',
                'table', TG_TABLE_NAME,
                'billing_account_id', OLD.billing_account_id,
                'identita_id', v_veste_id,
                'soggetto_ruolo_id', v_soggetto_ruolo_id,
                'emittente_soggetto_ruolo_id', OLD.emittente_soggetto_ruolo_id
            ),
            NULL::uuid,
            v_soggetto_ruolo_id::text,
            OLD.emittente_soggetto_ruolo_id::text
        );
    END IF;

    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_efba_guard_vesti_accese_conto()
IS 'Guard differito di anagrafiche.emittenti_fiscali_billing_account: il collegamento di un billing account che passa a un''altra azienda non lascia sull''azienda di prima una veste CLIENTE accesa del ruolo del conto senza conti (script.fn_conti_soggetto_ruolo_azienda): E_VESTE_AZIENDA_SENZA_CONTO col campo emittente_soggetto_ruolo_id, lo stesso rifiuto del guard della veste. Una veste spenta o revocata non lo ferma: la ferma anagrafiche.trgfn_identita_digitali_guard_conto_azienda quando si riaccende. La riga predefinita non si giudica: spostarla non cambia l''azienda di nessun cliente. Differito: conti e vesti si leggono a fine transazione. SECURITY DEFINER, search_path fissato: le vesti stanno sotto la row level security, e non vederle vorrebbe dire tacere.';
```

</div>

---
{% include-markdown "signature-core.md" %}
