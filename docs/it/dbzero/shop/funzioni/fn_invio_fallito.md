# ⚙️ Funzione `fn_invio_fallito`

```sql
CREATE FUNCTION fn_invio_fallito(p_tipo text, p_id bigint, p_errore text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_invio_fallito(p_tipo text, p_id bigint, p_errore text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_invio_fallito';
    v_utente    config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_l         record;
    v_massimo   integer;
    v_tentativi shop.carrelli.conferma_tentativi%TYPE;
    v_stato     shop.carrelli.conferma_stato%TYPE;
    v_errore    text := NULLIF(btrim(p_errore), '');
BEGIN
    -- Scopo: un tentativo del processo non e' riuscito. Conta, e dopo il
    --   numero di tentativi del parametro si ferma.
    v_utente := shop.fn_guard_processo_invio(c_chi);

    IF v_errore IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_VALIDAZIONE',
            jsonb_build_object('campo', 'errore'),
            NULL::uuid,
            'un tentativo fallito dice il suo errore');
    END IF;

    SELECT b.* INTO v_l FROM shop.fn_invio_blocca(p_tipo, p_id, v_utente, c_chi) b;

    IF v_l.stato <> 'DA_FARE' THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_INVIO_NON_DA_FARE',
            jsonb_build_object('tipo', p_tipo, 'id', p_id, 'stato', v_l.stato),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    v_massimo := script.fn_get_parameter_full(
                     'SHOP_INVIO_MAX_TENTATIVI', v_l.emittente_fiscale_id)::integer;

    IF v_massimo IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_CONFIG_MANCANTE',
            jsonb_build_object('config', 'config.parameters',
                               'parametro', 'SHOP_INVIO_MAX_TENTATIVI'),
            NULL::uuid,
            'i tentativi di invio di una mail del negozio (SHOP_INVIO_MAX_TENTATIVI)');
    END IF;

    v_tentativi := v_l.tentativi + 1;
    v_stato := CASE WHEN v_tentativi >= v_massimo THEN 'FALLITA' ELSE 'DA_FARE' END;

    IF p_tipo = 'CONFERMA' THEN
        UPDATE shop.carrelli
           SET conferma_stato = v_stato,
               conferma_tentativi = v_tentativi,
               conferma_ultimo_errore = left(v_errore, 2000)
         WHERE id = p_id;
    ELSIF p_tipo = 'AVVISO' THEN
        UPDATE shop.carrelli_righe
           SET avviso_stato = v_stato,
               avviso_tentativi = v_tentativi,
               avviso_ultimo_errore = left(v_errore, 2000)
         WHERE id = p_id;
    ELSE
        UPDATE shop.fatture_mail_richieste
           SET stato = v_stato,
               tentativi = v_tentativi,
               ultimo_errore = left(v_errore, 2000)
         WHERE id = p_id;
    END IF;

    RETURN v_stato;
END
$function$

COMMENT ON FUNCTION shop.fn_invio_fallito(p_tipo text, p_id bigint, p_errore text)
IS 'Verbo del processo invia_conferme_negozio: un tentativo di mandare la mail della riga di lavoro (p_tipo CONFERMA e un carrello, AVVISO e una riga, FATTURA e una richiesta di shop.fatture_mail_richieste) non e'' riuscito: la stampa, la bozza, il cliente senza un indirizzo di posta. Conta il tentativo e scrive l''errore (i primi 2000 caratteri; obbligatorio, E_VALIDAZIONE). Finche'' i tentativi sono meno del parametro SHOP_INVIO_MAX_TENTATIVI, col valore dell''azienda, la riga resta DA_FARE e il giro dopo riprova; raggiunto il numero diventa FALLITA, esce dal lavoro e la conferma e l''avviso li fa ripartire un operatore (shop.fn_conferma_mail_riparti, shop.fn_avviso_prezzo_riparti), la mail di una fattura la richiede il cliente. Rende lo stato scritto. L''ordine resta confermato in ogni caso: la mail viene dopo. La riga deve essere DA_FARE (E_SHOP_INVIO_NON_DA_FARE); non trovata o di un''altra azienda: E_SHOP_INVIO_NON_TROVATO; parametro assente: E_CONFIG_MANCANTE. Solo il processo: E_PERMESSO_NEGATO. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
