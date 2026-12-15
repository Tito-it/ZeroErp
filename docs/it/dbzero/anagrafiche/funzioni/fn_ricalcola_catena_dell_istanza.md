{% include-markdown "it/dbzero/anagrafiche/manual/fn_ricalcola_catena_dell_istanza.md" %}
# ⚙️ Funzione `fn_ricalcola_catena_dell_istanza`

```sql
CREATE FUNCTION fn_ricalcola_catena_dell_istanza(p_istanza_utility_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_ricalcola_catena_dell_istanza(p_istanza_utility_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_pdp_id       anagrafiche.istanze_utilities.pdp_id%TYPE;
    v_fittizia     anagrafiche.istanze_utilities.fittizia%TYPE;
    v_sr_id        anagrafiche.clienti.soggetto_ruolo_id%TYPE;
    v_utility_id   anagrafiche.clienti.utility_id%TYPE;
    v_emittente_id anagrafiche.emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id%TYPE;
    v_ricalcolata  boolean := false;   -- interruttore: la chiave ha coperto l'istanza
BEGIN
    IF p_istanza_utility_id IS NULL OR p_istanza_utility_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_ricalcola_catena_dell_istanza',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('istanza_utility_id', p_istanza_utility_id),
            NULL::uuid,
            'anagrafiche.fn_ricalcola_catena_dell_istanza',
            'l''istanza manca');
    END IF;

    SELECT iu.pdp_id, iu.fittizia
      INTO v_pdp_id, v_fittizia
      FROM anagrafiche.istanze_utilities iu
     WHERE iu.id = p_istanza_utility_id;

    -- Istanza che non c'e' piu': nessuna catena da tenere.
    IF NOT FOUND THEN
        RETURN;
    END IF;

    -- 1) Con un PDP: la catena del PDP.
    IF v_pdp_id IS NOT NULL THEN
        PERFORM anagrafiche.fn_ricalcola_catena_istanze_pdp(v_pdp_id);
        RETURN;
    END IF;

    -- 2) Fittizia: la catena della chiave di ciascun suo cliente
    --    (una sola, con una utility per istanza fittizia). I clienti
    --    possono essere di piu' chiavi: tutti i lucchetti prima, in
    --    ordine (anagrafiche.fn_prendi_lucchetti_catena).
    IF v_fittizia THEN
        PERFORM anagrafiche.fn_prendi_lucchetti_catena(
            anagrafiche.fn_lucchetti_catena_clienti_istanza(p_istanza_utility_id));

        FOR v_sr_id, v_utility_id, v_emittente_id IN
            SELECT DISTINCT c.soggetto_ruolo_id,
                   c.utility_id,
                   script.fn_get_ba_emittente_sr_id_installazione(c.billing_account_id)
              FROM anagrafiche.clienti c
             WHERE c.istanza_utility_id = p_istanza_utility_id
        LOOP
            IF v_emittente_id IS NOT NULL THEN
                PERFORM anagrafiche.fn_ricalcola_catena_istanze_chiave(
                    v_sr_id, v_utility_id, v_emittente_id);
                v_ricalcolata := true;
            END IF;
        END LOOP;

        IF v_ricalcolata THEN
            RETURN;
        END IF;
    END IF;

    -- 3) Nessun perimetro: un'istanza vera senza PDP, o
    --    un'istanza senza cliente. Senza perimetro non c'e'
    --    precedente.
    UPDATE anagrafiche.istanze_utilities iu
       SET parent_istanza_id = NULL
     WHERE iu.id = p_istanza_utility_id
       AND iu.parent_istanza_id IS NOT NULL;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_ricalcola_catena_dell_istanza(p_istanza_utility_id bigint)
IS 'Ricalcola la catena a cui appartiene un''istanza, scegliendo il perimetro dall''istanza: con un
punto di prelievo la catena del PDP (anagrafiche.fn_ricalcola_catena_istanze_pdp); fittizia, la
catena della chiave di ciascun suo cliente (anagrafiche.fn_ricalcola_catena_istanze_chiave), con tutti i
lucchetti delle chiavi presi prima, in ordine (anagrafiche.fn_lucchetti_catena_clienti_istanza,
anagrafiche.fn_prendi_lucchetti_catena); senza perimetro (un''istanza vera senza PDP, un''istanza senza
cliente) l''istanza resta senza padre. Un''istanza che non esiste non fa niente. SECURITY DEFINER, come
le due funzioni che chiama. La chiamano i trigger di anagrafiche.clienti,
anagrafiche.istanze_utilities e anagrafiche.emittenti_fiscali_billing_account.';
```

</div>

---
{% include-markdown "signature-core.md" %}
