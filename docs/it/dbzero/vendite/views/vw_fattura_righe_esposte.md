{% include-markdown "it/dbzero/vendite/manual/vw_fattura_righe_esposte.md" %}
# 🔍 View `vw_fattura_righe_esposte`

> 📝 **Descrizione**
>
> Rappresentazione di una fattura per ogni uscita verso l'esterno: PDF, XML SDI, portale. Non è la sola vista di stampa: tutte le uscite leggono da qui, così dicono lo stesso dettaglio. vendite.fatture_righe resta il dettaglio, questa vista ne dà la sintesi.
>
> Il kit: tipo_riga KIT_PADRE è la testa, che non ha una riga sua e si compone dai pezzi; KIT_COMPONENTE sono i pezzi esposti, a livello 1, con la kit_key e l'ordinamento della testa e kit_riga_nr = il suo riga_nr. I modi sono in fatture_righe.kit_esposizione. NASCOSTO: il pezzo non compare e il valore sta nella testa. DESCRITTIVO: compare senza prezzo né importo (NULL) e il valore sta nella testa. VALORIZZATO: compare con prezzo, sconto e importo suoi, fuori dalla testa.
>
> La testa è una per fattura, kit_key, articolo del kit, IVA, billing account di destinazione e periodo: lo stesso kit con due aliquote o su due periodi ha due teste. Il suo nome è quello del primo pezzo, per riga_nr, che ne porta uno: pezzi dello stesso kit con nomi diversi stanno sotto una testa sola. riga_nr è quello del primo pezzo. L'importo è la somma dei pezzi non valorizzati, e il prezzo unitario è importo diviso quantità; senza pezzi non valorizzati sono NULL, non zero. Quantità e unità di misura sono quelle della riga del kit sul documento (fatture_righe.kit_qta, kit_uom_id), se tutti i componenti dicono lo stesso numero di kit; altrimenti NULL, come in una nota di credito parziale.
>
> Il totale del documento non cambia al variare dell'esposizione: ogni pezzo conta nella testa o sulla sua riga. Chi somma gli importi somma tutte le righe che ne hanno uno, a qualunque livello.
>
> La riga spezzata dal plafond di un titolo IVA esce come due righe a livello 0, ognuna col suo imponibile e con lo stesso ordinamento, quello della capofila; la parte ha tipo_riga PARTE_PLAFOND e riga_capofila_id. Non si sommano: una linea di fattura elettronica porta una sola aliquota e una sola natura. Un pezzo di kit che è anche parte di plafond esce nei rami del kit.
>
> ha_periodo (competenza_dal diversa da competenza_al) dice se la riga ha un periodo da stampare. esposizione e kit_riga_nr sono NULL sulle righe sciolte. Ordine di lettura: ordinamento, livello, riga_nr.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW vendite.vw_fattura_righe_esposte
WITH (security_invoker=true) AS
WITH kit_componente AS NOT MATERIALIZED (
         SELECT r.fattura_id,
            r.kit_key,
            r.iva_id,
            r.dest_billing_account_id,
            r.kit_articolo_padre_id,
            (array_agg(r.kit_descrizione_padre ORDER BY (r.kit_descrizione_padre IS NULL), r.riga_nr))[1] AS kit_descrizione_padre,
            min(r.riga_nr) FILTER (WHERE (r.kit_descrizione_padre IS NOT NULL)) AS riga_nr_nome,
            r.competenza_dal,
            r.competenza_al,
            r.articolo_id,
            min(r.riga_nr) AS riga_nr_min,
            sum(r.kit_qta) AS kit_qta,
            min(r.kit_uom_id) AS kit_uom_min,
            max(r.kit_uom_id) AS kit_uom_max,
            sum(r.imponibile_riga) FILTER (WHERE ((r.kit_esposizione)::text <> 'VALORIZZATO'::text)) AS imponibile_resto,
            max((r.iva_natura)::text) AS iva_natura
           FROM vendite.fatture_righe r
          WHERE (r.kit_key IS NOT NULL)
          GROUP BY r.fattura_id, r.kit_key, r.iva_id, r.dest_billing_account_id, r.kit_articolo_padre_id, r.competenza_dal, r.competenza_al, r.articolo_id
        ), kit AS NOT MATERIALIZED (
         SELECT c.fattura_id,
            c.kit_key,
            c.iva_id,
            c.dest_billing_account_id,
            c.kit_articolo_padre_id AS articolo_padre_id,
            ((array_agg(c.kit_descrizione_padre ORDER BY c.riga_nr_nome))[1])::character varying(200) AS descrizione_padre,
            c.competenza_dal,
            c.competenza_al,
            min(c.riga_nr_min) AS riga_nr_padre,
                CASE
                    WHEN (min(c.kit_uom_min) = max(c.kit_uom_max)) THEN max(c.kit_uom_max)
                    ELSE NULL::bigint
                END AS uom_id,
                CASE
                    WHEN (min(c.kit_qta) = max(c.kit_qta)) THEN max(c.kit_qta)
                    ELSE NULL::numeric
                END AS qta,
            sum(c.imponibile_resto) AS imponibile_totale,
            max(c.iva_natura) AS iva_natura
           FROM kit_componente c
          GROUP BY c.fattura_id, c.kit_key, c.iva_id, c.dest_billing_account_id, c.kit_articolo_padre_id, c.competenza_dal, c.competenza_al
        )
 SELECT r.fattura_id,
        CASE
            WHEN (r.riga_capofila_id IS NOT NULL) THEN 'PARTE_PLAFOND'::text
            ELSE 'NORMALE'::text
        END AS tipo_riga,
    r.riga_nr,
    COALESCE(cap.riga_nr, r.riga_nr) AS ordinamento,
    (0)::smallint AS livello,
    r.id AS fatture_righe_id,
    r.articolo_id,
    r.descrizione,
    r.uom_id,
    r.qta,
    r.prezzo_unitario,
    r.sconto_percentuale,
    r.iva_id,
    r.iva_natura,
    r.imponibile_riga AS imponibile,
    r.dest_billing_account_id,
    NULL::text AS kit_key,
    r.riga_capofila_id,
    NULL::character varying AS esposizione,
    NULL::integer AS kit_riga_nr,
    r.competenza_dal,
    r.competenza_al,
    (r.competenza_dal <> r.competenza_al) AS ha_periodo
   FROM (vendite.fatture_righe r
     LEFT JOIN vendite.fatture_righe cap ON ((cap.id = r.riga_capofila_id)))
  WHERE (r.kit_key IS NULL)
