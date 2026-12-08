{% include-markdown "it/dbzero/anagrafiche/manual/vw_clienti_lista.md" %}
# 🔍 View `vw_clienti_lista`

> 📝 **Descrizione**
>
> Una riga per cliente (anagrafiche.clienti), sorgente della lista configurabile anagrafiche.clienti: il soggetto (codice, ragione sociale, codice fiscale, partita IVA, identificativo univoco, il segno da_verificare del soggetto nato da un'iscrizione e non ancora verificato), il codice del billing account, l'utility, lo stato (stato_codice_interno per la logica, stato_codice e stato_descrizione a video) e le date del ciclo di vita. security_invoker: chi legge vede il suo perimetro.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_clienti_lista
WITH (security_invoker=true) AS
SELECT cl.id,
    cl.soggetto_ruolo_id,
    cl.istanza_utility_id,
    cl.billing_account_id,
    s.id AS soggetto_id,
    s.codice AS soggetto_codice,
    ba.codice AS ba_codice,
    s.ragione_sociale_completa,
    s.codice_fiscale,
    s.partita_iva,
    s.id_fiscale_univoco_cf_piva,
    u.id AS utility_id,
    u.descrizione AS utility_descrizione,
    sc.id AS stato_cliente_id,
    sc.codice_interno AS stato_codice_interno,
    sc.codice AS stato_codice,
    sc.descrizione_breve AS stato_descrizione,
    cl.data_attivazione,
    cl.data_sospensione,
    cl.data_riattivazione,
    cl.data_chiusura,
    s.da_verificare
   FROM (((((anagrafiche.clienti cl
     JOIN anagrafiche.istanze_utilities iu ON ((iu.id = cl.istanza_utility_id)))
     JOIN anagrafiche.soggetti s ON ((s.id = iu.soggetto_id)))
     JOIN anagrafiche.billing_account ba ON ((ba.id = cl.billing_account_id)))
     JOIN config.utilities u ON ((u.id = cl.utility_id)))
     JOIN config.stati_cliente sc ON ((sc.id = cl.stato_cliente_id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
