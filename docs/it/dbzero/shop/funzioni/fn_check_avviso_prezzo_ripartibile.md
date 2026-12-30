# ⚙️ Funzione `fn_check_avviso_prezzo_ripartibile`

```sql
CREATE FUNCTION fn_check_avviso_prezzo_ripartibile(p_riga_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_check_avviso_prezzo_ripartibile(p_riga_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_check_avviso_prezzo_ripartibile';
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE := script.fn_utente_di_sessione(c_chi);
    v_stato  text;
BEGIN
    -- Scopo: l'operatore di sessione puo' far ripartire l'avviso per mail di
    --   questa risposta al prezzo? jsonb_build_array() se si', altrimenti il motivo.
    SELECT shop.fn_stato_invio(r.avviso_stato, r.avviso_email_id) INTO v_stato
      FROM shop.carrelli_righe r
      JOIN shop.carrelli k ON k.id = r.carrello_id
     CROSS JOIN LATERAL shop.fn_cliente_contesto(k.cliente_id) x
     WHERE r.id = p_riga_id
       AND script.fn_check_user_emittente_scope(v_utente, x.emittente_fiscale_id);

    -- La riga che non c'e' e quella di un'altra azienda rispondono uguale.
    IF NOT FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_SHOP_RIGA_NON_TROVATA',
            'reason',     'RIGA_NON_TROVATA',
            'reason_key', 'shop.richieste_prezzo.azione_reason.riga_non_trovata',
            'dettaglio',  jsonb_build_object('campo', 'riga_id', 'riga_id', p_riga_id),
            'valori',     jsonb_build_array()));
    END IF;

    IF v_stato IS DISTINCT FROM 'FALLITA' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_SHOP_AVVISO_NON_FALLITO',
            'reason',     'AVVISO_NON_FALLITO',
            'reason_key', 'shop.richieste_prezzo.azione_reason.avviso_non_fallito',
            'dettaglio',  jsonb_build_object('riga_id', p_riga_id, 'stato', v_stato),
            'valori',     jsonb_build_array()));
    END IF;

    RETURN jsonb_build_array();
END
$function$

COMMENT ON FUNCTION shop.fn_check_avviso_prezzo_ripartibile(p_riga_id bigint)
IS 'L''operatore di sessione puo'' far ripartire l''avviso per mail con cui il cliente sa della risposta o del rifiuto al prezzo? Un array vuoto se si'', altrimenti il motivo, nella forma delle azioni di riga. RIGA_NON_TROVATA (E_SHOP_RIGA_NON_TROVATA): la riga non c''e'' o e'' di un cliente di un''azienda fuori dal suo perimetro. AVVISO_NON_FALLITO (E_SHOP_AVVISO_NON_FALLITO): l''avviso non e'' fallito (shop.fn_stato_invio), o la riga non ha ancora una risposta. La chiamano il verbo shop.fn_avviso_prezzo_riparti e la vista shop.vw_richieste_prezzo_azioni. Il permesso non e'' un motivo. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
