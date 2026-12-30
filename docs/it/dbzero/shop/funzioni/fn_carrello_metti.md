# ⚙️ Funzione `fn_carrello_metti`

```sql
CREATE FUNCTION fn_carrello_metti(p_cliente_id bigint, p_articolo_id uuid, p_uom_id bigint, p_quantita numeric)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_carrello_metti(p_cliente_id bigint, p_articolo_id uuid, p_uom_id bigint, p_quantita numeric)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_carrello_metti';
    v_cli      record;
    v_oggi     date := script.fn_data_operativa();
    v_carrello shop.carrelli.id%TYPE;
    v_riga     shop.carrelli_righe%ROWTYPE;
    v_c_e      boolean;
    v_uom      catalogo.unita_misura.id%TYPE;
    v_stato    text;
BEGIN
    -- Scopo: mette un articolo nel carrello, ne cambia quantita' o unita',
    --   o lo toglie (quantita' zero).
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, c_chi);

    IF p_quantita IS NULL OR p_quantita < 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_QTA_NON_POSITIVA',
            jsonb_build_object('campo', 'quantita', 'quantita', p_quantita),
            NULL::uuid,
            coalesce(p_quantita::text, 'NULL'));
    END IF;

    v_carrello := shop.fn_carrello_aperto_blocca(v_cli.cliente_id, p_quantita > 0);

    SELECT r.* INTO v_riga
      FROM shop.carrelli_righe r
     WHERE r.carrello_id = v_carrello
       AND r.articolo_id = p_articolo_id;
    v_c_e := FOUND;

    -- ── Quantita' zero: la riga si toglie, in qualunque stato.
    IF p_quantita = 0 THEN
        IF v_c_e THEN
            DELETE FROM shop.carrelli_righe r WHERE r.id = v_riga.id;
        END IF;
        RETURN shop.fn_carrello_componi(p_cliente_id, c_chi);
    END IF;

    -- ── L'articolo si vede, e l'unita' e' una sua unita' di vendita.
    IF p_articolo_id IS NULL
       OR NOT shop.fn_articolo_in_vista(
                  v_cli.emittente_soggetto_ruolo_id, v_cli.utility_id, p_articolo_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_ARTICOLO_NON_TROVATO',
            jsonb_build_object('campo', 'articolo_id',
                               'cliente_id', p_cliente_id,
                               'articolo_id', p_articolo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT u.uom_id INTO v_uom
      FROM shop.fn_unita_vendita(p_articolo_id, v_oggi) u
     WHERE (p_uom_id IS NULL AND u.predefinita)
        OR u.uom_id = p_uom_id
     ORDER BY u.predefinita DESC
     LIMIT 1;
    IF v_uom IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_UOM_NON_AMMESSA',
            jsonb_build_object('campo', 'uom_id',
                               'articolo_id', p_articolo_id,
                               'uom_id', p_uom_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    PERFORM script.fn_guard_qta_operativa(p_articolo_id, v_uom, p_quantita, v_oggi, c_chi);

    IF NOT v_c_e THEN
        INSERT INTO shop.carrelli_righe (carrello_id, articolo_id, uom_id, quantita)
        VALUES (v_carrello, p_articolo_id, v_uom, p_quantita);
    ELSIF v_riga.uom_id <> v_uom OR v_riga.quantita <> p_quantita THEN
        -- ── Dalla richiesta del prezzo in poi quantita' e unita' sono
        --    ferme: il prezzo chiesto vale per quelle.
        SELECT c.stato INTO v_stato
          FROM shop.fn_carrello_righe_calcolate(
                   v_carrello, v_cli.billing_account_id, v_cli.utility_id,
                   v_cli.emittente_soggetto_ruolo_id, v_cli.emittente_fiscale_id,
                   v_cli.soggetto_id, v_oggi) c
         WHERE c.riga_id = v_riga.id;
        IF v_stato IN ('RIFIUTATA', 'RISPOSTA', 'SCADUTA', 'IN_ATTESA') THEN
            PERFORM script.fn_log_and_raise_error(
                'shop', c_chi, 'E_SHOP_RIGA_FERMA',
                jsonb_build_object('campo', 'quantita',
                                   'riga_id', v_riga.id,
                                   'stato', v_stato),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;

        -- Una riga libera che aveva una richiesta (il listino nel
        -- frattempo le ha dato un prezzo) la perde: valeva per la
        -- quantita' e l'unita' di prima.
        UPDATE shop.carrelli_righe r
           SET uom_id                   = v_uom,
               quantita                 = p_quantita,
               prezzo_chiesto_at        = NULL,
               risposta_prezzo          = NULL,
               risposta_valida_fino     = NULL,
               risposta_at              = NULL,
               rifiuto_motivo           = NULL,
               rifiuto_at               = NULL,
               risposta_da_auth_user_id = NULL,
               avviso_stato             = NULL,
               avviso_email_id          = NULL,
               avviso_tentativi         = 0,
               avviso_ultimo_errore     = NULL
         WHERE r.id = v_riga.id;
    END IF;

    RETURN shop.fn_carrello_componi(p_cliente_id, c_chi);
END;
$function$

COMMENT ON FUNCTION shop.fn_carrello_metti(p_cliente_id bigint, p_articolo_id uuid, p_uom_id bigint, p_quantita numeric)
IS 'Verbo del negozio dell''area clienti: mette un articolo nel carrello del cliente, ne cambia quantita'' o unita'', o lo toglie. Il carrello nasce se non c''e''. Una riga per articolo. p_uom_id vuoto: l''unita'' di vendita predefinita. p_quantita zero: la riga si toglie, in qualunque stato e anche se l''articolo non si vede piu''. Rende il carrello nella forma di shop.fn_carrello. Errori: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO (shop.fn_cliente_di_sessione); E_QTA_NON_POSITIVA (vuota o negativa); E_SHOP_ARTICOLO_NON_TROVATO (non si vede: shop.fn_articolo_in_vista); E_SHOP_UOM_NON_AMMESSA (non e'' un''unita'' di vendita dell''articolo: shop.fn_unita_vendita); E_QTA_OPERATIVA_NON_INTERA, E_QTA_OPERATIVA_DECIMALI, E_QTA_OPER_STEP_INVALIDO (script.fn_guard_qta_operativa, le regole della riga d''ordine); E_SHOP_RIGA_FERMA (altra quantita'' o unita'' su una riga RIFIUTATA, RISPOSTA, SCADUTA o IN_ATTESA: dalla richiesta del prezzo in poi la riga si toglie soltanto). Una riga libera che cambia quantita'' o unita'' perde la richiesta di prezzo che aveva. SECURITY DEFINER: il cliente non scrive le tabelle del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
