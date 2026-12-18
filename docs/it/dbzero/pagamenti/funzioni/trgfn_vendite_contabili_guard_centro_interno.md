{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_guard_centro_interno.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_guard_centro_interno`

```sql
CREATE FUNCTION trgfn_vendite_contabili_guard_centro_interno()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_guard_centro_interno()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_centro pagamenti.centri_riscossione.codice%TYPE;
BEGIN
    -- Scopo: una distinta che non e' prodotta dal sistema non sta su un
    --   centro interno. Quali distinte guardare lo dice il WHEN del
    --   trigger. Un centro mancante lo rifiuta il NOT NULL, uno
    --   inesistente il trigger dei padri.
    SELECT cr.codice
      INTO v_centro
      FROM pagamenti.centri_riscossione cr
     WHERE cr.id = NEW.centro_riscossione_id
       AND (cr.is_fondo_fattura OR cr.is_compensazione);

    IF FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.trgfn_vendite_contabili_guard_centro_interno',
            'E_CONTABILE_CENTRO_INTERNO',
            jsonb_build_object('campo', 'centro_riscossione_id',
                               'centro_riscossione_id', NEW.centro_riscossione_id,
                               'origine', NEW.origine),
            NULL::uuid,
            v_centro::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_guard_centro_interno()
IS 'Guard del centro di una distinta contabile alla nascita: su un centro interno (fondi fattura, compensazioni) nascono solo le distinte prodotte dal sistema (origine GENERATA); una manuale o un''automatica riceve E_CONTABILE_CENTRO_INTERNO. Cio'' che si registra su quei centri salda il documento ma non conta come denaro entrato. Scatta solo all''inserimento: centro e origine di una distinta non cambiano. La stessa regola sui canali la tiene pagamenti.trgfn_enti_incasso_guard_centro_interno.';
```

</div>

---
{% include-markdown "signature-core.md" %}
