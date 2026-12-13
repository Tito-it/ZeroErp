{% include-markdown "it/dbzero/dbops/manual/fn_pgtap_crea_cliente.md" %}
# ⚙️ Funzione `fn_pgtap_crea_cliente`

```sql
CREATE FUNCTION fn_pgtap_crea_cliente(p_etichetta text, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_stato_codice_interno character varying, p_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_crea_cliente(p_etichetta text DEFAULT 'pgTAP'::text, p_utility_id integer DEFAULT NULL::integer, p_emittente_soggetto_ruolo_id bigint DEFAULT NULL::bigint, p_stato_codice_interno character varying DEFAULT 'AT'::character varying, p_soggetto_ruolo_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(cliente_id bigint, billing_account_id bigint, istanza_utility_id bigint, soggetto_ruolo_id bigint, soggetto_id uuid, utility_id integer)
 LANGUAGE plpgsql
AS $function$
-- Scopo: dare a una fixture pgTAP un cliente COMPLETO, fino alla
--   riga di anagrafiche.clienti, con uno stato ammesso e le date
--   che quello stato pretende.
-- Uso:
--   CREATE TEMP TABLE tmp_cli AS
--   SELECT * FROM dbops.fn_pgtap_crea_cliente('RICERCA');
--   -- lo stesso cliente su un'altra azienda: il suo ruolo CL, l'operatore
--   -- di quell'azienda in contesto
--   SELECT * FROM dbops.fn_pgtap_crea_cliente('RICERCA B', NULL, <azienda B>,
--          p_soggetto_ruolo_id := <ruolo CL del primo>);
-- ⭐ La riga la scrive la madre anagrafiche.fn_crea_cliente, sul BA
--   della catena (regola del 2). Gli stati di fornitura e quelli chiusi
--   si leggono dalle loro sedi, come li legge il guard.
DECLARE
    v_ba_id       anagrafiche.billing_account.id%TYPE;
    v_ist_id      anagrafiche.billing_account.istanza_utility_id%TYPE;
    v_sr_id       anagrafiche.billing_account.soggetto_ruolo_id%TYPE;
    v_soggetto_id anagrafiche.soggetti.id%TYPE;
    v_utility_id  anagrafiche.billing_account.utility_id%TYPE;
    v_stato_id    config.stati_cliente.id%TYPE;
    v_cliente_id  anagrafiche.clienti.id%TYPE;
    v_oggi        anagrafiche.clienti.data_attivazione%TYPE;
BEGIN
    SELECT sc.id
      INTO v_stato_id
      FROM config.stati_cliente sc
     WHERE sc.codice_interno = p_stato_codice_interno;

    IF v_stato_id IS NULL THEN
        RAISE EXCEPTION
            'fn_pgtap_crea_cliente: stato cliente % non a catalogo', p_stato_codice_interno;
    END IF;

    SELECT c.billing_account_id, c.istanza_utility_id, c.soggetto_ruolo_id,
           c.soggetto_id, c.utility_id
      INTO v_ba_id, v_ist_id, v_sr_id, v_soggetto_id, v_utility_id
      FROM dbops.fn_pgtap_crea_cliente_ba(
               p_etichetta,
               COALESCE(p_utility_id,
                        (SELECT u.id FROM config.utilities u
                          WHERE NOT u.richiede_pdp
                          ORDER BY u.id LIMIT 1)),
               p_emittente_soggetto_ruolo_id,
               -- con un ruolo cliente che esiste il conto nasce su di lui, e
               -- non nascono ne' soggetto ne' ruolo (il cliente su due aziende)
               p_soggetto_ruolo_id) c;

    v_oggi := script.fn_data_operativa();

    -- Le date come le pretende anagrafiche.trgfn_clienti_guard_stato_date:
    -- attivazione per gli stati di fornitura (attivi, sospesi e chiusi);
    -- sospensione per SF/SC; chiusura per i chiusi. PR, AN, AG
    -- senza date. Per codice_interno, non per l'etichetta `codice`.
    -- Ruolo e istanza li prende la madre dal BA.
    SELECT c.cliente_id
      INTO v_cliente_id
      FROM anagrafiche.fn_crea_cliente(
               p_soggetto_id        := v_soggetto_id,
               p_campi              := jsonb_build_object(
                   'stato_cliente_id', v_stato_id,
                   'data_attivazione',
                       CASE WHEN p_stato_codice_interno = ANY (anagrafiche.fn_stati_cliente_fornitura())
                            THEN v_oggi END,
                   'data_sospensione',
                       CASE WHEN p_stato_codice_interno IN ('SF', 'SC') THEN v_oggi END,
                   'data_chiusura',
                       CASE WHEN p_stato_codice_interno = ANY (anagrafiche.fn_stati_cliente_chiusi())
                            THEN v_oggi END),
               p_billing_account_id := v_ba_id,
               p_istanza_utility_id := v_ist_id) c;

    RETURN QUERY
    SELECT v_cliente_id, v_ba_id, v_ist_id, v_sr_id, v_soggetto_id, v_utility_id;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_crea_cliente(p_etichetta text, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_stato_codice_interno character varying, p_soggetto_ruolo_id bigint)
IS 'Fixture pgTAP: un cliente COMPLETO, cioe'' dbops.fn_pgtap_crea_cliente_ba (soggetto, ruolo CL, istanza, billing account; stessi primi tre parametri, e il quinto e'' il suo quarto) piu'' la riga di anagrafiche.clienti sul BA appena nato, scritta dalla madre anagrafiche.fn_crea_cliente, che la rilegge a istruzione finita. Stato dal quarto parametro (codice_interno, default AT) e le date che quello stato pretende (trgfn_clienti_guard_stato_date), decise qui dalle stesse sedi del guard: attivazione = data operativa per gli stati di anagrafiche.fn_stati_cliente_fornitura; sospensione per SF/SC; chiusura per quelli di anagrafiche.fn_stati_cliente_chiusi. Quinto parametro facoltativo, un ruolo cliente che esiste (p_soggetto_ruolo_id): il conto e la riga di anagrafiche.clienti nascono su di lui, senza un soggetto nuovo, ed e'' il cliente con conti su due aziende; l''azienda resta il terzo parametro o quella di chi agisce. Utility di default: la prima che non richiede il PDP. Rende cliente_id e le colonne di dbops.fn_pgtap_crea_cliente_ba. Usabile come zeroerp_app con un operatore dell''emittente del BA in sessione; altrimenti la rilettura risponde E_SCRIPT_CHIAMATA_NON_VALIDA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
