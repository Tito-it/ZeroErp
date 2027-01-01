# ⚙️ Funzione `fn_invio_bozza`

```sql
CREATE FUNCTION fn_invio_bozza(p_tipo text, p_id bigint, p_email_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_invio_bozza(p_tipo text, p_id bigint, p_email_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_invio_bozza';
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_l      record;
BEGIN
    -- Scopo: il processo scrive la bozza che ha creato, PRIMA di confermarla:
    --   al giro dopo riparte da questa, e la mail e' una sola.
    v_utente := shop.fn_guard_processo_invio(c_chi);
    SELECT b.* INTO v_l FROM shop.fn_invio_blocca(p_tipo, p_id, v_utente, c_chi) b;

    IF v_l.stato <> 'DA_FARE' THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_INVIO_NON_DA_FARE',
            jsonb_build_object('tipo', p_tipo, 'id', p_id, 'stato', v_l.stato),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- La bozza e' sua, di quell'azienda, e ancora una bozza.
    IF NOT EXISTS (SELECT 1
                     FROM config.email_outbox o
                    WHERE o.id = p_email_id
                      AND o.stato = 'DRAFT'
                      AND o.creato_da_user_id = v_utente
                      AND o.emittente_fiscale_id = v_l.emittente_fiscale_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_INVIO_BOZZA_NON_VALIDA',
            jsonb_build_object('tipo', p_tipo, 'id', p_id, 'email_id', p_email_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF p_tipo = 'CONFERMA' THEN
        UPDATE shop.carrelli SET conferma_email_id = p_email_id WHERE id = p_id;
    ELSIF p_tipo = 'AVVISO' THEN
        UPDATE shop.carrelli_righe SET avviso_email_id = p_email_id WHERE id = p_id;
    ELSE
        -- FATTURA: ogni altro tipo l'ha gia' rifiutato shop.fn_invio_blocca.
        UPDATE shop.fatture_mail_richieste SET email_id = p_email_id WHERE id = p_id;
    END IF;
END
$function$

COMMENT ON FUNCTION shop.fn_invio_bozza(p_tipo text, p_id bigint, p_email_id bigint)
IS 'Verbo del processo invia_conferme_negozio: scrive sulla riga di lavoro (p_tipo CONFERMA e un carrello, AVVISO e una riga, FATTURA e una richiesta di shop.fatture_mail_richieste) la bozza di mail che il processo ha appena creato, prima di confermarla. Se il giro si ferma fra la nascita della bozza e la sua conferma, il giro dopo la ritrova in shop.fn_invio_lavoro e riparte da quella: il cliente riceve una mail sola. La riga deve essere DA_FARE (E_SHOP_INVIO_NON_DA_FARE); la bozza deve essere ancora una bozza, creata dalla stessa identita'' e della stessa azienda (E_SHOP_INVIO_BOZZA_NON_VALIDA). Riga non trovata o di un''altra azienda: E_SHOP_INVIO_NON_TROVATO. Solo il processo: E_PERMESSO_NEGATO. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
