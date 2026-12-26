{% include-markdown "it/dbzero/config/manual/fn_email_esito_propaga.md" %}
# ⚙️ Funzione `fn_email_esito_propaga`

```sql
CREATE FUNCTION fn_email_esito_propaga(p_email_log_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_esito_propaga(p_email_log_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_log   config.email_log%ROWTYPE;
    v_esito documenti.documenti_generati_eventi.esito%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Portare l'esito FINALE di una riga del registro dove deve
    --   arrivare: sulla bozza da cui la mail e' nata e nella storia
    --   dei documenti che allega.
    --
    -- ⛔ Non riceve valori: rilegge la riga e decide dai suoi
    --   fatti. Chiamata due volte, o su una riga che non ha un
    --   esito finale, non scrive niente.
    -- =========================================================
    SELECT l.* INTO v_log
      FROM config.email_log l
     WHERE l.id = p_email_log_id
       FOR UPDATE;

    IF NOT FOUND
       OR script.fn_email_esito_finale(v_log.stato, v_log.tentativi, v_log.max_tentativi) IS NOT TRUE THEN
        RETURN;
    END IF;

    -- La bozza: solo quella in invio che punta a QUESTA riga. Partita o
    -- simulata prende lo stato della mail; fallita per sempre torna
    -- all'operatore, che la corregge e riprova.
    UPDATE config.email_outbox o
       SET stato      = CASE WHEN v_log.stato IN ('SENT', 'SIMULATA') THEN v_log.stato
                             ELSE 'DRAFT' END,
           inviato_at = CASE WHEN v_log.stato = 'SENT' THEN v_log.inviato_at
                             ELSE o.inviato_at END
     WHERE o.id           = v_log.email_outbox_id
       AND o.email_log_id = v_log.id
       AND o.stato        = 'READY';

    -- La storia dei documenti: uno per documento e per riga di registro.
    v_esito := CASE v_log.stato WHEN 'SENT'     THEN 'OK'
                                WHEN 'SIMULATA' THEN 'WARN'
                                ELSE 'KO' END;

    INSERT INTO documenti.documenti_generati_eventi
           (documento_generato_id, evento_tipo, user_id, esito, messaggio, detail)
    SELECT d.documento_generato_id,
           'INVIATO_EMAIL',
           COALESCE(v_log.creato_da_user_id, v_log.auth_user_id),
           v_esito,
           CASE WHEN v_esito = 'KO' THEN NULLIF(btrim(v_log.errore), '') END,
           jsonb_build_object('email_log_id', v_log.id,
                              'stato',        v_log.stato,
                              'destinatario', v_log.destinatario,
                              'simulata',     v_log.stato = 'SIMULATA')
      FROM (SELECT DISTINCT f.documento_generato_id
              FROM config.email_allegato a
              JOIN documenti.documenti_generati_file f ON f.id = a.documento_generato_file_id
             WHERE a.email_log_id = v_log.id) d
     WHERE NOT EXISTS (
               SELECT 1
                 FROM documenti.documenti_generati_eventi e
                WHERE e.documento_generato_id = d.documento_generato_id
                  AND e.evento_tipo = 'INVIATO_EMAIL'
                  AND e.detail ->> 'email_log_id' = v_log.id::text);
END
$function$

COMMENT ON FUNCTION config.fn_email_esito_propaga(p_email_log_id bigint)
IS 'Porta l''esito finale di una riga del registro delle mail dove deve arrivare. Rilegge la riga e, solo se il suo esito e'' finale (script.fn_email_esito_finale): (1) la bozza in invio (READY) che punta a quella riga diventa SENT o SIMULATA come la mail, oppure torna DRAFT se la mail e'' fallita a tentativi finiti, e allora riprova l''operatore; finche'' l''esito non e'' finale la bozza resta in invio e riprova il processo; (2) ogni documento citato dagli allegati della riga riceve un evento INVIATO_EMAIL nella sua storia: esito OK se la mail e'' partita, WARN se e'' simulata, KO se e'' fallita per sempre (col testo dell''errore nel messaggio); detail porta email_log_id, stato, destinatario e simulata. Un evento per documento e per riga di registro: rieseguita non scrive niente. Non riceve valori, solo l''id: decide dai fatti. La chiama config.fn_email_chiudi_esito dopo aver scritto l''esito. SECURITY DEFINER: il processo d''invio non vede le bozze e la storia dei documenti ha la sua RLS.';
```

</div>

---
{% include-markdown "signature-core.md" %}
