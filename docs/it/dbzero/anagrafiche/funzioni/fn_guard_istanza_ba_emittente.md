{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_istanza_ba_emittente.md" %}
# ⚙️ Funzione `fn_guard_istanza_ba_emittente`

```sql
CREATE FUNCTION fn_guard_istanza_ba_emittente(p_billing_account_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_istanza_ba_emittente(p_billing_account_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_istanza_id  anagrafiche.billing_account.istanza_utility_id%TYPE;
    v_ba_codice   anagrafiche.billing_account.codice%TYPE;
    v_ist_codice  anagrafiche.istanze_utilities.codice%TYPE;
    r             record;
    v_motivo      jsonb;  -- un motivo: nessuna colonna
BEGIN
    -- ⚠️ SECURITY DEFINER: legge anagrafiche.billing_account,
    --   che ha la RLS. Da SECURITY INVOKER un fratello di un
    --   altro emittente sarebbe INVISIBILE, e il guard direbbe
    --   «a posto» proprio nel caso che deve bloccare.
    IF p_billing_account_id IS NULL THEN
        RETURN;
    END IF;

    SELECT ba.istanza_utility_id, ba.codice, iu.codice
      INTO v_istanza_id, v_ba_codice, v_ist_codice
      FROM anagrafiche.billing_account ba
      JOIN anagrafiche.istanze_utilities iu ON iu.id = ba.istanza_utility_id
     WHERE ba.id = p_billing_account_id;

    -- BA inesistente (cancellato nella stessa transazione):
    -- non e' compito di questo guard.
    IF NOT FOUND THEN
        RETURN;
    END IF;

    -- I FRATELLI di istanza: tutti gli altri BA della stessa
    -- istanza, uno per utility (uq_billing_instance_utility).
    FOR r IN
        SELECT ba.id, ba.codice
          FROM anagrafiche.billing_account ba
         WHERE ba.istanza_utility_id = v_istanza_id
           AND ba.id <> p_billing_account_id
         ORDER BY ba.id
    LOOP
        IF NOT anagrafiche.fn_check_ba_coppia_emittente_omogenea(
                 p_billing_account_id, r.id) THEN
            -- Il codice dell'altro conto lo legge chi lo vede.
            v_motivo := jsonb_build_object(
                'codice',    'E_ISTANZA_EMITTENTI_DIVERSI',
                'dettaglio', jsonb_build_object(
                    'billing_account_id',       p_billing_account_id,
                    'altro_billing_account_id', r.id,
                    'istanza_utility_id',       v_istanza_id,
                    'emittente_sr',             anagrafiche.fn_get_emittente_fiscale_id(p_billing_account_id),
                    'emittente_sr_altro',       anagrafiche.fn_get_emittente_fiscale_id(r.id)),
                'valori',    jsonb_build_array(v_ba_codice, r.codice, v_ist_codice));
            IF NOT script.fn_scope_ef_via(
                        script.fn_utente_di_sessione('anagrafiche.fn_guard_istanza_ba_emittente'), 'soggetto_ruolo',
                        script.fn_get_ba_emittente_sr_id_installazione(r.id)) THEN
                v_motivo := script.fn_motivo_fuori_perimetro(v_motivo);
            END IF;
            PERFORM script.fn_raise_primo_motivo_se_presente(
                'anagrafiche', 'fn_guard_istanza_ba_emittente',
                jsonb_build_array(v_motivo),
                NULL,
                NULL::uuid,
                jsonb_build_object('bersaglio', jsonb_build_array(
                    jsonb_build_object('tipo', 'ISTANZA_UTILITY', 'id', v_istanza_id::text))));
        END IF;
    END LOOP;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_istanza_ba_emittente(p_billing_account_id bigint)
IS 'Guard fail-fast: il billing account indicato e'' della stessa azienda di tutti gli altri billing account della sua istanza (un''istanza ha billing account di un''azienda sola, cosi'' la regola di perimetro «un''istanza e'' dell''azienda del suo billing account» ha una risposta sola). Solleva E_ISTANZA_EMITTENTI_DIVERSI coi codici dei due billing account e dell''istanza; se l''altro billing account è di un''azienda fuori dal perimetro di chi agisce, il motivo passa da script.fn_motivo_fuori_perimetro, e un operatore legge E_MODIFICA_RISERVATA_AMMINISTRATORE. Gemello di anagrafiche.fn_guard_albero_ba_emittente (padre e figli), con la stessa check, anagrafiche.fn_check_ba_coppia_emittente_omogenea. Billing account inesistente: niente da presidiare. SECURITY DEFINER perche'' legge billing_account, che ha la RLS. Lo chiamano anagrafiche.trgfn_billing_account_guard_istanza_emittente (alla nascita del billing account) e anagrafiche.trgfn_efba_guard_istanza_emittente (quando il collegamento nasce o cambia azienda). Il rifiuto porta come bersaglio l''istanza: e'' l''oggetto che chi agisce sta modificando, mai quello di un''altra azienda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
