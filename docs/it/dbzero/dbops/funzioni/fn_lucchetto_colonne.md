{% include-markdown "it/dbzero/dbops/manual/fn_lucchetto_colonne.md" %}
# ⚙️ Funzione `fn_lucchetto_colonne`

```sql
CREATE FUNCTION fn_lucchetto_colonne(p_tabella regclass, p_id text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_lucchetto_colonne(p_tabella regclass, p_id text)
 RETURNS text[]
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT COALESCE(array_agg(DISTINCT o.colonna ORDER BY o.colonna), ARRAY[]::text[]) AS "coalesce"
    FROM dbops.fn_lucchetto_colonne_origine(fn_lucchetto_colonne.p_tabella, fn_lucchetto_colonne.p_id) o(colonna, origine, codice_errore, trigger_nome);
END

COMMENT ON FUNCTION dbops.fn_lucchetto_colonne(p_tabella regclass, p_id text)
IS 'Il lucchetto di colonna di una riga: array ordinato e senza doppi delle colonne di p_tabella che non si modificano sulla riga p_id. E'' la proiezione di dbops.fn_lucchetto_colonne_origine, la sede del lucchetto: le colonne bloccate da un trigger di lock vivo (dbops.vw_non_editable_fields, codice_interno compreso) e quelle delle regole condizionali attive di dbops.lock_columns_conditional che valgono per la riga. p_id NULL e'' una domanda senza riga: una regola condizionale attiva conta come bloccata. Una tabella che non esiste da'' un array vuoto. STABLE, SECURITY INVOKER. La chiamano dbops.fn_non_editable_fields (il form, per schema e nome) e script.fn_doc_testata_in_stato (le capability delle testate dei documenti).';
```

</div>

---
{% include-markdown "signature-core.md" %}
