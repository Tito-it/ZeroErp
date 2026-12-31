{% include-markdown "it/dbzero/shop/manual/vw_richieste_prezzo_azioni.md" %}
# 🔍 View `vw_richieste_prezzo_azioni`

> 📝 **Descrizione**
>
> Le azioni dell'operatore su una richiesta di prezzo del negozio, una riga per riga di carrello di cui il cliente ha chiesto il prezzo. Sulla riga di un carrello gia' confermato le due azioni sulla richiesta rispondono RIGA_NON_TROVATA: la richiesta si decide a carrello aperto. Per ogni azione due colonne, il motivo e la sua chiave di testo, vuote se l'azione e' ammessa: rispondi e rifiuta (da shop.fn_check_richiesta_prezzo_decidibile), fai ripartire l'avviso per mail (da shop.fn_check_avviso_prezzo_ripartibile). Sono le stesse funzioni che i verbi chiamano: il pulsante spento e l'errore dicono la stessa frase. Porta anche lo stato dell'avviso al cliente (shop.fn_stato_invio: DA_FARE, IN_INVIO, SPEDITA, FALLITA; vuoto finche' non c'e' una risposta), i tentativi e l'ultimo errore del processo. security_invoker: l'operatore vede le righe dei carrelli dei clienti che vede.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW shop.vw_richieste_prezzo_azioni
WITH (security_invoker=true) AS
SELECT r.id AS riga_id,
    shop.fn_stato_invio(r.avviso_stato, r.avviso_email_id) AS avviso_stato,
    r.avviso_tentativi,
    r.avviso_ultimo_errore,
    (("dec".motivi -> 0) ->> 'reason'::text) AS risposta_blocco_reason,
    (("dec".motivi -> 0) ->> 'reason_key'::text) AS risposta_blocco_reason_key,
    (("dec".motivi -> 0) ->> 'reason'::text) AS rifiuto_blocco_reason,
    (("dec".motivi -> 0) ->> 'reason_key'::text) AS rifiuto_blocco_reason_key,
    ((avv.motivi -> 0) ->> 'reason'::text) AS avviso_riparti_blocco_reason,
    ((avv.motivi -> 0) ->> 'reason_key'::text) AS avviso_riparti_blocco_reason_key
   FROM ((shop.carrelli_righe r
     CROSS JOIN LATERAL ( SELECT shop.fn_check_richiesta_prezzo_decidibile(r.id) AS motivi) "dec")
     CROSS JOIN LATERAL ( SELECT shop.fn_check_avviso_prezzo_ripartibile(r.id) AS motivi) avv)
  WHERE (r.prezzo_chiesto_at IS NOT NULL);
```

</div>


---
{% include-markdown "signature-core.md" %}
