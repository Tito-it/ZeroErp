{% include-markdown "it/dbzero/anagrafiche/manual/vw_iscrizioni_azioni.md" %}
# 🔍 View `vw_iscrizioni_azioni`

> 📝 **Descrizione**
>
> Le azioni di riga sulle domande d'iscrizione: una riga per domanda (iscrizione_id). approvazione_blocco_reason / approvazione_blocco_reason_key e rifiuto_blocco_reason / rifiuto_blocco_reason_key: il primo motivo di anagrafiche.fn_check_decisione_iscrizione, la check che i verbi anagrafiche.fn_approva_iscrizione e anagrafiche.fn_rifiuta_iscrizione sollevano (NULL = il gesto si puo' proporre; i motivi sono ALTRA_AZIENDA e NON_IN_RICHIESTA). Una coppia per verbo. E' la superficie delle azioni APPROVA_ISCRIZIONE e RIFIUTA_ISCRIZIONE nel registro config.azioni_riga. security_invoker. Si filtra per iscrizione_id; le colonne della domanda stanno in anagrafiche.vw_iscrizioni_lista (id = iscrizione_id).

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_iscrizioni_azioni
WITH (security_invoker=true) AS
SELECT i.id AS iscrizione_id,
    ((chk.motivi -> 0) ->> 'reason'::text) AS approvazione_blocco_reason,
    ((chk.motivi -> 0) ->> 'reason_key'::text) AS approvazione_blocco_reason_key,
    ((chk.motivi -> 0) ->> 'reason'::text) AS rifiuto_blocco_reason,
    ((chk.motivi -> 0) ->> 'reason_key'::text) AS rifiuto_blocco_reason_key
   FROM (anagrafiche.iscrizioni i
     CROSS JOIN LATERAL ( SELECT anagrafiche.fn_check_decisione_iscrizione(i.id) AS motivi) chk);
```

</div>


---
{% include-markdown "signature-core.md" %}
