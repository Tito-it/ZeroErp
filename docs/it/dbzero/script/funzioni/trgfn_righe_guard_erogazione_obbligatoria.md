{% include-markdown "it/dbzero/script/manual/trgfn_righe_guard_erogazione_obbligatoria.md" %}
# ⚙️ Funzione `trgfn_righe_guard_erogazione_obbligatoria`

```sql
CREATE FUNCTION trgfn_righe_guard_erogazione_obbligatoria()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_righe_guard_erogazione_obbligatoria()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: rifiutare una riga di contratto o di offerta che si fattura
--   (ogni tipo che non e' ESCLUSIONE) senza tipo_erogazione.
-- Uso:   BEFORE INSERT OR UPDATE OF tipo_erogazione, tipo_eccezione
--        FOR EACH ROW, fascia _a10_, su vendite.contratti_righe e
--        vendite.offerte_commerciali_eccezioni.
-- TG_ARGV[0]: nome della colonna del documento padre ('contratto_id',
--   'offerta_id'), solo per il contesto dell'errore.
DECLARE
    v_col_padre text := TG_ARGV[0];
BEGIN
    IF NEW.tipo_erogazione IS NOT NULL
       OR NEW.tipo_eccezione::text = 'ESCLUSIONE' THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'vendite',
        TG_NAME::text,
        'E_RIGA_EROGAZIONE_OBBLIGATORIA',
        jsonb_build_object(
            'campo',          'tipo_erogazione',
            'riga_id',        NEW.id,
            v_col_padre,      to_jsonb(NEW) -> v_col_padre,
            'articolo_id',    NEW.articolo_id,
            'tipo_eccezione', NEW.tipo_eccezione),
        NULL::uuid,
        VARIADIC ARRAY[]::text[]);

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_righe_guard_erogazione_obbligatoria()
IS 'Guard di vendite.contratti_righe e vendite.offerte_commerciali_eccezioni: una riga che si fattura, cioe'' di ogni tipo tranne ESCLUSIONE, vuole tipo_erogazione. Rifiuto E_RIGA_EROGAZIONE_OBBLIGATORIA, campo tipo_erogazione. Sull''ESCLUSIONE e'' vuota, come gli altri dati di vendita (script.trgfn_righe_guard_esclusione_senza_dati). Una funzione per le due tabelle gemelle: il passaggio da offerta a contratto ricopia l''erogazione, e la regola dev''essere la stessa ai due capi. TG_ARGV[0] = colonna del documento padre, solo per il contesto. Trigger BEFORE INSERT OR UPDATE OF tipo_erogazione, tipo_eccezione, fascia a10: parla prima dei CHECK chk_contrighe_erogazione_per_tipo_eccezione e chk_offerte_eccezioni_erogazione_per_tipo_eccezione, che restano la rete.';
```

</div>

---
{% include-markdown "signature-core.md" %}
