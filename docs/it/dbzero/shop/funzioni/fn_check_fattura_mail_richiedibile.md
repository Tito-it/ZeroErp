# ⚙️ Funzione `fn_check_fattura_mail_richiedibile`

```sql
CREATE FUNCTION fn_check_fattura_mail_richiedibile(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_check_fattura_mail_richiedibile(p_fattura_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: dire che cosa FERMA la richiesta «mandami questa fattura per mail».
--   Funzione PURA: nessuna scrittura. Ritorna [] se si puo' chiedere,
--   altrimenti il primo motivo, {codice, reason, reason_key, dettaglio, valori}.
--   Non guarda chi chiede: di chi e' la fattura lo decide chi chiama.
BEGIN
    -- MOTIVO 1 — non c'e' una stampa che puo' uscire: la mail non avrebbe
    --   niente da allegare, e il processo non ne produce una.
    IF NOT EXISTS (SELECT 1
                     FROM shop.fn_stampa_scaricabile('FATTURA', p_fattura_id, 'FATTURA_VENDITA')) THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_PORTALE_MAIL_SENZA_PDF',
            'reason',     'SENZA_PDF',
            'reason_key', 'portale.fatture.mail_reason.senza_pdf',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id),
            'valori',     jsonb_build_array()));
    END IF;

    -- MOTIVO 2 — nessun contatto predefinito con una mail: la regola e'
    --   quella con cui il processo sceglie il destinatario.
    IF NOT EXISTS (SELECT 1
                     FROM vendite.fatture f
                     JOIN anagrafiche.clienti c ON c.billing_account_id = f.billing_account_id
                    CROSS JOIN LATERAL shop.fn_cliente_contesto(c.id) k
                    CROSS JOIN LATERAL script.fn_contatto_predefinito_con_email(
                                           k.soggetto_id, k.soggetto_ruolo_id, k.istanza_utility_id) pe
                    WHERE f.id = p_fattura_id) THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_PORTALE_MAIL_SENZA_CONTATTO',
            'reason',     'SENZA_CONTATTO',
            'reason_key', 'portale.fatture.mail_reason.senza_contatto',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id),
            'valori',     jsonb_build_array()));
    END IF;

    -- MOTIVO 3 — una richiesta e' ancora in corso: da fare, o partita e senza
    --   un esito della posta. Dopo un esito, anche fallito, si puo' richiedere.
    IF EXISTS (SELECT 1
                 FROM shop.fatture_mail_richieste r
                WHERE r.fattura_id = p_fattura_id
                  AND shop.fn_stato_invio(r.stato, r.email_id) IN ('DA_FARE', 'IN_INVIO')) THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_PORTALE_MAIL_GIA_RICHIESTA',
            'reason',     'GIA_RICHIESTA',
            'reason_key', 'portale.fatture.mail_reason.gia_richiesta',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id),
            'valori',     jsonb_build_array()));
    END IF;

    RETURN jsonb_build_array();
END;
$function$

COMMENT ON FUNCTION shop.fn_check_fattura_mail_richiedibile(p_fattura_id bigint)
IS 'Che cosa ferma la richiesta con cui un cliente chiede per mail una sua fattura. Funzione pura: rende un elenco vuoto se la richiesta si puo'' fare, altrimenti il primo motivo, {codice, reason, reason_key, dettaglio, valori}. Nell''ordine: SENZA_PDF (E_PORTALE_MAIL_SENZA_PDF), la fattura non ha una stampa che puo'' uscire (shop.fn_stampa_scaricabile, tipo FATTURA_VENDITA), e il processo non ne produce una; SENZA_CONTATTO (E_PORTALE_MAIL_SENZA_CONTATTO), il cliente del conto della fattura non ha un contatto predefinito con una mail (script.fn_contatto_predefinito_con_email, la regola con cui shop.fn_invio_lavoro sceglie il destinatario), o il conto non ha un cliente; GIA_RICHIESTA (E_PORTALE_MAIL_GIA_RICHIESTA), una richiesta e'' ancora in corso, cioe'' da fare o partita e senza un esito della posta (shop.fn_stato_invio). Dopo un esito, anche fallito, la richiesta si puo'' rifare. Le chiavi dei motivi sono portale.fatture.mail_reason.senza_pdf, .senza_contatto, .gia_richiesta. Non guarda chi chiede: di chi e'' la fattura lo decidono shop.fn_fattura_chiedi_mail e le letture. La leggono il verbo, che ne solleva il motivo, e shop.fn_fattura_mail_stato, per spegnere il pulsante. Interna. INVOKER: gira dentro le funzioni SECURITY DEFINER dell''area clienti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
