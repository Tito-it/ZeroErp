# ⚙️ Funzione `fn_fattura_chiedi_mail`

```sql
CREATE FUNCTION fn_fattura_chiedi_mail(p_fattura_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_fattura_chiedi_mail(p_fattura_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_fattura_chiedi_mail';
    v_motivi    jsonb;
    v_richiesta shop.fatture_mail_richieste.id%TYPE;
BEGIN
    -- Scopo: registra la richiesta di mail di una fattura della veste
    --   CLIENTE. La manda il processo delle mail, al giro dopo.

    -- La fattura che non esiste, quella di un altro e quella non ancora
    -- inviata rispondono uguale. Senza una veste CLIENTE: nessuna riga.
    IF p_fattura_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM shop.fn_fatture_del_cliente(c_chi, p_fattura_id)) THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_FATTURA_NON_TROVATA',
            jsonb_build_object('campo', 'fattura_id', 'fattura_id', p_fattura_id),
            NULL::uuid,
            COALESCE(p_fattura_id::text, 'NULL'));
    END IF;

    v_motivi := shop.fn_check_fattura_mail_richiedibile(p_fattura_id);
    PERFORM script.fn_raise_primo_motivo_se_presente('shop', c_chi, v_motivi);

    -- Due richieste nello stesso istante: la seconda trova la prima
    -- (uq_fatture_mail_richieste_da_fare) e non scrive.
    INSERT INTO shop.fatture_mail_richieste (fattura_id, identita_digitale_id)
    VALUES (p_fattura_id, script.fn_identita_di_sessione(c_chi))
    ON CONFLICT (fattura_id) WHERE stato = 'DA_FARE' DO NOTHING
    RETURNING id INTO v_richiesta;

    IF v_richiesta IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_PORTALE_MAIL_GIA_RICHIESTA',
            jsonb_build_object('fattura_id', p_fattura_id,
                               'reason',     'GIA_RICHIESTA',
                               'reason_key', 'portale.fatture.mail_reason.gia_richiesta'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN jsonb_build_object('fattura_id', p_fattura_id)
           || shop.fn_fattura_mail_stato(p_fattura_id);
END;
$function$

COMMENT ON FUNCTION shop.fn_fattura_chiedi_mail(p_fattura_id bigint)
IS 'Verbo del cliente dell''area clienti: chiede di ricevere per mail una sua fattura. Scrive una richiesta in shop.fatture_mail_richieste, con la veste che l''ha fatta; la mail la manda il processo invia_conferme_negozio al suo giro (shop.fn_invio_lavoro, tipo FATTURA), al primo contatto predefinito del cliente che ha una mail, allegando la stampa che il cliente scaricherebbe. La fattura e'' una di quelle che la veste CLIENTE della sessione legge (shop.fn_fatture_del_cliente): di un altro, non ancora inviata, inesistente o senza una veste CLIENTE, E_FATTURA_NON_TROVATA, uguale in tutti i casi. Poi solleva il primo motivo di shop.fn_check_fattura_mail_richiedibile: E_PORTALE_MAIL_SENZA_PDF, E_PORTALE_MAIL_SENZA_CONTATTO, E_PORTALE_MAIL_GIA_RICHIESTA. Due richieste nello stesso istante: la seconda risponde E_PORTALE_MAIL_GIA_RICHIESTA. Dopo un esito, anche fallito, la richiesta si puo'' rifare. Rende in jsonb fattura_id e i quattro campi di shop.fn_fattura_mail_stato (mail_richiedibile, mail_motivo_key, mail_stato, mail_data), mai l''indirizzo. Non chiede il negozio aperto. SECURITY DEFINER: la tabella si scrive solo da qui e dai verbi del processo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
