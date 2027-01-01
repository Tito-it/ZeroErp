{% include-markdown "it/dbzero/vendite/manual/fn_fatture_legami.md" %}
# ⚙️ Funzione `fn_fatture_legami`

```sql
CREATE FUNCTION fn_fatture_legami(p_fattura_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_fatture_legami(p_fattura_ids bigint[])
 RETURNS TABLE(fattura_id bigint, tipo character varying, famiglia character varying, descrizione character varying, tabella text, tramite_id bigint, record_id bigint, stato text, controparte_fattura_id bigint, controparte_stato character varying, nel_gruppo boolean, chi_disfa character varying, ferma_pulizia boolean, ferma_recupero boolean, come_si_disfa text, ordine integer)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 WITH g AS MATERIALIZED (
          SELECT DISTINCT u.id
            FROM unnest(fn_fatture_legami.p_fattura_ids) u(id)
           WHERE (u.id IS NOT NULL)
         ), l(fattura_id, tipo, tramite_id, record_id, controparte_fattura_id, stato) AS (
          SELECT t.fattura_id,
             'RIGA'::text AS "?column?",
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_righe t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT s.fattura_id,
             'RIGA_PARTE_SPEZZATA'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM ((g
              JOIN vendite.fatture_righe s ON ((s.fattura_id = g.id)))
              JOIN vendite.fatture_righe t ON ((t.riga_capofila_id = s.id)))
         UNION ALL
          SELECT s.fattura_id,
             'RIGA_ATTO'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM ((g
              JOIN vendite.fatture_atti s ON ((s.fattura_id = g.id)))
              JOIN vendite.fatture_righe t ON ((t.fattura_atto_id = s.id)))
         UNION ALL
          SELECT t.fattura_id,
             'ATTO'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_atti t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT t.fattura_id,
             'RIEPILOGO_IVA'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_riepiloghi_iva t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT t.fattura_id,
             'RATA'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_scadenze t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT t.fattura_id,
             'INDIRIZZO'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_indirizzi t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT t.target_id,
             'NOTA_TESTATA'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM (g
              JOIN vendite.note_fatture t ON ((t.target_id = g.id)))
           WHERE (t.target_riga_id IS NULL)
         UNION ALL
          SELECT s.fattura_id,
             'NOTA_RIGA'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM ((g
              JOIN vendite.fatture_righe s ON ((s.fattura_id = g.id)))
              JOIN vendite.note_fatture t ON ((t.target_riga_id = s.id)))
         UNION ALL
          SELECT t.fattura_id,
             'RETTIFICA_TESTATA'::text,
             NULL::bigint AS int8,
             t.id,
             t.rettificata_id,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_rettifiche t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT t.fattura_id,
             'DIARIO'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_log t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT t.fattura_id,
             'RICHIESTA_MAIL'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             t.stato
            FROM (g
              JOIN shop.fatture_mail_richieste t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT t.id,
             'ARROTONDAMENTO'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             ( SELECT sf.codice_interno
                    FROM config.stati_doc_fiscale sf
                   WHERE (sf.id = t.stato_doc_fiscale_id)) AS codice_interno
            FROM (g
              JOIN vendite.fatture t ON ((t.id = g.id)))
           WHERE (vendite.fn_contributo_arrotondamento(t.arrotondamento_precedente, t.arrotondamento_attuale) <> (0)::numeric)
         UNION ALL
          SELECT t.id,
             'NUMERO'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             ( SELECT sf.codice_interno
                    FROM config.stati_doc_fiscale sf
                   WHERE (sf.id = t.stato_doc_fiscale_id)) AS codice_interno
            FROM (g
              JOIN vendite.fatture t ON ((t.id = g.id)))
           WHERE (t.numero IS NOT NULL)
         UNION ALL
          SELECT t.fattura_id,
             'FONDO_APPLICATO'::text,
             NULL::bigint AS int8,
             t.id,
             t.riferimento_fattura_id,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_fondi_fattura t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT t.fattura_figlia_id,
             'FONDO_ATTO_RICEVUTO'::text,
             NULL::bigint AS int8,
             t.id,
             t.fattura_sorgente_id,
             t.stato
            FROM (g
              JOIN vendite.fatture_fondi_fattura_source t ON ((t.fattura_figlia_id = g.id)))
         UNION ALL
          SELECT s.fattura_figlia_id,
             'FONDO_IMPORTO_DI_ATTO'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM ((g
              JOIN vendite.fatture_fondi_fattura_source s ON ((s.fattura_figlia_id = g.id)))
              JOIN vendite.fatture_fondi_fattura t ON ((t.fondo_source_id = s.id)))
         UNION ALL
          SELECT s.fattura_figlia_id,
             'DISTINTA_RIGA_DI_FONDO'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             ( SELECT rs.codice_interno
                    FROM pagamenti.vendite_contabili_righe_stati rs
                   WHERE (rs.id = t.stato_id)) AS codice_interno
            FROM ((g
              JOIN vendite.fatture_fondi_fattura_source s ON ((s.fattura_figlia_id = g.id)))
              JOIN pagamenti.vendite_contabili_righe t ON ((t.fondo_source_id = s.id)))
         UNION ALL
          SELECT t.fattura_id,
             'PLAFOND'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM (g
              JOIN anagrafiche.soggetti_titoli_iva_movimenti t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT s.fattura_id,
             'PLAFOND_RIGA'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM ((g
              JOIN vendite.fatture_righe s ON ((s.fattura_id = g.id)))
              JOIN anagrafiche.soggetti_titoli_iva_movimenti t ON ((t.fattura_riga_id = s.id)))
         UNION ALL
          SELECT t.sorgente_id,
             'CODA_STAMPA'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             t.stato
            FROM (g
              JOIN vendite.fatture_stampa_coda t ON ((t.sorgente_id = g.id)))
         UNION ALL
          SELECT t.sorgente_id,
             'PDF'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             t.stato
            FROM (g
              JOIN documenti.documenti_generati t ON ((t.sorgente_id = g.id)))
           WHERE (t.sorgente_tipo_id = ( SELECT so.id
                    FROM config.sorgenti so
                   WHERE ((so.codice_interno)::text = 'FATTURA'::text)))
         UNION ALL
          SELECT t.fattura_id,
             'SDI_TENTATIVO'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             ( SELECT ss.codice_interno
                    FROM config.stati_sdi ss
                   WHERE (ss.id = t.stato_sdi_id)) AS codice_interno
            FROM (g
              JOIN vendite.fatture_sdi t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT s.fattura_id,
             'SDI_EVENTO'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             ( SELECT ss.codice_interno
                    FROM config.stati_sdi ss
                   WHERE (ss.id = t.stato_sdi_id)) AS codice_interno
            FROM ((g
              JOIN vendite.fatture_sdi s ON ((s.fattura_id = g.id)))
              JOIN vendite.fatture_sdi_eventi t ON ((t.fattura_sdi_id = s.id)))
         UNION ALL
          SELECT t.fattura_id,
             'LOTTO'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             t.stato_esecuzione
            FROM (g
              JOIN vendite.fatturazione_lotti_fatture t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT s.fattura_id,
             'ATTIVITA_FATTURATA'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             t.stato_esecuzione
            FROM ((g
              JOIN vendite.fatture_righe s ON ((s.fattura_id = g.id)))
              JOIN vendite.attivita_fatturabili t ON ((t.fattura_riga_id = s.id)))
         UNION ALL
          SELECT t.fattura_id,
             'CONSUMO'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             t.stato_calcolo
            FROM (g
              JOIN vendite.attivita_consumi t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT s.fattura_id,
             'NOTA_CREDITO_RIGA'::text,
             s.id,
             t.id,
             t.fattura_id,
             NULL::text AS text
            FROM ((g
              JOIN vendite.fatture_righe s ON ((s.fattura_id = g.id)))
              JOIN vendite.fatture_righe t ON ((t.riga_rettificata_id = s.id)))
         UNION ALL
          SELECT t.rettificata_id,
             'NOTA_CREDITO_TESTATA'::text,
             NULL::bigint AS int8,
             t.id,
             t.fattura_id,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_rettifiche t ON ((t.rettificata_id = g.id)))
         UNION ALL
          SELECT s.fattura_id,
             'ATTIVITA_DI_RETTIFICA'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             t.stato_esecuzione
            FROM ((g
              JOIN vendite.fatture_righe s ON ((s.fattura_id = g.id)))
              JOIN vendite.attivita_fatturabili t ON ((t.fattura_riga_rettificata_id = s.id)))
         UNION ALL
          SELECT s.fattura_id,
             'COMMESSA_DI_RETTIFICA'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             t.stato_emissione
            FROM ((g
              JOIN vendite.fatture_righe s ON ((s.fattura_id = g.id)))
              JOIN vendite.commesse_attivita t ON ((t.fattura_riga_rettificata_id = s.id)))
         UNION ALL
          SELECT s.fattura_id,
             'ACCREDITO_RESO'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM ((g
              JOIN vendite.fatture_righe s ON ((s.fattura_id = g.id)))
              JOIN vendite.resi_righe_accrediti t ON ((t.fattura_riga_rettificata_id = s.id)))
         UNION ALL
          SELECT t.fattura_sorgente_id,
             'FONDO_ATTO_DATO'::text,
             NULL::bigint AS int8,
             t.id,
             t.fattura_figlia_id,
             t.stato
            FROM (g
              JOIN vendite.fatture_fondi_fattura_source t ON ((t.fattura_sorgente_id = g.id)))
         UNION ALL
          SELECT t.riferimento_fattura_id,
             'FONDO_RIFERIMENTO'::text,
             NULL::bigint AS int8,
             t.id,
             t.fattura_id,
             NULL::text AS text
            FROM (g
              JOIN vendite.fatture_fondi_fattura t ON ((t.riferimento_fattura_id = g.id)))
         UNION ALL
          SELECT t.fattura_origine_id,
             'RIPORTO_ORIGINE'::text,
             NULL::bigint AS int8,
             t.id,
             t.fattura_destinazione_id,
             t.stato
            FROM (g
              JOIN pagamenti.sistemazioni t ON ((t.fattura_origine_id = g.id)))
         UNION ALL
          SELECT t.fattura_destinazione_id,
             'RIPORTO_DESTINAZIONE'::text,
             NULL::bigint AS int8,
             t.id,
             t.fattura_origine_id,
             t.stato
            FROM (g
              JOIN pagamenti.sistemazioni t ON ((t.fattura_destinazione_id = g.id)))
         UNION ALL
          SELECT s.fattura_figlia_id,
             'RIPORTO_SU_FONDO'::text,
             s.id,
             t.id,
             t.fattura_origine_id,
             t.stato
            FROM ((g
              JOIN vendite.fatture_fondi_fattura_source s ON ((s.fattura_figlia_id = g.id)))
              JOIN pagamenti.sistemazioni t ON ((t.fondo_source_id = s.id)))
         UNION ALL
          SELECT t.fattura_id,
             'INCASSO'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM (g
              JOIN pagamenti.vendite_movimenti t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT s.fattura_id,
             'INCASSO_RATA'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             NULL::text AS text
            FROM ((g
              JOIN vendite.fatture_scadenze s ON ((s.fattura_id = g.id)))
              JOIN pagamenti.vendite_movimenti t ON ((t.scadenza_id = s.id)))
         UNION ALL
          SELECT t.fattura_id,
             'DISTINTA_RIGA'::text,
             NULL::bigint AS int8,
             t.id,
             NULL::bigint AS int8,
             ( SELECT rs.codice_interno
                    FROM pagamenti.vendite_contabili_righe_stati rs
                   WHERE (rs.id = t.stato_id)) AS codice_interno
            FROM (g
              JOIN pagamenti.vendite_contabili_righe t ON ((t.fattura_id = g.id)))
         UNION ALL
          SELECT s.fattura_id,
             'DISTINTA_RIGA_RATA'::text,
             s.id,
             t.id,
             NULL::bigint AS int8,
             ( SELECT rs.codice_interno
                    FROM pagamenti.vendite_contabili_righe_stati rs
                   WHERE (rs.id = t.stato_id)) AS codice_interno
            FROM ((g
              JOIN vendite.fatture_scadenze s ON ((s.fattura_id = g.id)))
              JOIN pagamenti.vendite_contabili_righe t ON ((t.scadenza_id = s.id)))
         )
  SELECT l.fattura_id,
     l.tipo,
     v.famiglia,
     v.descrizione,
     v.tabella,
     l.tramite_id,
     l.record_id,
     l.stato,
     l.controparte_fattura_id,
     x.controparte_stato,
     x.nel_gruppo,
     v.chi_disfa,
     (((v.chi_disfa)::text = ANY ((ARRAY['RECUPERO'::character varying, 'NESSUNO'::character varying])::text[])) OR (((v.chi_disfa)::text = 'CONTROPARTE'::text) AND (NOT x.nel_gruppo))),
     (((v.chi_disfa)::text = 'NESSUNO'::text) OR (((v.chi_disfa)::text = 'CONTROPARTE'::text) AND (NOT x.nel_gruppo))),
     v.come_si_disfa,
     v.ordine
    FROM ((l
      JOIN vendite.tipi_legami_fattura v ON (((v.codice_interno)::text = l.tipo)))
      CROSS JOIN LATERAL ( SELECT (EXISTS ( SELECT 1
                    FROM g
                   WHERE (g.id = l.controparte_fattura_id))) AS nel_gruppo,
             ( SELECT sc.codice_interno
                    FROM (vendite.fatture fc
                      JOIN config.stati_doc_fiscale sc ON ((sc.id = fc.stato_doc_fiscale_id)))
                   WHERE (fc.id = l.controparte_fattura_id)) AS controparte_stato) x);
END

COMMENT ON FUNCTION vendite.fn_fatture_legami(p_fattura_ids bigint[])
IS 'I legami di un gruppo di fatture: una riga per ogni cosa attaccata a una delle fatture chieste (un suo pezzo, cio'' che un passo della pipeline le ha fatto, un legame con altro). Il tipo, la famiglia, chi lo disfa e come vengono da vendite.tipi_legami_fattura; un ramo per tipo. record_id e'' il record della sede (tabella) e stato il suo stato, dove la sede ne ha uno (codice interno, o il testo della colonna di stato; NULL dove non c''e''); tramite_id il satellite per cui passa (riga, rata, tentativo SDI, atto di fondo), NULL se il legame punta alla fattura; controparte_fattura_id la fattura dall''altra parte, dove c''e'', e controparte_stato il suo stato fiscale; nel_gruppo dice se quella fattura e'' fra le chieste. ferma_pulizia: il legame ferma un verbo d''uscita ordinario (chi_disfa RECUPERO o NESSUNO, o CONTROPARTE fuori dal gruppo). ferma_recupero: ferma anche la procedura di recupero (NESSUNO, o CONTROPARTE fuori dal gruppo). E'' la regola del tipo: i controlli sul singolo record restano nei loro verbi. L''atto di fondo si legge dalla fattura che lo riceve. Array nullo o vuoto: nessuna riga. SECURITY INVOKER: vede i legami che la RLS di chi chiama mostra. Sta a parte dalla lineage dei documenti (vendite.fn_documento_lineage_archi), che risponde a un''altra domanda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
