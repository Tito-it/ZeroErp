{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_istanza_conto_gia_presente.md" %}
# ⚙️ Funzione `fn_guard_istanza_conto_gia_presente`

```sql
CREATE FUNCTION fn_guard_istanza_conto_gia_presente(p_istanza_utility_id bigint, p_utility_id integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_istanza_conto_gia_presente(p_istanza_utility_id bigint, p_utility_id integer)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_ba_id     anagrafiche.billing_account.id%TYPE;
    v_ba_codice anagrafiche.billing_account.codice%TYPE;
    v_istanza   anagrafiche.istanze_utilities.codice%TYPE;
    v_motivo    jsonb;  -- un motivo: nessuna colonna
BEGIN
    -- Scopo: un'istanza ha un solo billing account per utility. Lo dice prima di
    --   uq_billing_instance_utility, che resta per le scritture contemporanee.
    -- SECURITY DEFINER: il conto di un'altra azienda, invisibile sotto la RLS,
    --   occupa la coppia come uno visibile.
    SELECT ba.id, ba.codice, iu.codice
      INTO v_ba_id, v_ba_codice, v_istanza
      FROM anagrafiche.billing_account ba
      JOIN anagrafiche.istanze_utilities iu ON iu.id = ba.istanza_utility_id
     WHERE ba.istanza_utility_id = p_istanza_utility_id
       AND ba.utility_id = p_utility_id;
    IF NOT FOUND THEN
        RETURN;
    END IF;

    v_motivo := jsonb_build_object(
        'codice',    'E_ISTANZA_CONTO_GIA_PRESENTE',
        'dettaglio', jsonb_build_object(
            'campo',              'istanza_utility_id',
            'istanza_utility_id', p_istanza_utility_id,
            'utility_id',         p_utility_id,
            'billing_account_id', v_ba_id),
        'valori',    jsonb_build_array(v_istanza, v_ba_codice));
    -- Che il conto c'e' lo legge chi lo vede.
    IF NOT script.fn_scope_ef_via(
                       script.fn_utente_di_sessione('anagrafiche.fn_guard_istanza_conto_gia_presente'), 'soggetto_ruolo',
                       script.fn_get_ba_emittente_sr_id_installazione(v_ba_id)) THEN
        v_motivo := script.fn_motivo_fuori_perimetro(v_motivo);
    END IF;
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche',
        'anagrafiche.fn_guard_istanza_conto_gia_presente',
        jsonb_build_array(v_motivo),
        'istanza_utility_id',
        NULL::uuid,
        jsonb_build_object('bersaglio', jsonb_build_array(
            jsonb_build_object('tipo', 'ISTANZA_UTILITY', 'id', p_istanza_utility_id::text))));
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_istanza_conto_gia_presente(p_istanza_utility_id bigint, p_utility_id integer)
IS 'Guard: un''istanza ha un solo billing account per utility. Se la coppia ne ha già uno solleva E_ISTANZA_CONTO_GIA_PRESENTE sul campo istanza_utility_id, coi codici dell''istanza e del conto da indicare; se il conto è di un''azienda fuori dal perimetro di chi agisce, il motivo passa da script.fn_motivo_fuori_perimetro, e un operatore legge E_MODIFICA_RISERVATA_AMMINISTRATORE. Parla prima del vincolo uq_billing_instance_utility, che resta per due scritture contemporanee. SECURITY DEFINER: legge anagrafiche.billing_account, che ha la RLS. Lo chiama anagrafiche.trgfn_billing_account_guard_conto_gia_presente. Il rifiuto porta come bersaglio l''istanza: e'' l''oggetto che chi agisce sta modificando, mai quello di un''altra azienda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
