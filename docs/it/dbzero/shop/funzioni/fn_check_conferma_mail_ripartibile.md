# ⚙️ Funzione `fn_check_conferma_mail_ripartibile`

```sql
CREATE FUNCTION fn_check_conferma_mail_ripartibile(p_ordine_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_check_conferma_mail_ripartibile(p_ordine_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_check_conferma_mail_ripartibile';
    v_utente    config.user_emittenti_fiscali.auth_user_id%TYPE := script.fn_utente_di_sessione(c_chi);
    v_emittente vendite.ordini.emittente_fiscale_id%TYPE;
    v_stato     text;
BEGIN
    -- Scopo: l'operatore di sessione puo' far ripartire la conferma per mail
    --   di questo ordine? jsonb_build_array() se si', altrimenti il motivo.
    SELECT o.emittente_fiscale_id INTO v_emittente
      FROM vendite.ordini o
     WHERE o.id = p_ordine_id;

    IF NOT FOUND
       OR script.fn_check_user_emittente_scope(v_utente, v_emittente) IS NOT TRUE THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_ORD_NOT_FOUND',
            'reason',     'ORDINE_NON_TROVATO',
            'reason_key', 'shop.ordini.azione_reason.ordine_non_trovato',
            'dettaglio',  jsonb_build_object('campo', 'ordine_id', 'ordine_id', p_ordine_id),
            'valori',     jsonb_build_array()));
    END IF;

    SELECT shop.fn_stato_invio(k.conferma_stato, k.conferma_email_id) INTO v_stato
      FROM shop.carrelli k
     WHERE k.ordine_id = p_ordine_id;

    -- Anche l'ordine che non nasce dal negozio: non ha una conferma da rifare.
    IF v_stato IS DISTINCT FROM 'FALLITA' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_SHOP_CONFERMA_NON_FALLITA',
            'reason',     'CONFERMA_NON_FALLITA',
            'reason_key', 'shop.ordini.azione_reason.conferma_non_fallita',
            'dettaglio',  jsonb_build_object('ordine_id', p_ordine_id, 'stato', v_stato),
            'valori',     jsonb_build_array()));
    END IF;

    RETURN jsonb_build_array();
END
$function$

COMMENT ON FUNCTION shop.fn_check_conferma_mail_ripartibile(p_ordine_id bigint)
IS 'L''operatore di sessione puo'' far ripartire la conferma per mail di questo ordine? Un array vuoto se si'', altrimenti il motivo, nella forma delle azioni di riga. ORDINE_NON_TROVATO (E_ORD_NOT_FOUND): l''ordine non c''e'' o e'' di un''azienda fuori dal suo perimetro. CONFERMA_NON_FALLITA (E_SHOP_CONFERMA_NON_FALLITA): la conferma non e'' fallita (shop.fn_stato_invio: e'' da fare, in invio o spedita), oppure l''ordine non nasce dal negozio. La chiamano il verbo shop.fn_conferma_mail_riparti, che ne solleva il primo motivo, e la vista shop.vw_ordini_conferma_mail_azioni. Il permesso non e'' un motivo. SECURITY DEFINER: lo stato della posta sta su una bozza che l''operatore non legge.';
```

</div>

---
{% include-markdown "signature-core.md" %}
