{% include-markdown "it/dbzero/documenti/manual/fn_documento_generato_superato.md" %}
# ⚙️ Funzione `fn_documento_generato_superato`

```sql
CREATE FUNCTION fn_documento_generato_superato(p_documento_generato_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION documenti.fn_documento_generato_superato(p_documento_generato_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT (EXISTS ( SELECT 1
            FROM documenti.documenti_generati_eventi e
           WHERE ((e.documento_generato_id = fn_documento_generato_superato.p_documento_generato_id) AND ((e.evento_tipo)::text = 'SUPERATO'::text)))) AS "exists";
END

COMMENT ON FUNCTION documenti.fn_documento_generato_superato(p_documento_generato_id bigint)
IS 'Vero se il documento generato e'' superato: ha un evento SUPERATO in documenti.documenti_generati_eventi. Lo scrive la procedura di recupero dei numeri (vendite.fn_recupera_numeri_fatture) sulle stampe delle fatture liberate: il file resta, ma porta un numero che la fattura non ha piu''. L''evento non si toglie: una stampa superata lo resta, e la fattura rinumerata si stampa di nuovo. Una stampa superata non si spedisce per email (script.fn_motivo_stampa_non_spedibile). Id nullo o documento senza eventi: falso. STABLE, SECURITY INVOKER: vede gli eventi che la RLS di chi chiama mostra, e un guard che decide su questa risposta la chiede da proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
