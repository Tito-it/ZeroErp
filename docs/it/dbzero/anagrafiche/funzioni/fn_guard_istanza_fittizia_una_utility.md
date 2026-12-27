{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_istanza_fittizia_una_utility.md" %}
# ⚙️ Funzione `fn_guard_istanza_fittizia_una_utility`

```sql
CREATE FUNCTION fn_guard_istanza_fittizia_una_utility(p_istanza_utility_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_istanza_fittizia_una_utility(p_istanza_utility_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_codice   anagrafiche.istanze_utilities.codice%TYPE;
    v_fittizia anagrafiche.istanze_utilities.fittizia%TYPE;
    v_motivo   jsonb;  -- un motivo: nessuna colonna
BEGIN
    IF p_istanza_utility_id IS NULL THEN
        RETURN;
    END IF;

    SELECT iu.codice, iu.fittizia
      INTO v_codice, v_fittizia
      FROM anagrafiche.istanze_utilities iu
     WHERE iu.id = p_istanza_utility_id;

    -- Istanza vera, o che non c'e': niente da presidiare.
    IF NOT COALESCE(v_fittizia, false) THEN
        RETURN;
    END IF;

    -- ⚠️ SECURITY DEFINER: un billing account di un'altra
    --   azienda, invisibile sotto la RLS, conta lo stesso.
    IF (SELECT count(DISTINCT ba.utility_id)
          FROM anagrafiche.billing_account ba
         WHERE ba.istanza_utility_id = p_istanza_utility_id) > 1 THEN
        v_motivo := jsonb_build_object(
            'codice',    'E_ISTANZA_FITTIZIA_PIU_UTILITY',
            'dettaglio', jsonb_build_object('istanza_utility_id', p_istanza_utility_id),
            'valori',    jsonb_build_array(v_codice));
        -- Che l'istanza ha gia' un servizio lo legge chi vede tutti i suoi conti.
        IF EXISTS (
               SELECT 1
                 FROM anagrafiche.billing_account ba
                WHERE ba.istanza_utility_id = p_istanza_utility_id
                  AND NOT script.fn_scope_ef_via(
                              script.fn_utente_di_sessione('anagrafiche.fn_guard_istanza_fittizia_una_utility'), 'soggetto_ruolo',
                              script.fn_get_ba_emittente_sr_id_installazione(ba.id))) THEN
            v_motivo := script.fn_motivo_fuori_perimetro(v_motivo);
        END IF;
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'anagrafiche',
            'anagrafiche.fn_guard_istanza_fittizia_una_utility',
            jsonb_build_array(v_motivo),
            NULL,
            NULL::uuid,
            jsonb_build_object('bersaglio', jsonb_build_array(
                jsonb_build_object('tipo', 'ISTANZA_UTILITY', 'id', p_istanza_utility_id::text))));
    END IF;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_istanza_fittizia_una_utility(p_istanza_utility_id bigint)
IS 'Guard: un''istanza fittizia ha billing account di una sola utility
(E_ISTANZA_FITTIZIA_PIU_UTILITY, col codice dell''istanza). La catena delle istanze fittizie si tiene
per chiave soggetto + utility + azienda, e un''istanza ha un solo padre. Un''istanza vera, o che non
esiste, non si giudica. SECURITY DEFINER: legge anagrafiche.billing_account, che ha la RLS. Lo
chiamano i trigger di anagrafiche.billing_account (alla nascita) e di anagrafiche.istanze_utilities
(quando diventa fittizia). Se un billing account dell''istanza è fuori dal perimetro di chi agisce, il motivo passa da script.fn_motivo_fuori_perimetro, e un operatore legge E_MODIFICA_RISERVATA_AMMINISTRATORE. Il rifiuto porta come bersaglio l''istanza: e'' l''oggetto che chi agisce sta modificando, mai quello di un''altra azienda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
