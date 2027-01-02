{% include-markdown "it/dbzero/vendite/manual/vw_commesse_attivita_emittibilita.md" %}
# 🔍 View `vw_commesse_attivita_emittibilita`

> 📝 **Descrizione**
>
> Sede unica del criterio «questa riga di commessa puo' entrare in un giro di fatturazione, e se no perche'»: una riga per riga di commessa. La leggono vendite.fn_list_emittibili_lane (filtra classe = PRONTA), vendite.fn_list_commesse_emittibili (quali commesse visitare), vendite.fn_emit_attivita_fatturabili_da_commessa (quali righe emettere) e vendite.fn_diagnostica_gruppi_fatturabili (conta per classe): il criterio sta qui e in nessuno di loro, cosi' chi filtra e chi conta rispondono la stessa cosa. classe_emittibilita descrive la riga, commessa_emittibile la testata, e chi decide dichiara quali dei due usa. Sei classi: EMESSA, ANNULLATA, RIFIUTATA, NON_APPROVATA, TRATTENUTA, PRONTA. Trattengono in due: un lotto pre-fiscale che ha in carico il documento (vendite.vw_documenti_trattenuti_da_lotto), per le righe fino alla sua competenza; una correzione di fattura aperta (vendite.correzioni_fatture), a nome del lotto di quella fattura, per le attivita' che le stavano sopra e per le altre dello stesso documento fino alla sua competenza. trattenuta_da_lotti e' NULL se nessuno trattiene, altrimenti l'elenco ordinato dei lotti; per il lotto che trattiene la riga e' pronta (vendite.fn_classe_emittibilita_per_giro). Non contiene il perimetro della domanda: tetto di competenza, conto, utility, azienda, corsia e gruppi dipendono da chi chiede. security_invoker.

> 🔒 **Opzioni di sicurezza**: `security_invoker=on` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW vendite.vw_commesse_attivita_emittibilita
WITH (security_invoker=on) AS
SELECT ca.id AS commessa_attivita_id,
    co.id AS commessa_id,
    co.codice AS commessa_codice,
    sc.codice_interno AS commessa_stato_codice_interno,
    COALESCE(sc.descrizione, sc.codice) AS commessa_stato_descrizione,
    sc.emittibile AS commessa_emittibile,
    vendite.fn_gruppo_fatturabile_key_di_attivita(ca.sorgente_tipo_id, ca.segment_key, ca.commessa_id) AS gruppo_key,
    ca.competenza_mese,
    ca.tipo_doc_fiscale_id,
    co.emittente_soggetto_ruolo_id,
    co.utility_id,
    co.billing_account_id,
    co.fatturazione_immediata,
    ca.stato_emissione,
    ca.stato_approvazione,
    (
        CASE
            WHEN ((ca.stato_emissione)::text = 'EMESSA'::text) THEN 'EMESSA'::text
            WHEN ((ca.stato_emissione)::text = 'ANNULLATA'::text) THEN 'ANNULLATA'::text
            WHEN ((ca.stato_approvazione)::text = 'RIFIUTATA'::text) THEN 'RIFIUTATA'::text
            WHEN ((ca.stato_approvazione)::text <> 'APPROVATA'::text) THEN 'NON_APPROVATA'::text
            WHEN (trat.lotti IS NOT NULL) THEN 'TRATTENUTA'::text
            ELSE 'PRONTA'::text
        END)::character varying AS classe_emittibilita,
    trat.lotti AS trattenuta_da_lotti
   FROM (((vendite.commesse_attivita ca
     JOIN vendite.commesse co ON ((co.id = ca.commessa_id)))
     JOIN vendite.stati_commessa sc ON ((sc.id = co.stato_commessa_id)))
     LEFT JOIN LATERAL ( SELECT array_agg(x.lotto_id ORDER BY x.lotto_id) AS lotti
           FROM ( SELECT t.lotto_id
                   FROM vendite.vw_documenti_trattenuti_da_lotto t
                  WHERE ((t.gruppo_key = vendite.fn_gruppo_fatturabile_key_di_attivita(ca.sorgente_tipo_id, ca.segment_key, ca.commessa_id)) AND (t.lotto_competenza_mese >= ca.competenza_mese))
                UNION
                 SELECT c.lotto_id
                   FROM (vendite.correzioni_fatture c
                     JOIN vendite.correzioni_fatture_attivita r ON ((r.correzione_id = c.id)))
                  WHERE ((c.chiusa_il IS NULL) AND ((r.commessa_attivita_id = ca.id) OR ((r.gruppo_key = vendite.fn_gruppo_fatturabile_key_di_attivita(ca.sorgente_tipo_id, ca.segment_key, ca.commessa_id)) AND (c.competenza_mese >= ca.competenza_mese))))) x) trat ON (true));
```

</div>


---
{% include-markdown "signature-core.md" %}
