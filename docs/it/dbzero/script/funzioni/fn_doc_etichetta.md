{% include-markdown "it/dbzero/script/manual/fn_doc_etichetta.md" %}
# ⚙️ Funzione `fn_doc_etichetta`

```sql
CREATE FUNCTION fn_doc_etichetta(p_documento character varying, p_testata_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_doc_etichetta(p_documento character varying, p_testata_id bigint)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: il nome di un documento da mettere in una frase per l'operatore.
--   L'etichetta e' quella di script.fn_get_stato_testata_documento; se la
--   testata non c'e' (zero righe), la parola della sorgente e l'id.
DECLARE
    v_etichetta text;   -- composta: vedi RETURNS
BEGIN
    SELECT t.etichetta
      INTO v_etichetta
      FROM script.fn_get_stato_testata_documento(p_documento, p_testata_id) t;

    IF v_etichetta IS NULL THEN
        SELECT so.etichetta || ' #' || p_testata_id::text
          INTO v_etichetta
          FROM config.sorgenti so
         WHERE so.codice_interno = p_documento;
    END IF;

    RETURN v_etichetta;
END;
$function$

COMMENT ON FUNCTION script.fn_doc_etichetta(p_documento character varying, p_testata_id bigint)
IS 'BB: il nome di un documento da mettere in una frase per l''operatore. Rende l''etichetta di script.fn_get_stato_testata_documento («Ordine 2026/15»; il preventivo porta anche la revisione); se la testata non c''e'' ripiega sulla parola della sorgente e l''id («Ordine #12», da config.sorgenti.etichetta). NULL se l''id e'' NULL. Un codice che il lettore non gestisce solleva E_DOC_TIPO_NON_GESTITO, come il lettore. Serve a chi vuole solo il testo: chi deve sapere se la testata esiste legge il lettore, dove zero righe vuol dire assente. La leggono script.fn_articolo_riga_contesto, script.trgfn_doc_righe_guard_data_consegna e script.trgfn_doc_testata_guard_data_consegna_righe. plpgsql, STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
