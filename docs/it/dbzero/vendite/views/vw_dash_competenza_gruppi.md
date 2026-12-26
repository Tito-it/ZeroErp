{% include-markdown "it/dbzero/vendite/manual/vw_dash_competenza_gruppi.md" %}
# 🔍 View `vw_dash_competenza_gruppi`

> 📝 **Descrizione**
>
> I documenti da emettere di una competenza, un gruppo per riga, con l'esito dell'ULTIMO tentativo di fatturazione (ultimo_esito, ultimo_errore_codice, ultimo_errore_messaggio, ultimo_errore_quando, ultimo_lotto_codice). L'esito si legge da vendite.fatturazione_lotti_esiti, che c'e' anche sui giri che non dichiarano un perimetro (i giri di massa): un documento fallito ha il suo segno comunque sia nato il giro. Il segno NON spegne stadio ne' commessa_emittibile: dice che un tentativo e' fallito, non che il documento non si possa fatturare. Il legame e' (documento, mese di competenza): senza il mese, il documento di settembre erediterebbe l'errore di agosto. documento_apribile dice se la sorgente del documento si apre (config.sorgenti.apribile), e il numero del documento si risolve solo quando lo e'. emissione_blocco_reason dice perche' un gruppo DA_EMETTERE non si emette adesso: TRATTENUTO_DA_LOTTO (un lotto vivo lo trattiene) oppure SOGGETTO_DA_VERIFICARE (il cliente del conto di fatturazione e' da verificare, e il cancello della fattura, script.fn_check_fattura_emettibile, la fermerebbe). Il secondo motivo lo dice la stessa regola del cancello, dal suo nucleo INVOKER (anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile), col perimetro di chi legge. Quando valgono tutti e due vince TRATTENUTO_DA_LOTTO; il bersaglio del soggetto, emissione_blocco_soggetto_id, si scrive comunque. security_invoker: chi legge vede il suo perimetro.

