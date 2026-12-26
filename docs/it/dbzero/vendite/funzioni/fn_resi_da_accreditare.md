{% include-markdown "it/dbzero/vendite/manual/fn_resi_da_accreditare.md" %}
# ⚙️ Funzione `fn_resi_da_accreditare`

```sql
CREATE FUNCTION fn_resi_da_accreditare(p_ddt_ids bigint[], p_ordine_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_resi_da_accreditare(p_ddt_ids bigint[] DEFAULT NULL::bigint[], p_ordine_ids bigint[] DEFAULT NULL::bigint[])
 RETURNS TABLE(resi_riga_id bigint, reso_id bigint, reso_uid uuid, reso_numero character varying, data date, emittente_fiscale_id bigint, billing_account_id bigint, ba_codice character varying, destinatario_soggetto_ruolo_id bigint, destinatario_denominazione text, articolo_id uuid, descrizione character varying, quantita numeric, qta_operativa numeric, uom_operativa_id bigint, motivo character varying, ddt_riga_id bigint, ddt_id bigint, ddt_numero character varying, ordine_riga_id bigint, tenuti numeric, fatturati numeric, accredito_dovuto numeric, etichetta character varying, gia_accreditato numeric, blocco_codice character varying, annullo_blocco_codice character varying, reso_anno smallint, reso_progressivo bigint, ddt_anno smallint, ddt_serie character varying, ddt_progressivo bigint)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 WITH righe_in AS MATERIALIZED (
          SELECT dr_1.id AS ddt_riga_id,
             dr_1.ddt_id
            FROM vendite.ddt_righe dr_1
           WHERE (dr_1.ddt_id = ANY (fn_resi_da_accreditare.p_ddt_ids))
         UNION
          SELECT dr_1.id,
             dr_1.ddt_id
            FROM ((vendite.ordini_righe orr
              JOIN vendite.ordini_righe_fulfillment f ON ((f.ordine_riga_id = orr.id)))
              JOIN vendite.ddt_righe dr_1 ON ((dr_1.id = f.ddt_riga_id)))
           WHERE (orr.ordine_id = ANY (fn_resi_da_accreditare.p_ordine_ids))
         ), acc AS (
          SELECT p.ddt_riga_id,
             p.tenuti,
             p.fatturato AS fatturati,
             (- p.differenza) AS accredito_partita
            FROM vendite.fn_partite_merce(NULL::bigint[], NULL::bigint[]) p(ddt_riga_id, ddt_id, ddt_uid, articolo_id, is_composito, ordine_riga_id, ordine_id, origine, fatturabile, consegnato, reso, in_riconsegna, tenuti, fatturato_merce, fatturato_da_ordine, fatturato, misurabile, differenza, stato, e_riconsegna, sospetto_duplicato_ordine, rettificato, riconsegna_quota_nuova)
           WHERE ((p.differenza < (0)::numeric) AND ((fn_resi_da_accreditare.p_ddt_ids IS NULL) AND (fn_resi_da_accreditare.p_ordine_ids IS NULL)))
         UNION ALL
          SELECT p.ddt_riga_id,
             p.tenuti,
             p.fatturato,
             (- p.differenza)
            FROM vendite.fn_partite_merce(( SELECT COALESCE(array_agg(DISTINCT s.ddt_id), '{}'::bigint[]) AS "coalesce"
                    FROM righe_in s), NULL::bigint[]) p(ddt_riga_id, ddt_id, ddt_uid, articolo_id, is_composito, ordine_riga_id, ordine_id, origine, fatturabile, consegnato, reso, in_riconsegna, tenuti, fatturato_merce, fatturato_da_ordine, fatturato, misurabile, differenza, stato, e_riconsegna, sospetto_duplicato_ordine, rettificato, riconsegna_quota_nuova)
           WHERE ((p.differenza < (0)::numeric) AND (NOT ((fn_resi_da_accreditare.p_ddt_ids IS NULL) AND (fn_resi_da_accreditare.p_ordine_ids IS NULL))))
         ), eff AS (
          SELECT e.resi_riga_id,
             e.reso_id,
             e.ddt_riga_id,
             e.ordine_riga_id,
             e.riapre_residuo,
             e.quantita,
             vendite.fn_resi_riga_accreditato_partita(e.resi_riga_id) AS gia_accreditato
            FROM (vendite.vw_resi_righe_effettive e
              JOIN righe_in s ON ((s.ddt_riga_id = e.ddt_riga_id)))
           WHERE (NOT ((fn_resi_da_accreditare.p_ddt_ids IS NULL) AND (fn_resi_da_accreditare.p_ordine_ids IS NULL)))
         UNION ALL
          SELECT e.resi_riga_id,
             e.reso_id,
             e.ddt_riga_id,
             e.ordine_riga_id,
             e.riapre_residuo,
             e.quantita,
             vendite.fn_resi_riga_accreditato_partita(e.resi_riga_id) AS fn_resi_riga_accreditato_partita
            FROM vendite.vw_resi_righe_effettive e
           WHERE ((fn_resi_da_accreditare.p_ddt_ids IS NULL) AND (fn_resi_da_accreditare.p_ordine_ids IS NULL))
         ), dist AS (
          SELECT e.resi_riga_id,
             e.reso_id,
             e.ddt_riga_id,
             e.ordine_riga_id,
             e.riapre_residuo,
             e.quantita AS qta_resa,
             e.gia_accreditato,
             a.tenuti,
             a.fatturati,
             GREATEST((0)::numeric, LEAST(GREATEST((0)::numeric, (e.quantita - e.gia_accreditato)), (a.accredito_partita - COALESCE(sum(GREATEST((0)::numeric, (e.quantita - e.gia_accreditato))) OVER (PARTITION BY e.ddt_riga_id ORDER BY e.resi_riga_id ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), (0)::numeric)))) AS accredito_dovuto
            FROM (eff e
              JOIN acc a ON ((a.ddt_riga_id = e.ddt_riga_id)))
         )
  SELECT x.resi_riga_id,
     r.id AS reso_id,
     r.uid AS reso_uid,
     r.numero AS reso_numero,
     r.data,
     r.emittente_fiscale_id,
     r.billing_account_id,
     ba.codice AS ba_codice,
     r.destinatario_soggetto_ruolo_id,
     s_dest.ragione_sociale_completa AS destinatario_denominazione,
     rr.articolo_id,
     rr.descrizione,
     rr.quantita,
     rr.qta_operativa,
     rr.uom_operativa_id,
     rr.motivo,
     x.ddt_riga_id,
     dr.ddt_id,
     d.numero AS ddt_numero,
     x.ordine_riga_id,
     x.tenuti,
     x.fatturati,
     x.accredito_dovuto,
     (
         CASE
             WHEN (x.riapre_residuo AND (vendite.fn_resi_riga_residuo_riconsegna(x.resi_riga_id) > (0)::numeric)) THEN 'FACOLTATIVA'::text
             ELSE 'DOVUTA'::text
         END)::character varying AS etichetta,
     x.gia_accreditato,
     (
         CASE
             WHEN (x.gia_accreditato > (0)::numeric) THEN 'GIA_ACCREDITATO'::text
             ELSE NULL::text
         END)::character varying AS blocco_codice,
     (((script.fn_check_accredito_annullabile(x.resi_riga_id) -> 0) ->> 'reason'::text))::character varying AS annullo_blocco_codice,
     r.anno AS reso_anno,
     r.progressivo AS reso_progressivo,
     d.anno AS ddt_anno,
     d.serie AS ddt_serie,
     d.progressivo AS ddt_progressivo
    FROM (((((((dist x
      JOIN vendite.resi_righe rr ON ((rr.id = x.resi_riga_id)))
      JOIN vendite.resi r ON ((r.id = x.reso_id)))
      JOIN anagrafiche.soggetti_ruoli sr_dest ON ((sr_dest.id = r.destinatario_soggetto_ruolo_id)))
      JOIN anagrafiche.soggetti s_dest ON ((s_dest.id = sr_dest.soggetto_id)))
      LEFT JOIN anagrafiche.billing_account ba ON ((ba.id = r.billing_account_id)))
      JOIN vendite.ddt_righe dr ON ((dr.id = x.ddt_riga_id)))
      JOIN vendite.ddt d ON ((d.id = dr.ddt_id)))
   WHERE (x.accredito_dovuto > (0)::numeric);
END

COMMENT ON FUNCTION vendite.fn_resi_da_accreditare(p_ddt_ids bigint[], p_ordine_ids bigint[])
IS 'La coda degli accrediti ristretta alle righe di bolla dei documenti chiesti: le righe di reso per cui il conto della merce dichiara un accredito ancora dovuto. vendite.vw_resi_da_accreditare ne è la proiezione senza filtro. p_ddt_ids sono le bolle, p_ordine_ids gli ordini evasi dalla riga di bolla resa: una riga che evade due ordini sta nella coda di tutti e due. Tutti e due NULL = la coda intera; array vuoto = nessuna riga; tutti e due valorizzati = l''unione. Le partite vengono da vendite.fn_partite_merce; la quota si ripartisce fra le righe di reso della stessa riga di bolla in ordine di resi_riga_id, sulla quantità ancora accreditabile (resa meno già accreditata), quindi una riga esce dalla coda appena è accreditata. BEGIN ATOMIC: le dipendenze sono in pg_depend. I due modi, tutta la coda e per documento, stanno in UNION ALL perché il primo resti espanso nel piano di chi legge. SECURITY INVOKER: vale il perimetro di chi legge, salvo quando la chiama vendite.fn_resi_riga_tetti_accredito, che gira come proprietario. reso_anno, reso_progressivo, ddt_anno, ddt_serie e ddt_progressivo servono a ordinare per numero.';
```

</div>

---
{% include-markdown "signature-core.md" %}
