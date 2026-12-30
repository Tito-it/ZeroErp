# 🔍 View `vw_categorie_lista`

> 📝 **Descrizione**
>
> Le categorie del negozio dell'area clienti, per l'operatore: una riga per categoria. Sorgente della lista configurabile shop.categorie. Colonne: categoria_id; l'azienda della categoria (emittente_soggetto_ruolo_id, emittente_ragione_sociale), vuota sulla categoria comune a tutte le aziende, che generale dichiara; codice, descrizione (il nome che il cliente legge), ordine, attivo; articoli_numero, quante righe «in vendita» la portano; data_update. Si scrive con shop.fn_categoria_scrivi. security_invoker: decide la row level security della tabella.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW shop.vw_categorie_lista
WITH (security_invoker=true) AS
SELECT c.id AS categoria_id,
    c.emittente_soggetto_ruolo_id,
    s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
    (c.emittente_soggetto_ruolo_id IS NULL) AS generale,
    c.codice,
    c.descrizione,
    c.ordine,
    c.attivo,
    n.articoli_numero,
    c.data_update
   FROM (((shop.categorie c
     LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON ((sr_ef.id = c.emittente_soggetto_ruolo_id)))
     LEFT JOIN anagrafiche.soggetti s_ef ON ((s_ef.id = sr_ef.soggetto_id)))
     CROSS JOIN LATERAL ( SELECT (count(*))::integer AS articoli_numero
           FROM shop.articoli_vendibili_categorie avc
          WHERE (avc.categoria_id = c.id)) n);
```

</div>


---
{% include-markdown "signature-core.md" %}
