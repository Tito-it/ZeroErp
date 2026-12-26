{% include-markdown "it/dbzero/vendite/manual/fn_fattura_partita_sdi.md" %}
# ⚙️ Funzione `fn_fattura_partita_sdi`

```sql
CREATE FUNCTION fn_fattura_partita_sdi(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_fattura_partita_sdi(p_fattura_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT (EXISTS ( SELECT 1
            FROM (vendite.fatture_sdi t
              LEFT JOIN config.stati_sdi s ON ((s.id = t.stato_sdi_id)))
           WHERE ((t.fattura_id = fn_fattura_partita_sdi.p_fattura_id) AND ((s.codice_interno)::text IS DISTINCT FROM 'DA_INVIARE'::text)))) AS "exists";
END

COMMENT ON FUNCTION vendite.fn_fattura_partita_sdi(p_fattura_id bigint)
IS 'Vero se la fattura e'' partita per lo SDI: ha almeno un tentativo in vendite.fatture_sdi in uno stato diverso da DA_INVIARE (inviata, consegnata, scartata, e ogni stato che si aggiunga). Il tentativo ancora da inviare non conta: il file non e'' uscito. Un tentativo il cui stato non si risolve conta come partito. Una fattura partita non si recupera e il suo numero non si libera; la leggono script.fn_check_fatture_recuperabili e chi deve sapere se la fattura e'' uscita. Id nullo o fattura senza tentativi: falso. STABLE, SECURITY INVOKER: vede i tentativi che la RLS di chi chiama mostra, e un verbo che decide su questa risposta la chiede da proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
