# 🔍 View `vw_articoli_vendibili_lista`

> 📝 **Descrizione**
>
> Gli articoli messi in vendita nel negozio dell'area clienti, per l'operatore: una riga per riga di shop.articoli_vendibili, cioe' una per articolo e azienda, piu' quella comune a tutte le aziende. Sorgente della lista configurabile shop.articoli_vendibili. Colonne: articolo_vendibile_id; l'articolo (articolo_id, articolo_codice, articolo_descrizione, articolo_attivo); l'azienda della riga (emittente_soggetto_ruolo_id, emittente_ragione_sociale), vuota sulla riga comune, che generale dichiara; vendibile (la riga dell'azienda vince su quella comune, anche per togliere dalla vendita) e omaggio; le categorie della riga (categorie: i nomi, nell'ordine del negozio; categorie_numero); immagini_numero, le immagini dell'articolo; data_update. Si scrive con shop.fn_vendibile_scrivi. security_invoker: decide la row level security della tabella.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW shop.vw_articoli_vendibili_lista
WITH (security_invoker=true) AS
SELECT av.id AS articolo_vendibile_id,
    av.articolo_id,
    a.codice AS articolo_codice,
    a.descrizione AS articolo_descrizione,
    a.attivo AS articolo_attivo,
    av.emittente_soggetto_ruolo_id,
    s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
    (av.emittente_soggetto_ruolo_id IS NULL) AS generale,
    av.vendibile,
    av.omaggio,
    cat.categorie,
    cat.categorie_numero,
    img.immagini_numero,
    av.data_update
   FROM (((((shop.articoli_vendibili av
     JOIN catalogo.articoli a ON ((a.id = av.articolo_id)))
     LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON ((sr_ef.id = av.emittente_soggetto_ruolo_id)))
     LEFT JOIN anagrafiche.soggetti s_ef ON ((s_ef.id = sr_ef.soggetto_id)))
     CROSS JOIN LATERAL ( SELECT string_agg((c.descrizione)::text, ', '::text ORDER BY c.ordine, (c.descrizione)::text, c.id) AS categorie,
            (count(*))::integer AS categorie_numero
           FROM (shop.articoli_vendibili_categorie avc
             JOIN shop.categorie c ON ((c.id = avc.categoria_id)))
          WHERE (avc.articolo_vendibile_id = av.id)) cat)
     CROSS JOIN LATERAL ( SELECT (count(*))::integer AS immagini_numero
           FROM catalogo.articoli_immagini i
          WHERE (i.articolo_id = av.articolo_id)) img);
```

</div>


---
{% include-markdown "signature-core.md" %}
