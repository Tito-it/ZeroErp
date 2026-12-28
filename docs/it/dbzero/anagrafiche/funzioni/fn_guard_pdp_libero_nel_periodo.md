{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_pdp_libero_nel_periodo.md" %}
# ⚙️ Funzione `fn_guard_pdp_libero_nel_periodo`

```sql
CREATE FUNCTION fn_guard_pdp_libero_nel_periodo(p_pdp_id bigint, p_periodo daterange, p_cliente_id bigint, p_campo text, p_istanza_utility_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_pdp_libero_nel_periodo(p_pdp_id bigint, p_periodo daterange, p_cliente_id bigint, p_campo text, p_istanza_utility_id bigint DEFAULT NULL::bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_cliente_id anagrafiche.clienti.id%TYPE;
    v_ba_codice  anagrafiche.billing_account.codice%TYPE;
    v_pdp        anagrafiche.pdp.pdp%TYPE;
    v_visibile   boolean;  -- una risposta: nessuna colonna
    v_motivo     jsonb;    -- un motivo: nessuna colonna
BEGIN
    -- Scopo: un punto di prelievo ha un solo cliente alla volta. Lo dice prima di
    --   ex_clienti_no_overlap_stesso_pdp, che resta per le scritture contemporanee.
    -- SECURITY DEFINER: il cliente di un'altra azienda, invisibile sotto la RLS,
    --   occupa il punto come uno visibile.
    IF p_pdp_id IS NULL OR p_periodo IS NULL THEN
        RETURN;
    END IF;

    -- Se ce n'e' piu' d'uno, prima quello che chi agisce vede.
    SELECT x.id, x.codice, x.pdp, x.visibile
      INTO v_cliente_id, v_ba_codice, v_pdp, v_visibile
      FROM (SELECT c.id, ba.codice, p.pdp, c.periodo,
                   script.fn_scope_ef_via(
                       script.fn_utente_di_sessione('anagrafiche.fn_guard_pdp_libero_nel_periodo'), 'soggetto_ruolo',
                       script.fn_get_ba_emittente_sr_id_installazione(c.billing_account_id)) AS visibile
              FROM anagrafiche.clienti c
              JOIN anagrafiche.billing_account ba ON ba.id = c.billing_account_id
              JOIN anagrafiche.pdp p ON p.id = c.pdp_id
             WHERE c.pdp_id = p_pdp_id
               AND c.periodo && p_periodo
               AND c.id IS DISTINCT FROM p_cliente_id) x
     ORDER BY x.visibile DESC, x.periodo, x.id
     LIMIT 1;
    IF NOT FOUND THEN
        RETURN;
    END IF;

    v_motivo := jsonb_build_object(
        'codice',    'E_PDP_OCCUPATO',
        'dettaglio', jsonb_build_object(
            'campo',      p_campo,
            'pdp_id',     p_pdp_id,
            'periodo',    p_periodo,
            'cliente_id', v_cliente_id),
        'valori',    jsonb_build_array(v_pdp, v_ba_codice));
    IF NOT v_visibile THEN
        v_motivo := script.fn_motivo_fuori_perimetro(v_motivo);
    END IF;
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche',
        'anagrafiche.fn_guard_pdp_libero_nel_periodo',
        jsonb_build_array(v_motivo),
        p_campo,
        NULL::uuid,
        CASE WHEN p_istanza_utility_id IS NOT NULL
             THEN jsonb_build_object('bersaglio', jsonb_build_array(
                      jsonb_build_object('tipo', 'ISTANZA_UTILITY', 'id', p_istanza_utility_id::text)))
             ELSE '{}'::jsonb
        END);
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_pdp_libero_nel_periodo(p_pdp_id bigint, p_periodo daterange, p_cliente_id bigint, p_campo text, p_istanza_utility_id bigint)
IS 'Guard: un punto di prelievo ha un solo cliente alla volta. Se un altro cliente lo occupa in un giorno di p_periodo solleva E_PDP_OCCUPATO su p_campo, col punto di prelievo e il codice del billing account del cliente; se quel cliente è di un''azienda fuori dal perimetro di chi agisce, il motivo passa da script.fn_motivo_fuori_perimetro, e un operatore legge E_MODIFICA_RISERVATA_AMMINISTRATORE. Con più clienti parla di quello che chi agisce vede. Non conta la sola riga che si scrive (p_cliente_id): un secondo cliente sullo stesso billing account occupa il punto come un altro. PDP o periodo NULL: niente da giudicare. Parla prima del vincolo ex_clienti_no_overlap_stesso_pdp, che resta per due scritture contemporanee. SECURITY DEFINER: legge anagrafiche.clienti, che ha la RLS. Lo chiama anagrafiche.trgfn_clienti_guard_pdp_libero. p_istanza_utility_id: l''istanza del cliente che si scrive, se il chiamante la conosce; il rifiuto la porta come bersaglio, e non nomina mai quella dell''altro cliente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
