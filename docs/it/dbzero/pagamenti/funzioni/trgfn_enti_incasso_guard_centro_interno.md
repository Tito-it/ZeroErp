{% include-markdown "it/dbzero/pagamenti/manual/trgfn_enti_incasso_guard_centro_interno.md" %}
# ⚙️ Funzione `trgfn_enti_incasso_guard_centro_interno`

```sql
CREATE FUNCTION trgfn_enti_incasso_guard_centro_interno()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_enti_incasso_guard_centro_interno()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_centro pagamenti.centri_riscossione.codice%TYPE;
BEGIN
    -- Scopo: il centro di un canale non e' un centro interno. Un centro
    --   mancante lo rifiuta il NOT NULL, uno inesistente il trigger dei padri.
    SELECT cr.codice
      INTO v_centro
      FROM pagamenti.centri_riscossione cr
     WHERE cr.id = NEW.centro_riscossione_id
       AND (cr.is_fondo_fattura OR cr.is_compensazione);

    IF FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.trgfn_enti_incasso_guard_centro_interno',
            'E_ENTE_INCASSO_CENTRO_INTERNO',
            jsonb_build_object('campo', 'centro_riscossione_id',
                               'centro_riscossione_id', NEW.centro_riscossione_id,
                               'codice', NEW.codice),
            NULL::uuid,
            v_centro::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_enti_incasso_guard_centro_interno()
IS 'Guard del centro di un canale d''incasso: un centro interno (fondi fattura, compensazioni) non ha canali, E_ENTE_INCASSO_CENTRO_INTERNO. Il verso opposto, il centro che diventa interno quando ha gia'' canali, lo tiene pagamenti.trgfn_centri_riscossione_guard_interno.';
```

</div>

---
{% include-markdown "signature-core.md" %}
