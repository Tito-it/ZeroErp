# ⚙️ Funzione `fn_invio_partito`

```sql
CREATE FUNCTION fn_invio_partito(p_tipo text, p_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_invio_partito(p_tipo text, p_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_invio_partito';
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_l      record;
BEGIN
    -- Scopo: il processo ha confermato la bozza. Da qui lo stato lo dice la posta.
    v_utente := shop.fn_guard_processo_invio(c_chi);
    SELECT b.* INTO v_l FROM shop.fn_invio_blocca(p_tipo, p_id, v_utente, c_chi) b;

    IF v_l.stato <> 'DA_FARE' THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_INVIO_NON_DA_FARE',
            jsonb_build_object('tipo', p_tipo, 'id', p_id, 'stato', v_l.stato),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- «Partito» lo dice la bozza: scritta sulla riga, e confermata davvero.
    IF NOT EXISTS (SELECT 1
                     FROM config.email_outbox o
                    WHERE o.id = v_l.email_id
                      AND o.stato IN ('READY', 'SENT', 'SIMULATA')) THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_INVIO_BOZZA_NON_VALIDA',
            jsonb_build_object('tipo', p_tipo, 'id', p_id, 'email_id', v_l.email_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF p_tipo = 'CONFERMA' THEN
        UPDATE shop.carrelli
           SET conferma_stato = 'IN_INVIO', conferma_ultimo_errore = NULL
         WHERE id = p_id;
    ELSIF p_tipo = 'AVVISO' THEN
        UPDATE shop.carrelli_righe
           SET avviso_stato = 'IN_INVIO', avviso_ultimo_errore = NULL
         WHERE id = p_id;
    ELSE
        UPDATE shop.fatture_mail_richieste
           SET stato = 'IN_INVIO', ultimo_errore = NULL
         WHERE id = p_id;
    END IF;
END
$function$

COMMENT ON FUNCTION shop.fn_invio_partito(p_tipo text, p_id bigint)
IS 'Verbo del processo invia_conferme_negozio: la mail della riga di lavoro (p_tipo CONFERMA e un carrello, AVVISO e una riga, FATTURA e una richiesta di shop.fatture_mail_richieste) e'' partita, cioe'' la sua bozza e'' stata confermata. La riga passa a IN_INVIO e l''ultimo errore si svuota; da li'' lo stato che si mostra lo dice la posta (shop.fn_stato_invio). La riga deve essere DA_FARE (E_SHOP_INVIO_NON_DA_FARE) e la bozza scritta con shop.fn_invio_bozza deve essere confermata davvero (E_SHOP_INVIO_BOZZA_NON_VALIDA): il verbo non crede a chi chiama. Riga non trovata o di un''altra azienda: E_SHOP_INVIO_NON_TROVATO. Solo il processo: E_PERMESSO_NEGATO. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
