# ⚙️ Funzione `fn_invio_blocca`

```sql
CREATE FUNCTION fn_invio_blocca(p_tipo text, p_id bigint, p_utente integer, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_invio_blocca(p_tipo text, p_id bigint, p_utente integer, p_chi text)
 RETURNS TABLE(stato character varying, email_id bigint, tentativi integer, emittente_fiscale_id bigint)
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    v_trovata boolean := false;
BEGIN
    -- Scopo: la riga di lavoro (un carrello per CONFERMA, una riga per AVVISO,
    --   una richiesta per FATTURA)
    --   di un'azienda dell'utente, bloccata, col suo stato.
    IF p_tipo = 'CONFERMA' THEN
        SELECT k.conferma_stato, k.conferma_email_id, k.conferma_tentativi, o.emittente_fiscale_id
          INTO stato, email_id, tentativi, emittente_fiscale_id
          FROM shop.carrelli k
          JOIN vendite.ordini o ON o.id = k.ordine_id
         WHERE k.id = p_id
           FOR UPDATE OF k;
        v_trovata := FOUND;
    ELSIF p_tipo = 'AVVISO' THEN
        SELECT r.avviso_stato, r.avviso_email_id, r.avviso_tentativi, x.emittente_fiscale_id
          INTO stato, email_id, tentativi, emittente_fiscale_id
          FROM shop.carrelli_righe r
          JOIN shop.carrelli k ON k.id = r.carrello_id
         CROSS JOIN LATERAL shop.fn_cliente_contesto(k.cliente_id) x
         WHERE r.id = p_id
           FOR UPDATE OF r;
        v_trovata := FOUND;
    ELSIF p_tipo = 'FATTURA' THEN
        SELECT q.stato, q.email_id, q.tentativi, fe.id
          INTO stato, email_id, tentativi, emittente_fiscale_id
          FROM shop.fatture_mail_richieste q
          JOIN vendite.fatture f ON f.id = q.fattura_id
          JOIN anagrafiche.emittenti_fiscali fe ON fe.soggetto_ruolo_id = f.emittente_soggetto_ruolo_id
         WHERE q.id = p_id
           FOR UPDATE OF q;
        v_trovata := FOUND;
    ELSE
        PERFORM script.fn_log_and_raise_error(
            'shop', p_chi, 'E_VALIDAZIONE',
            jsonb_build_object('campo', 'tipo', 'tipo', p_tipo),
            NULL::uuid,
            'il tipo di invio e'' CONFERMA, AVVISO o FATTURA');
    END IF;

    -- Quello che non c'e', quello che non ha una mail da mandare e quello di
    -- un'altra azienda rispondono uguale.
    IF NOT v_trovata
       OR stato IS NULL
       OR script.fn_check_user_emittente_scope(p_utente, emittente_fiscale_id) IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', p_chi, 'E_SHOP_INVIO_NON_TROVATO',
            jsonb_build_object('tipo', p_tipo, 'id', p_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NEXT;
END
$function$

COMMENT ON FUNCTION shop.fn_invio_blocca(p_tipo text, p_id bigint, p_utente integer, p_chi text)
IS 'Primo passo dei verbi che scrivono l''esito di una mail dell''area clienti: blocca la riga di lavoro e ne rende stato, bozza, tentativi e azienda. p_tipo CONFERMA: p_id e'' un carrello confermato, e l''azienda e'' quella del suo ordine. p_tipo AVVISO: p_id e'' una riga di carrello, e l''azienda e'' quella del cliente (shop.fn_cliente_contesto). p_tipo FATTURA: p_id e'' una richiesta di shop.fatture_mail_richieste, e l''azienda e'' quella della fattura. Un altro tipo: E_VALIDAZIONE. La riga che non c''e'', quella che non ha una mail da mandare e quella di un''azienda fuori dal perimetro di p_utente: E_SHOP_INVIO_NON_TROVATO. Interna.';
```

</div>

---
{% include-markdown "signature-core.md" %}
