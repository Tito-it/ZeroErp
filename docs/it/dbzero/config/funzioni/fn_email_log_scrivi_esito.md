{% include-markdown "it/dbzero/config/manual/fn_email_log_scrivi_esito.md" %}
# ⚙️ Funzione `fn_email_log_scrivi_esito`

```sql
CREATE FUNCTION fn_email_log_scrivi_esito(p_chi text, p_email_log_id bigint, p_stato character varying, p_errore text, p_inviato_at timestamp with time zone, p_email_account_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_log_scrivi_esito(p_chi text, p_email_log_id bigint, p_stato character varying, p_errore text, p_inviato_at timestamp with time zone, p_email_account_id integer)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Scrivere l'ESITO di un invio sulla riga del registro: la
    --   sola scrittura dell'esito, che le porte chiamano dopo aver
    --   deciso CHI puo' chiudere QUELLA riga.
    --
    -- ⛔ Non decide chi chiama ne' quale riga: e' INVOKER, e scrive
    --   cio' che la sessione puo' scrivere. Che l'esito sia ancora
    --   aperto lo giudica il guard del registro.
    -- =========================================================

    -- ⛔ `PENDING` non e' un esito: qui si CHIUDE un tentativo, non
    --   si rimette in coda.
    -- ⭐ QUESTA LISTA E' LA SECONDA SEDE DEL VOCABOLARIO:
    --       questa lista = valori di chk_email_log_stato \ {PENDING}
    --   Chi aggiunge un valore al CHECK lo aggiunge anche qui, o
    --   quel valore resta irraggiungibile per ogni porta dell'esito.
    -- ⭐ `SIMULATA` e' un esito, ed e' terminale: l'invio non e'
    --   stato tentato di proposito. ⚠️ Chi chiama passa
    --   `p_inviato_at => NULL`: una riga che dichiara il non-invio
    --   non porta la data di una consegna.
    IF p_stato IS NULL OR p_stato NOT IN ('SENT', 'FAILED', 'RETRY', 'SIMULATA') THEN
        PERFORM script.fn_log_and_raise_error(
            'config', p_chi, 'E_VALIDAZIONE',
            jsonb_build_object('stato', p_stato,
                               'email_log_id', p_email_log_id),
            NULL::uuid,
            'stato ammesso solo fra SENT, FAILED, RETRY e SIMULATA');
    END IF;

    -- ⭐ Il COALESCE su `inviato_at` rende `SIMULATA` scrivibile
    --   senza toccare niente: con NULL la colonna resta com'era.
    -- ⭐ L'ACCOUNT SEGUE L'INVIO: il registro dice da dove la mail
    --   e' partita in questo tentativo. NULL lascia la colonna
    --   com'e'. Nessun controllo che l'account sia acceso: puo'
    --   spegnersi fra l'invio e questa scrittura, e la scelta di un
    --   account acceso e' di config.fn_resolve_email_account.
    UPDATE config.email_log l
       SET stato            = p_stato,
           errore           = p_errore,
           inviato_at       = COALESCE(p_inviato_at, l.inviato_at),
           email_account_id = COALESCE(p_email_account_id, l.email_account_id),
           tentativi        = l.tentativi + 1
     WHERE l.id = p_email_log_id;
END
$function$

COMMENT ON FUNCTION config.fn_email_log_scrivi_esito(p_chi text, p_email_log_id bigint, p_stato character varying, p_errore text, p_inviato_at timestamp with time zone, p_email_account_id integer)
IS 'BB: la scrittura dell''esito di un invio sulla riga del registro delle mail: stato (SENT, FAILED, RETRY, SIMULATA), errore, inviato_at e account se passati (NULL lascia la colonna com''e''), tentativi + 1. La chiamano le due porte dell''esito, config.fn_chiudi_email_sistema per le mail di sistema e config.fn_email_chiudi_esito per quelle delle aziende, dopo aver deciso chi puo'' chiudere quella riga: qui non si decide ne'' chi ne'' quale. La lista degli stati ammessi e'' la seconda sede del vocabolario di email_log.stato: e'' chk_email_log_stato meno PENDING, perche'' qui si chiude e non si rimette in coda; uno stato fuori lista e'' E_VALIDAZIONE. p_chi e'' il nome della porta, per il log. INVOKER: scrive cio'' che la sessione puo'' scrivere; che l''esito sia ancora aperto lo giudica il guard del registro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
