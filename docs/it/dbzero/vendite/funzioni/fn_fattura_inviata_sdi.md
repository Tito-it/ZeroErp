{% include-markdown "it/dbzero/vendite/manual/fn_fattura_inviata_sdi.md" %}
# ⚙️ Funzione `fn_fattura_inviata_sdi`

```sql
CREATE FUNCTION fn_fattura_inviata_sdi(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_fattura_inviata_sdi(p_fattura_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT COALESCE(( SELECT ((s.codice_interno)::text = ANY ((ARRAY['INVIATA'::character varying, 'CONSEGNATA'::character varying])::text[]))
            FROM (vendite.fatture_sdi t
              LEFT JOIN config.stati_sdi s ON ((s.id = t.stato_sdi_id)))
           WHERE (t.fattura_id = fn_fattura_inviata_sdi.p_fattura_id)
           ORDER BY t.tentativo_num DESC
          LIMIT 1), false) AS "coalesce";
END

COMMENT ON FUNCTION vendite.fn_fattura_inviata_sdi(p_fattura_id bigint)
IS 'Vero se la fattura e'' stata inviata allo SDI: il suo ultimo tentativo in vendite.fatture_sdi (il tentativo_num piu'' alto) e'' nello stato INVIATA o CONSEGNATA. Lo scarto non e'' un invio, e gli stati DA_INVIARE e IN_INVIO non lo sono ancora: dopo uno scarto la fattura torna non inviata finche'' il tentativo nuovo non esce. Uno stato che non si risolve, o uno aggiunto al vocabolario, non conta come inviato. E'' la domanda opposta a vendite.fn_fattura_partita_sdi: la'' basta un dubbio per non liberare il numero, qui serve la certezza per spedire il PDF. Una fattura non inviata non si spedisce per email (script.fn_motivo_stampa_non_spedibile). Id nullo o fattura senza tentativi: falso. STABLE, SECURITY INVOKER: vede i tentativi che la RLS di chi chiama mostra, e un guard che decide su questa risposta la chiede da proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
