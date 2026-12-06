{% include-markdown "it/dbzero/dbops/manual/fn_non_editable_fields.md" %}
# ⚙️ Funzione `fn_non_editable_fields`

```sql
CREATE FUNCTION fn_non_editable_fields(p_schema text, p_table text, p_record_id text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_non_editable_fields(p_schema text, p_table text, p_record_id text)
 RETURNS text[]
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT dbops.fn_lucchetto_colonne(to_regclass(format('%I.%I'::text, p_schema, p_table)), p_record_id) AS fn_lucchetto_colonne;
END

COMMENT ON FUNCTION dbops.fn_non_editable_fields(p_schema text, p_table text, p_record_id text)
IS 'I campi non modificabili di una riga, per il form: dbops.fn_lucchetto_colonne sulla tabella (p_schema, p_table) e sulla riga p_record_id, cioe'' l''array ordinato e senza doppi delle colonne bloccate da un trigger di lock vivo (dbops.vw_non_editable_fields, codice_interno compreso) piu'' quelle delle regole condizionali attive di dbops.lock_columns_conditional che valgono per la riga. Una tabella o uno schema che non esistono danno l''array vuoto; p_record_id NULL conta come bloccate le colonne delle regole condizionali attive. La firma per schema e nome e'' quella che chiama il backend; la regola sta nel building block. STABLE, SECURITY INVOKER: legge lo stato di oggi con i privilegi di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
