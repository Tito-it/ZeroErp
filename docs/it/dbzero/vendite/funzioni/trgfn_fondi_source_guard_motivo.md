# ⚙️ Funzione `trgfn_fondi_source_guard_motivo`

```sql
CREATE FUNCTION trgfn_fondi_source_guard_motivo()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_fondi_source_guard_motivo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: un atto straordinario dice perche'. Origine MANUALE
--        (lo ha deciso una persona) o stato ANNULLATO (qualcosa
--        e' stato tolto di mezzo): senza motivo non si salva.
-- ⚠️ Non basta IS NOT NULL: un motivo di soli spazi non spiega
--        niente, come nel CHECK che questo guard precede.
-- ⭐ Il CHECK chk_fondi_source_motivo_obbligatorio resta: e' la
--        rete per le strade che il trigger non percorre.
-- Uso:   BEFORE INSERT OR UPDATE OF origine, stato, motivo
--        FOR EACH ROW, dopo il guard di transizione.
BEGIN
    IF (NEW.origine = 'MANUALE' OR NEW.stato = 'ANNULLATO')
       AND (NEW.motivo IS NULL OR btrim(NEW.motivo) = '')
    THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'trgfn_fondi_source_guard_motivo',
            'E_FONDO_MOTIVO_OBBLIGATORIO',
            jsonb_build_object(
                'operazione',          TG_OP,
                'fondo_source_id',     NEW.id,
                'fattura_sorgente_id', NEW.fattura_sorgente_id,
                'campo',               'motivo',
                'origine',             NEW.origine,
                'stato',               NEW.stato),
            NULL::uuid,
            -- La frase non ha segnaposto.
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_fondi_source_guard_motivo()
IS 'Il motivo del fondo fattura dove l''atto e'' straordinario: origine MANUALE oppure stato ANNULLATO. Senza motivo, o con un motivo di soli spazi, solleva E_FONDO_MOTIVO_OBBLIGATORIO col campo motivo. Parla prima di chk_fondi_source_motivo_obbligatorio, che resta come rete; e parla dopo trgfn_fondi_source_guard_transizione, perche'' una transizione non ammessa dice il suo rifiuto prima di chiedere un motivo. Sugli atti automatici vivi (DISPONIBILE, ASSEGNATO, ESEGUITO) il motivo non serve: la loro ragione e'' la regola.';
```

</div>

---
{% include-markdown "signature-core.md" %}
