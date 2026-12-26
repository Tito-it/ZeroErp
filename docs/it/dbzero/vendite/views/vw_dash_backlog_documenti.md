{% include-markdown "it/dbzero/vendite/manual/vw_dash_backlog_documenti.md" %}
# 🔍 View `vw_dash_backlog_documenti`

> 📝 **Descrizione**
>
> Backlog della fatturazione (lente 2): i documenti fermi, un documento per riga e per motivo. Unisce i documenti di vendite.vw_dash_fatturazione_documenti e due rami di resi: RICONSEGNA_NON_ESEGUITA, da vendite.vw_resi_da_riconsegnare, e MERCE_RESA_GIA_FATTURATA, da vendite.vw_resi_da_accreditare con etichetta DOVUTA (le facoltative sono un'opzione, non un arretrato). Un reso misto può comparire due volte, una per motivo. Classe e azione vengono da config.motivi_fermo, e la classe FISIOLOGICO è esclusa in tutti i rami. Sui resi la misura è a conteggi: valore_fermo è NULL, mai zero. emittente_ragione_sociale si risolve da emittente_soggetto_ruolo_id o, sui resi dove è NULL, dall'emittente fiscale. L'area è il codice della sorgente (RESO_VENDITA per i resi). security_invoker: chi legge vede il suo perimetro.

> 🔒 **Opzioni di sicurezza**: `security_invoker=on` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW vendite.vw_dash_backlog_documenti
WITH (security_invoker=on) AS
WITH base AS (
         SELECT d.area,
            d.competenza_mese,
            d.documento_id,
            d.documento_uid,
            d.codice,
            d.cliente_display,
            d.emittente_fiscale_id,
            d.emittente_soggetto_ruolo_id,
            (d.valore_totale - d.valore_transitato) AS valore_fermo,
            (d.unita_totali - d.unita_transitate) AS unita_ferme,
            d.motivo_fermo,
            d.data_riferimento,
            d.stato_codice_interno,
            d.stato_codice,
            d.fase,
            d.anno,
            d.serie,
            d.progressivo
           FROM vendite.vw_dash_fatturazione_documenti d
          WHERE (d.motivo_fermo IS NOT NULL)
        UNION ALL
         SELECT 'RESO_VENDITA'::character varying AS area,
            script.fn_mese_di(q.data) AS competenza_mese,
            q.reso_id AS documento_id,
            (q.reso_uid)::text AS documento_uid,
            (q.reso_numero)::text AS codice,
            q.destinatario_denominazione AS cliente_display,
            q.emittente_fiscale_id,
            NULL::bigint AS emittente_soggetto_ruolo_id,
            NULL::numeric AS valore_fermo,
            (count(*))::integer AS unita_ferme,
            'RICONSEGNA_NON_ESEGUITA'::character varying AS motivo_fermo,
            q.data AS data_riferimento,
            sdr.codice_interno AS stato_codice_interno,
            sdr.codice AS stato_codice,
            sdr.fase,
            q.reso_anno AS anno,
            NULL::character varying(8) AS serie,
            q.reso_progressivo AS progressivo
           FROM ((vendite.vw_resi_da_riconsegnare q
             JOIN vendite.resi r2 ON ((r2.id = q.reso_id)))
             JOIN config.stati_doc_reso sdr ON ((sdr.id = r2.stato_doc_reso_id)))
          GROUP BY q.reso_id, q.reso_uid, q.reso_numero, q.reso_anno, q.reso_progressivo, q.data, q.destinatario_denominazione, q.emittente_fiscale_id, sdr.codice_interno, sdr.codice, sdr.fase
        UNION ALL
         SELECT 'RESO_VENDITA'::character varying AS area,
            script.fn_mese_di(a.data) AS competenza_mese,
            a.reso_id AS documento_id,
            (a.reso_uid)::text AS documento_uid,
            (a.reso_numero)::text AS codice,
            a.destinatario_denominazione AS cliente_display,
            a.emittente_fiscale_id,
            NULL::bigint AS emittente_soggetto_ruolo_id,
            NULL::numeric AS valore_fermo,
            (count(*))::integer AS unita_ferme,
            'MERCE_RESA_GIA_FATTURATA'::character varying AS motivo_fermo,
            a.data AS data_riferimento,
            sdr.codice_interno AS stato_codice_interno,
            sdr.codice AS stato_codice,
            sdr.fase,
            a.reso_anno AS anno,
            NULL::character varying(8) AS serie,
            a.reso_progressivo AS progressivo
           FROM ((vendite.vw_resi_da_accreditare a
             JOIN vendite.resi r3 ON ((r3.id = a.reso_id)))
             JOIN config.stati_doc_reso sdr ON ((sdr.id = r3.stato_doc_reso_id)))
          WHERE ((a.etichetta)::text = 'DOVUTA'::text)
          GROUP BY a.reso_id, a.reso_uid, a.reso_numero, a.reso_anno, a.reso_progressivo, a.data, a.destinatario_denominazione, a.emittente_fiscale_id, sdr.codice_interno, sdr.codice, sdr.fase
        )
 SELECT b.area,
    b.competenza_mese,
    b.documento_id,
    b.documento_uid,
    b.codice,
    b.cliente_display,
    b.emittente_fiscale_id,
    b.emittente_soggetto_ruolo_id,
    b.valore_fermo,
    b.unita_ferme,
    b.motivo_fermo,
    COALESCE(mf.classe, 'ANOMALIA'::character varying) AS classe,
    mf.azione,
    b.data_riferimento,
    (( SELECT script.fn_data_operativa() AS fn_data_operativa) - b.data_riferimento) AS anzianita_giorni,
    b.stato_codice_interno,
    b.stato_codice,
    b.fase,
    s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
    b.anno,
    b.serie,
    b.progressivo
   FROM ((((base b
     LEFT JOIN config.motivi_fermo mf ON ((((mf.codice_interno)::text = (b.motivo_fermo)::text) AND (mf.attivo IS TRUE))))
     LEFT JOIN anagrafiche.emittenti_fiscali ef ON ((ef.id = b.emittente_fiscale_id)))
     LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON ((sr_ef.id = COALESCE(b.emittente_soggetto_ruolo_id, ef.soggetto_ruolo_id))))
     LEFT JOIN anagrafiche.soggetti s_ef ON ((s_ef.id = sr_ef.soggetto_id)))
  WHERE ((COALESCE(mf.classe, 'ANOMALIA'::character varying))::text <> 'FISIOLOGICO'::text);
```

</div>


---
{% include-markdown "signature-core.md" %}