> 🔒 **Opzioni di sicurezza**: `security_invoker=on` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW vendite.vw_dash_competenza_gruppi
WITH (security_invoker=on) AS
WITH aggregato AS (
         SELECT a.competenza_mese,
            a.gruppo_key,
            a.sorgente_tipo_id,
            a.sorgente_uid,
            a.commessa_id,
            a.commessa_codice,
            a.emittente_soggetto_ruolo_id,
            a.cliente_display,
            a.stadio,
            a.commessa_emittibile,
            a.commessa_stato_codice_interno,
            a.commessa_stato_descrizione,
            a.billing_account_id,
            a.ba_fatturazione_id,
            a.commessa_anno,
            a.commessa_progressivo,
            count(*) AS n_attivita,
            COALESCE(sum(a.valore), (0)::numeric) AS valore,
            min(a.data_attivita) AS data_attivita_min,
            max(a.data_attivita) AS data_attivita_max,
            bool_or(((a.tipo_movimento)::text = 'ONERE'::text)) AS ha_oneri,
            array_agg(DISTINCT a.registro_id) AS registri_ids,
            min((a.registro_codice)::text) AS registro_codice_unico,
            min(a.data_documento_prevista) AS data_prevista_unica,
            bool_or(a.emissione_trattenuta) AS trattenuto,
            min(a.emissione_trattenuta_da_lotti[1]) AS lotto_blocco_id
           FROM vendite.vw_dash_competenza_attivita a
          GROUP BY a.competenza_mese, a.gruppo_key, a.sorgente_tipo_id, a.sorgente_uid, a.commessa_id, a.commessa_codice, a.emittente_soggetto_ruolo_id, a.cliente_display, a.stadio, a.commessa_emittibile, a.commessa_stato_codice_interno, a.commessa_stato_descrizione, a.billing_account_id, a.ba_fatturazione_id, a.commessa_anno, a.commessa_progressivo
        )
 SELECT g.competenza_mese,
    g.gruppo_key,
    COALESCE(s.codice_interno, 'ONERI_COMMESSA'::character varying) AS tipo_gruppo,
    s.apribile AS documento_apribile,
    COALESCE(doc.documento_numero, g.commessa_codice, g.gruppo_key) AS riferimento,
    g.commessa_id,
    g.commessa_codice,
    g.emittente_soggetto_ruolo_id,
    g.cliente_display,
    g.stadio,
    g.n_attivita,
    g.valore,
    g.data_attivita_min,
    g.data_attivita_max,
    g.ha_oneri,
    g.sorgente_tipo_id,
    g.sorgente_uid,
    g.commessa_emittibile,
    g.commessa_stato_codice_interno,
    g.commessa_stato_descrizione,
    doc.documento_id,
    g.ba_fatturazione_id,
    ba_fatt.codice AS ba_codice_fatturazione,
    sog.ragione_sociale_completa AS cliente_fatturazione_display,
    sog.id_fiscale_univoco_cf_piva AS id_fiscale,
    s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
    g.registri_ids,
    (cardinality(g.registri_ids))::smallint AS registri_n,
        CASE
            WHEN (cardinality(g.registri_ids) = 1) THEN g.registro_codice_unico
            ELSE NULL::text
        END AS registro_codice,
        CASE
            WHEN (cardinality(g.registri_ids) = 1) THEN g.data_prevista_unica
            ELSE NULL::date
        END AS data_documento_prevista,
    esito.stato_esecuzione AS ultimo_esito,
    esito.errore_codice AS ultimo_errore_codice,
    esito.errore_messaggio AS ultimo_errore_messaggio,
    esito.errore_quando AS ultimo_errore_quando,
    esito.lotto_codice AS ultimo_lotto_codice,
        CASE
            WHEN g.trattenuto THEN 'TRATTENUTO_DA_LOTTO'::text
            WHEN (sv.soggetto_id IS NOT NULL) THEN 'SOGGETTO_DA_VERIFICARE'::text
            ELSE NULL::text
        END AS emissione_blocco_reason,
        CASE
            WHEN g.trattenuto THEN 'vendite.emissione.blocco_reason.trattenuto_da_lotto'::text
            WHEN (sv.soggetto_id IS NOT NULL) THEN 'vendite.emissione.blocco_reason.soggetto_da_verificare'::text
            ELSE NULL::text
        END AS emissione_blocco_reason_key,
    g.lotto_blocco_id AS emissione_blocco_lotto_id,
    fb.lotto_codice AS emissione_blocco_lotto_codice,
    esito.lotto_id AS ultimo_lotto_id,
    esito.lotto_stato AS ultimo_lotto_stato,
    esito.lotto_pre_fiscale AS ultimo_lotto_pre_fiscale,
    sv.soggetto_id AS emissione_blocco_soggetto_id,
    g.commessa_anno,
    g.commessa_progressivo,
        CASE
            WHEN (doc.documento_numero IS NOT NULL) THEN num.anno
            ELSE g.commessa_anno
        END AS riferimento_anno,
        CASE
            WHEN (doc.documento_numero IS NOT NULL) THEN (num.serie)::character varying(8)
            ELSE NULL::character varying(8)
        END AS riferimento_serie,
        CASE
            WHEN (doc.documento_numero IS NOT NULL) THEN num.progressivo
            ELSE g.commessa_progressivo
        END AS riferimento_progressivo
   FROM (((((((((((aggregato g
     LEFT JOIN config.sorgenti s ON ((s.id = g.sorgente_tipo_id)))
     LEFT JOIN LATERAL vendite.fn_get_sorgente_documento_ref(g.sorgente_tipo_id, g.sorgente_uid) doc(documento_id, documento_numero) ON (s.apribile))
     LEFT JOIN LATERAL vendite.fn_get_documento_progressivo(s.codice_interno, doc.documento_id) num(anno, serie, progressivo) ON (true))
     LEFT JOIN anagrafiche.billing_account ba_fatt ON ((ba_fatt.id = g.ba_fatturazione_id)))
     LEFT JOIN anagrafiche.soggetti_ruoli sr_fatt ON ((sr_fatt.id = ba_fatt.soggetto_ruolo_id)))
     LEFT JOIN anagrafiche.soggetti sog ON ((sog.id = sr_fatt.soggetto_id)))
     LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON ((sr_ef.id = g.emittente_soggetto_ruolo_id)))
     LEFT JOIN anagrafiche.soggetti s_ef ON ((s_ef.id = sr_ef.soggetto_id)))
     CROSS JOIN LATERAL ( SELECT
                CASE
                    WHEN ((g.stadio)::text = 'DA_EMETTERE'::text) THEN anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile(g.ba_fatturazione_id)
                    ELSE NULL::uuid
                END AS soggetto_id
         OFFSET 0) sv)
     LEFT JOIN LATERAL ( SELECT le.stato_esecuzione,
            le.errore_codice,
            le.errore_messaggio,
            le.errore_quando,
            f.lotto_codice,
            f.lotto_id,
            f.stato_codice_interno AS lotto_stato,
            f.pre_fiscale AS lotto_pre_fiscale
           FROM (vendite.fatturazione_lotti_esiti le
             JOIN vendite.vw_lotti_fase f ON ((f.lotto_id = le.lotto_id)))
          WHERE ((le.gruppo_key = g.gruppo_key) AND (f.lotto_competenza_mese = g.competenza_mese))
          ORDER BY COALESCE(le.errore_quando, le.data_update) DESC, le.id DESC
         LIMIT 1) esito ON (true))
     LEFT JOIN vendite.vw_lotti_fase fb ON ((fb.lotto_id = g.lotto_blocco_id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
