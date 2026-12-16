{% include-markdown "it/dbzero/pagamenti/manual/trgfn_enti_incasso_emittente.md" %}
# ⚙️ Funzione `trgfn_enti_incasso_emittente`

```sql
CREATE FUNCTION trgfn_enti_incasso_emittente()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_enti_incasso_emittente()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- Scopo: l'azienda del canale e' il titolare del suo conto. Si riscrive
    --   sempre, anche se chi scrive ne ha indicata una.
    -- Uso: BEFORE INSERT OR UPDATE OF conto, azienda. Il nome del trigger viene
    --   prima di a10_guard_emittente_scope, che giudica questa colonna.
    -- Un conto mancante lo rifiuta il NOT NULL, uno inesistente il trigger dei padri (a09).
    IF num_nulls(NEW.soggetto_ruolo_conto_bancario_id) = 1 THEN
        RETURN NEW;
    END IF;

    SELECT ef.soggetto_ruolo_id
      INTO NEW.emittente_soggetto_ruolo_id
      FROM anagrafiche.soggetti_ruoli_conti_bancari src
      JOIN anagrafiche.emittenti_fiscali ef ON ef.soggetto_ruolo_id = src.soggetto_ruolo_id
     WHERE src.id = NEW.soggetto_ruolo_conto_bancario_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.trgfn_enti_incasso_emittente',
            'E_ENTE_INCASSO_CONTO_NON_DI_EMITTENTE',
            jsonb_build_object(
                'campo', 'soggetto_ruolo_conto_bancario_id',
                'soggetto_ruolo_conto_bancario_id', NEW.soggetto_ruolo_conto_bancario_id,
                'codice', NEW.codice),
            NULL::uuid,
            NEW.codice);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_enti_incasso_emittente()
IS 'Scrive l''azienda di un canale d''incasso (emittente_soggetto_ruolo_id): il titolare del suo conto. Un conto che non e'' di una nostra azienda e'' E_ENTE_INCASSO_CONTO_NON_DI_EMITTENTE. Un conto mancante lo rifiuta il NOT NULL della colonna.';
```

</div>

---
{% include-markdown "signature-core.md" %}
