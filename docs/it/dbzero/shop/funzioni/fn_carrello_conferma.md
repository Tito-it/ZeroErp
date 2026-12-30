{% include-markdown "it/dbzero/shop/manual/fn_carrello_conferma.md" %}
# ⚙️ Funzione `fn_carrello_conferma`

```sql
CREATE FUNCTION fn_carrello_conferma(p_cliente_id bigint, p_carrello_id bigint, p_versione_vista integer, p_totale_visto numeric)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_carrello_conferma(p_cliente_id bigint, p_carrello_id bigint, p_versione_vista integer, p_totale_visto numeric)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_carrello_conferma';
    v_cli        record;
    v_k          shop.carrelli%ROWTYPE;
    v_oggi       date := script.fn_data_operativa();
    v_righe      jsonb;
    v_stati      text[];
    v_cons       record;
    v_cons_ok    boolean;
    v_motivo     record;
    v_prov       record;
    v_ordine_id  vendite.ordini.id%TYPE;
    v_riga_id    vendite.ordini_righe.id%TYPE;
    v_stato_riga vendite.ordini_righe.stato_doc_ordine_id%TYPE;
    v_r          record;
    v_fatt       record;
    v_totale     vendite.ordini.totale_doc%TYPE;
BEGIN
    -- Scopo: dal carrello aperto fa nascere un ordine confermato, con le
    --   cifre che il cliente ha visto. Un carrello gia' confermato rende
    --   lo stesso ordine.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, c_chi);

    -- ── 1. Il carrello, bloccato: due conferme insieme vanno in fila,
    --      e la seconda trova il carrello confermato.
    SELECT k.* INTO v_k
      FROM shop.carrelli k
     WHERE k.id = p_carrello_id
       AND k.cliente_id = v_cli.cliente_id
       FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_CARRELLO_NON_TROVATO',
            jsonb_build_object('campo', 'carrello_id',
                               'cliente_id', p_cliente_id,
                               'carrello_id', p_carrello_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF v_k.stato = 'CONFERMATO' THEN
        RETURN shop.fn_ordine_componi(c_chi, v_k.ordine_id);
    END IF;

    -- ── 2. Il contenuto e' quello visto.
    IF v_k.versione IS DISTINCT FROM p_versione_vista THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_CARRELLO_CAMBIATO',
            jsonb_build_object('carrello_id', v_k.id,
                               'versione', v_k.versione,
                               'versione_vista', p_versione_vista),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- ── 3. Le righe come stanno adesso, una volta sola: gli stati per i
    --      motivi, le cifre per l'ordine.
    SELECT coalesce(jsonb_agg(to_jsonb(c) ORDER BY c.riga_id), jsonb_build_array()),
           array_agg(c.stato)
      INTO v_righe, v_stati
      FROM shop.fn_carrello_righe_calcolate(
               v_k.id, v_cli.billing_account_id, v_cli.utility_id,
               v_cli.emittente_soggetto_ruolo_id, v_cli.emittente_fiscale_id,
               v_cli.soggetto_id, v_oggi) c;

    -- La consegna scelta, riletta: e' ancora fra gli indirizzi ammessi?
    SELECT c.origine, c.indirizzo_id, c.snapshot INTO v_cons
      FROM shop.fn_indirizzi_consegna_candidati(
               v_cli.soggetto_ruolo_id, v_cli.soggetto_id, v_cli.istanza_utility_id) c
     WHERE (c.origine = 'RUOLO'    AND c.indirizzo_id = v_k.consegna_indirizzo_id)
        OR (c.origine = 'SOGGETTO' AND c.indirizzo_id = v_k.consegna_indirizzo_soggetto_id);
    v_cons_ok := FOUND;

    SELECT m.codice, m.righe INTO v_motivo
      FROM shop.fn_check_carrello_confermabile(v_stati, v_cons_ok) m
     ORDER BY m.posizione
     LIMIT 1;
    IF FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, v_motivo.codice,
            jsonb_build_object('carrello_id', v_k.id, 'righe', v_motivo.righe),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- ── 4. La testata. Conto, cliente, utility e azienda dal cliente; il
    --      carrello come provenienza. Termini di pagamento e momento
    --      della fatturazione non si scrivono: il cliente non ha detto
    --      niente, e li danno il conto e il cliente.
    SELECT p.sorgente_tipo_id, p.sorgente_id, p.sorgente_uid INTO v_prov
      FROM script.fn_sorgente_provenienza('CARRELLO_NEGOZIO', v_k.id::text) p;

    INSERT INTO vendite.ordini (
        soggetto_ruolo_id, billing_account_id, utility_id, valuta_id,
        emittente_fiscale_id, data, canale_origine,
        sorgente_tipo_id, sorgente_id, sorgente_uid)
    VALUES (
        v_cli.soggetto_ruolo_id, v_cli.billing_account_id, v_cli.utility_id,
        vendite.fn_get_valuta_id(v_cli.billing_account_id, v_cli.emittente_soggetto_ruolo_id),
        v_cli.emittente_fiscale_id, v_oggi, 'SHOP',
        v_prov.sorgente_tipo_id, v_prov.sorgente_id, v_prov.sorgente_uid)
    RETURNING id INTO v_ordine_id;

    -- ── 5. Gli indirizzi: la consegna scelta, e la fatturazione risolta
    --      dall'anagrafica come per un ordine scritto a mano.
    INSERT INTO vendite.ordini_indirizzi (
        ordine_id, tipo_indirizzo_id, snapshot,
        origine_indirizzo_id, origine_soggetto_ruolo_id)
    SELECT v_ordine_id, t.id, v_cons.snapshot,
           CASE WHEN v_cons.origine = 'RUOLO' THEN v_cons.indirizzo_id END,
           v_cli.soggetto_ruolo_id
      FROM config.tipi_indirizzi t
     WHERE t.codice_interno = 'CON'
    ON CONFLICT (ordine_id, tipo_indirizzo_id) DO UPDATE
       SET snapshot                  = EXCLUDED.snapshot,
           origine_indirizzo_id      = EXCLUDED.origine_indirizzo_id,
           origine_soggetto_ruolo_id = EXCLUDED.origine_soggetto_ruolo_id;

    FOR v_fatt IN
        SELECT t.id AS tipo_id, s.snapshot, s.origine_indirizzo_id, s.origine_soggetto_ruolo_id
          FROM config.tipi_indirizzi t
         CROSS JOIN LATERAL script.fn_resolve_indirizzo_slot(
                        'ORDINE_VENDITA', t.id,
                        v_cli.soggetto_ruolo_id, v_cli.istanza_utility_id) s
         WHERE t.codice_interno = 'FATT'
    LOOP
        INSERT INTO vendite.ordini_indirizzi (
            ordine_id, tipo_indirizzo_id, snapshot,
            origine_indirizzo_id, origine_soggetto_ruolo_id)
        VALUES (v_ordine_id, v_fatt.tipo_id, v_fatt.snapshot,
                v_fatt.origine_indirizzo_id, v_fatt.origine_soggetto_ruolo_id)
        ON CONFLICT (ordine_id, tipo_indirizzo_id) DO NOTHING;
    END LOOP;

    -- ── 6. Le righe, nell'ordine del carrello, senza una provenienza di
    --      riga: i controlli dell'articolo dell'ordine restano accesi.
    --      Quantita' nell'unita' della riga col suo fattore; prezzo per
    --      l'unita' base, come lo moltiplica l'ordine. Il kit nasce a
    --      zero e prende il prezzo dai componenti.
    v_stato_riga := script.fn_stato_iniziale_id('config.stati_doc_ordini'::regclass);

    FOR v_r IN
        SELECT x.*
          FROM jsonb_to_recordset(v_righe) AS x(
                   riga_id bigint, articolo_id uuid, uom_id bigint, quantita numeric,
                   e_kit boolean, fattore numeric, prezzo_base numeric, iva_id integer,
                   origine_prezzo text, listino_versione_id bigint,
                   listino_riga_id bigint, resolver_context jsonb)
         ORDER BY x.riga_id
    LOOP
        INSERT INTO vendite.ordini_righe (
            ordine_id, articolo_id, prezzo_unitario, sconto_percentuale, iva_id,
            qta_operativa, uom_operativa_id, factor_to_base, stato_doc_ordine_id,
            origine_prezzo, listino_versione_id, listino_riga_id, prezzo_resolver_context)
        VALUES (
            v_ordine_id, v_r.articolo_id,
            CASE WHEN v_r.e_kit THEN 0 ELSE v_r.prezzo_base END,
            0, v_r.iva_id,
            v_r.quantita, v_r.uom_id, v_r.fattore, v_stato_riga,
            CASE WHEN NOT v_r.e_kit THEN v_r.origine_prezzo END,
            CASE WHEN NOT v_r.e_kit THEN v_r.listino_versione_id END,
            CASE WHEN NOT v_r.e_kit THEN v_r.listino_riga_id END,
            CASE WHEN NOT v_r.e_kit THEN v_r.resolver_context END)
        RETURNING id INTO v_riga_id;

        IF v_r.e_kit THEN
            PERFORM vendite.fn_ordine_riga_componenti_init(
                        v_riga_id, v_cli.emittente_soggetto_ruolo_id, v_oggi, NULL::jsonb);
        END IF;
    END LOOP;

    -- ── 7. Lo stato: l'ordine nasce confermato. Il passaggio lo scrive
    --      la porta comune, con tutti i guard della conferma; il
    --      permesso l'ha gia' deciso questo verbo (la veste, il
    --      cliente, il suo carrello).
    PERFORM script.fn_doc_scrivi_stato(
                'vendite.ordini'::regclass, v_ordine_id,
                script.fn_stato_emissione_id('vendite.ordini'::regclass));

    -- ── 8. Nessuno ordina a un totale che non ha visto: si confronta il
    --      totale dell'ordine nato, non una stima.
    SELECT o.totale_doc INTO v_totale FROM vendite.ordini o WHERE o.id = v_ordine_id;
    IF v_totale IS DISTINCT FROM p_totale_visto THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_TOTALE_CAMBIATO',
            jsonb_build_object('carrello_id', v_k.id,
                               'totale', v_totale,
                               'totale_visto', p_totale_visto),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- ── 9. Il carrello si chiude sull'ordine, e la conferma per mail
    --      resta da fare.
    UPDATE shop.carrelli k
       SET stato          = 'CONFERMATO',
           ordine_id      = v_ordine_id,
           confermato_at  = clock_timestamp(),
           conferma_stato = 'DA_FARE'
     WHERE k.id = v_k.id;

    RETURN shop.fn_ordine_componi(c_chi, v_ordine_id);
END;
$function$

COMMENT ON FUNCTION shop.fn_carrello_conferma(p_cliente_id bigint, p_carrello_id bigint, p_versione_vista integer, p_totale_visto numeric)
IS 'Verbo del negozio dell''area clienti: dal carrello aperto del cliente fa nascere un ordine di vendita gia'' confermato, e lo rende nella forma di shop.fn_ordine. p_versione_vista e p_totale_visto sono versione e totale_con_iva che shop.fn_carrello ha reso: la prima protegge il contenuto, il secondo il prezzo. Blocca il carrello (FOR UPDATE): due conferme insieme fanno nascere un ordine solo, e un carrello gia'' confermato rende lo stesso ordine senza errore. Nell''ordine: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO; E_SHOP_CARRELLO_NON_TROVATO; E_SHOP_CARRELLO_CAMBIATO; il primo motivo di shop.fn_check_carrello_confermabile sulle righe di shop.fn_carrello_righe_calcolate e sulla consegna riletta; E_SHOP_TOTALE_CAMBIATO, giudicato sul totale dell''ordine nato (che in quel caso non resta). Sull''ordine scrive: conto, cliente, utility e azienda del cliente; canale SHOP; il carrello come provenienza della testata (sorgente CARRELLO_NEGOZIO), non delle righe; la consegna scelta e la fatturazione risolta con script.fn_resolve_indirizzo_slot; le righe con la quantita'' nell''unita'' scelta e il prezzo per l''unita'' base, con l''origine del risolutore o MANUALE per la risposta dell''operatore; il kit a zero, col prezzo dai componenti (vendite.fn_ordine_riga_componenti_init). Non scrive termine e modalita'' di pagamento, ne'' il momento della fatturazione. Lo stato lo scrive script.fn_doc_scrivi_stato, con i guard della conferma dell''ordine e senza script.fn_guard_passaggio: il permesso e'' la veste del cliente sul suo carrello. Il carrello passa a CONFERMATO con la conferma per mail DA_FARE. SECURITY DEFINER: e'' l''unica strada con cui una veste CLIENTE scrive un ordine.';
```

</div>

---
{% include-markdown "signature-core.md" %}
