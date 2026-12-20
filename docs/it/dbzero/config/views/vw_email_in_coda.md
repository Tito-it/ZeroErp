{% include-markdown "it/dbzero/config/manual/vw_email_in_coda.md" %}
# 🔍 View `vw_email_in_coda`

> 📝 **Descrizione**
>
> Le mail che il processo d'invio deve prendere adesso: le righe del registro senza un esito finale (script.fn_email_esito_finale: in attesa, oppure fallite o da ritentare con tentativi residui) il cui prossimo_tentativo e' NULL o passato. Una mail appena confermata da una bozza porta prossimo_tentativo nel futuro: fino ad allora e' di chi l'ha confermata, e qui non compare. dovuta_dal: da quando la riga aspetta, cioe' prossimo_tentativo quando c'e', altrimenti la nascita. security_invoker: ognuno vede la coda delle mail che vede. La leggono il processo send_pending_emails e il presidio dbops.vw_email_da_guardare.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW config.vw_email_in_coda
WITH (security_invoker=true) AS
SELECT id,
    destinatario,
    oggetto,
    stato,
    tentativi,
    max_tentativi,
    email_account_id,
    ambito,
    emittente_fiscale_id,
    prossimo_tentativo,
    data_insert,
    COALESCE(prossimo_tentativo, data_insert) AS dovuta_dal
   FROM config.email_log l
  WHERE ((script.fn_email_esito_finale(stato, tentativi, max_tentativi) IS FALSE) AND ((prossimo_tentativo IS NULL) OR (prossimo_tentativo <= now())));
```

</div>


---
{% include-markdown "signature-core.md" %}
