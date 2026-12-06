{% include-markdown "it/dbzero/pratiche/manual/fn_definizione_pubblicata.md" %}
# ⚙️ Funzione `fn_definizione_pubblicata`

```sql
CREATE FUNCTION fn_definizione_pubblicata(p_tipo_prestazione_id integer, p_emittente_fiscale_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_definizione_pubblicata(p_tipo_prestazione_id integer, p_emittente_fiscale_id bigint DEFAULT NULL::bigint)
 RETURNS integer
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT wd.id
    FROM pratiche.workflow_definizioni wd
   WHERE ((wd.tipo_prestazione_id = fn_definizione_pubblicata.p_tipo_prestazione_id) AND ((wd.stato)::text = 'PUBBLICATA'::text) AND ((wd.emittente_fiscale_id = fn_definizione_pubblicata.p_emittente_fiscale_id) OR (wd.emittente_fiscale_id IS NULL)))
   ORDER BY (wd.emittente_fiscale_id IS NULL), wd.id
  LIMIT 1;
END

COMMENT ON FUNCTION pratiche.fn_definizione_pubblicata(p_tipo_prestazione_id integer, p_emittente_fiscale_id bigint)
IS 'L''edizione di workflow PUBBLICATA per un tipo prestazione e un emittente: quella dell''emittente, altrimenti il preset pubblicato (emittente NULL); NULL se non ce n''e''. Non solleva: e'' la ricerca di pratiche.fn_risolvi_definizione, che la chiama e sul NULL solleva E_DEFINIZIONE_NON_TROVATA. La usa senza errore il default della definizione di pratiche.template_flussi nel passaggio di forma (pratiche.trgfn_template_flussi_default_definizione).';
```

</div>

---
{% include-markdown "signature-core.md" %}
