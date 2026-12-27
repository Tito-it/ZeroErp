{% include-markdown "it/dbzero/script/manual/vw_lotto_documento_righe.md" %}
# 🔍 View `vw_lotto_documento_righe`

> 📝 **Descrizione**
>
> Quale bozza di fattura di un lotto contiene righe di quale documento: la terna (lotto, fattura, gruppo_key), distinta. La stessa relazione si legge nei due versi: quali bozze tocca un documento, per cancellarle, e quali documenti contiene una bozza, per dire chi viene trascinato (script.fn_gruppi_trascinati_da_uscita). ⛔ La chiave del gruppo si calcola sulle righe di vendite.commesse_attivita (vendite.fn_gruppo_fatturabile_key_di_attivita), raggiunte da attivita_fatturabili.commessa_attivita_id: calcolata sull'attivita' fatturabile darebbe una chiave che non aggancia nessun gruppo. ⚠️ security_invoker: commesse_attivita ha la RLS e attivita_fatturabili no, quindi quel JOIN e' anche il perimetro.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW script.vw_lotto_documento_righe
WITH (security_invoker=true) AS
SELECT DISTINCT lf.lotto_id,
    fr.fattura_id,
    vendite.fn_gruppo_fatturabile_key_di_attivita(ca.sorgente_tipo_id, ca.segment_key, ca.commessa_id) AS gruppo_key
   FROM (((vendite.fatturazione_lotti_fatture lf
     JOIN vendite.fatture_righe fr ON ((fr.fattura_id = lf.fattura_id)))
     JOIN vendite.attivita_fatturabili af ON ((af.fattura_riga_id = fr.id)))
     JOIN vendite.commesse_attivita ca ON ((ca.id = af.commessa_attivita_id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