UNION ALL
 SELECT k.fattura_id,
    'KIT_PADRE'::text AS tipo_riga,
    k.riga_nr_padre AS riga_nr,
    k.riga_nr_padre AS ordinamento,
    (0)::smallint AS livello,
    NULL::bigint AS fatture_righe_id,
    k.articolo_padre_id AS articolo_id,
    k.descrizione_padre AS descrizione,
    k.uom_id,
    k.qta,
        CASE
            WHEN (COALESCE(k.qta, (0)::numeric) = (0)::numeric) THEN NULL::numeric
            ELSE (k.imponibile_totale / k.qta)
        END AS prezzo_unitario,
    NULL::numeric AS sconto_percentuale,
    k.iva_id,
    k.iva_natura,
    k.imponibile_totale AS imponibile,
    k.dest_billing_account_id,
    k.kit_key,
    NULL::bigint AS riga_capofila_id,
    NULL::character varying AS esposizione,
    k.riga_nr_padre AS kit_riga_nr,
    k.competenza_dal,
    k.competenza_al,
    (k.competenza_dal <> k.competenza_al) AS ha_periodo
   FROM kit k
UNION ALL
 SELECT r.fattura_id,
    'KIT_COMPONENTE'::text AS tipo_riga,
    r.riga_nr,
    k.riga_nr_padre AS ordinamento,
    (1)::smallint AS livello,
    r.id AS fatture_righe_id,
    r.articolo_id,
    r.descrizione,
    r.uom_id,
    r.qta,
        CASE
            WHEN ((r.kit_esposizione)::text = 'VALORIZZATO'::text) THEN r.prezzo_unitario
            ELSE NULL::numeric
        END AS prezzo_unitario,
        CASE
            WHEN ((r.kit_esposizione)::text = 'VALORIZZATO'::text) THEN r.sconto_percentuale
            ELSE NULL::numeric
        END AS sconto_percentuale,
    r.iva_id,
    r.iva_natura,
        CASE
            WHEN ((r.kit_esposizione)::text = 'VALORIZZATO'::text) THEN r.imponibile_riga
            ELSE NULL::numeric
        END AS imponibile,
    r.dest_billing_account_id,
    r.kit_key,
    r.riga_capofila_id,
    r.kit_esposizione AS esposizione,
    k.riga_nr_padre AS kit_riga_nr,
    r.competenza_dal,
    r.competenza_al,
    (r.competenza_dal <> r.competenza_al) AS ha_periodo
   FROM (vendite.fatture_righe r
     JOIN kit k ON (((k.fattura_id = r.fattura_id) AND (k.kit_key = r.kit_key) AND (NOT (k.iva_id IS DISTINCT FROM r.iva_id)) AND (NOT (k.dest_billing_account_id IS DISTINCT FROM r.dest_billing_account_id)) AND (k.competenza_dal = r.competenza_dal) AND (k.competenza_al = r.competenza_al))))
  WHERE ((r.kit_key IS NOT NULL) AND ((r.kit_esposizione)::text <> 'NASCOSTO'::text));
```

</div>


---
{% include-markdown "signature-core.md" %}
