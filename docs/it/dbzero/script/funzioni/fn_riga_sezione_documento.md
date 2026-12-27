{% include-markdown "it/dbzero/script/manual/fn_riga_sezione_documento.md" %}
# ⚙️ Funzione `fn_riga_sezione_documento`

```sql
CREATE FUNCTION fn_riga_sezione_documento(p_articolo_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_riga_sezione_documento(p_articolo_id uuid)
 RETURNS smallint
 LANGUAGE sql
 STABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT (
         CASE
             WHEN (EXISTS ( SELECT 1
                FROM catalogo.articoli a
               WHERE ((a.id = fn_riga_sezione_documento.p_articolo_id) AND (a.causale_onere_id IS NOT NULL)))) THEN 2
             ELSE 1
         END)::smallint AS int2;
END

COMMENT ON FUNCTION script.fn_riga_sezione_documento(p_articolo_id uuid)
IS 'Building block: la sezione del documento di una riga di vendita, 1 articoli e 2 oneri. L''ordine di preventivo, ordine, DDT, reso e fattura, a video e in stampa, e'' sezione, poi posizione: gli oneri dopo gli articoli. Una riga e'' un onere quando il suo articolo e'' un articolo-onere (catalogo.articoli.causale_onere_id valorizzata), su ogni documento: sul preventivo «non merce» comprende anche servizi e canoni, che non sono oneri. Articolo NULL o assente: 1, mai NULL. Sede unica della regola: la leggono le viste di riga (vendite.vw_preventivi_righe_dettaglio, vw_ordini_righe_dettaglio, vw_ddt_righe_dettaglio, vw_resi_righe_dettaglio, vw_fattura_righe_lista), script.fn_documento_riga_vicina, il verbo vendite.fn_documento_riga_scambia e il backend. BEGIN ATOMIC, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
