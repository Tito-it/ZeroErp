{% include-markdown "it/dbzero/script/manual/fn_doc_indirizzi_sede.md" %}
# ⚙️ Funzione `fn_doc_indirizzi_sede`

```sql
CREATE FUNCTION fn_doc_indirizzi_sede(p_documento character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_doc_indirizzi_sede(p_documento character varying)
 RETURNS TABLE(schema_tabella name, tabella name, colonna_fk name)
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
-- rev 2026-10-20 (20261020-49, brief-db-grammatica-unica-documenti, 2d G-6):
--   ritirata la colonna ambito: era la traduzione del documento nel
--   plurale degli indirizzi, e dal 20261020-47 l'ambito e' il codice
--   del documento stesso; firma e RETURNS TABLE ancorati.

-- ⚠️ Tipo nudo DICHIARATO: p_documento e' un selettore senza colonna
--   di vocabolario (lo stesso di script.fn_get_stato_testata_documento).
--   Schema, tabella e colonna sono nomi del catalogo: ancorati li'.
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dove stanno gli indirizzi di un documento. Zero righe =
    --   selettore ignoto: decide il chiamante.
    -- ⭐ IMMUTABLE: e' una mappa scritta qui, non legge tabelle.
    -- =========================================================
    RETURN QUERY
    SELECT v.s::name, v.t::name, v.fk::name
      FROM (VALUES
          ('DDT_VENDITA', 'vendite', 'ddt_indirizzi',                 'ddt_id'),
          ('ORDINE_VENDITA', 'vendite', 'ordini_indirizzi',              'ordine_id'),
          ('PREVENTIVO', 'vendite', 'preventivi_indirizzi',          'preventivo_id'),
          ('OFFERTA_COMMERCIALE', 'vendite', 'offerte_commerciali_indirizzi', 'offerta_id'),
          ('CONTRATTO',  'vendite', 'contratti_indirizzi',           'contratto_id'),
          ('FATTURA',    'vendite', 'fatture_indirizzi',             'fattura_id')
      ) AS v(doc, s, t, fk)
     WHERE v.doc = p_documento;
END;
$function$

COMMENT ON FUNCTION script.fn_doc_indirizzi_sede(p_documento character varying)
IS 'Dove stanno gli indirizzi di un documento: schema e tabella dei suoi *_indirizzi e la colonna verso la testata. p_documento e'' il codice della sorgente: DDT_VENDITA, ORDINE_VENDITA, PREVENTIVO, OFFERTA_COMMERCIALE, CONTRATTO, FATTURA. Zero righe = codice ignoto, decide il chiamante. Schema e nome separati e non un regclass: il testo di un regclass dipende dal search_path, e qui finisce in un format(%I). La leggono vendite.trgfn_doc_indirizzi_guard_cliente, vendite.trgfn_doc_indirizzi_seguono_cliente, vendite.fn_doc_indirizzo_default e script.fn_check_indirizzi_documento_cliente. IMMUTABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
