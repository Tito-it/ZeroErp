{% include-markdown "it/dbzero/vendite/manual/fn_fatture_cliente_da_risolvere.md" %}
# ⚙️ Funzione `fn_fatture_cliente_da_risolvere`

```sql
CREATE FUNCTION fn_fatture_cliente_da_risolvere(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_fatture_cliente_da_risolvere(p_fattura_id bigint)
 RETURNS TABLE(fattura_id bigint, numero bigint, motivo text)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT o.id,
     o.numero,
         CASE
             WHEN ((u.codice_interno)::text = 'SCARTATA'::text) THEN 'scartata dallo SDI'::text
             ELSE 'in correzione'::text
         END AS text
    FROM ((vendite.fatture f
      JOIN vendite.fatture o ON (((o.billing_account_id = f.billing_account_id) AND (o.emittente_soggetto_ruolo_id = f.emittente_soggetto_ruolo_id) AND (o.id <> f.id) AND (o.numero IS NOT NULL))))
      LEFT JOIN LATERAL ( SELECT s.codice_interno
            FROM (vendite.fatture_sdi t
              JOIN config.stati_sdi s ON ((s.id = t.stato_sdi_id)))
           WHERE (t.fattura_id = o.id)
           ORDER BY t.tentativo_num DESC
          LIMIT 1) u ON (true))
   WHERE ((f.id = fn_fatture_cliente_da_risolvere.p_fattura_id) AND (((u.codice_interno)::text = 'SCARTATA'::text) OR ((o.registro_id = f.registro_id) AND (EXISTS ( SELECT 1
            FROM vendite.correzioni_fatture c
           WHERE ((c.fattura_id = o.id) AND (c.chiusa_il IS NULL)))))))
   ORDER BY o.data, o.numero, o.id;
END

COMMENT ON FUNCTION vendite.fn_fatture_cliente_da_risolvere(p_fattura_id bigint)
IS 'Le altre fatture numerate dello stesso cliente e della stessa azienda che vanno risolte prima di numerare questa, dalla piu'' vecchia, col motivo in una frase: «scartata dallo SDI», se l''ultimo tentativo in vendite.fatture_sdi e'' SCARTATA; «in correzione», se ha una correzione aperta in vendite.correzioni_fatture ed e'' dello stesso registro. Nessuna riga: si puo'' numerare. Una scartata esce dall''elenco quando la chiusura della sua correzione apre un tentativo nuovo. La leggono vendite.fn_assign_numero_fattura, che si ferma, e vendite.fn_snapshot_fattura_lotto, che segnala. STABLE, SECURITY INVOKER: legge sotto la RLS di chi chiama, e le fatture sono della stessa azienda di quella che si numera.';
```

</div>

---
{% include-markdown "signature-core.md" %}
