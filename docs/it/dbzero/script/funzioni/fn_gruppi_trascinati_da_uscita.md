{% include-markdown "it/dbzero/script/manual/fn_gruppi_trascinati_da_uscita.md" %}
# ⚙️ Funzione `fn_gruppi_trascinati_da_uscita`

```sql
CREATE FUNCTION fn_gruppi_trascinati_da_uscita(p_lotto_id bigint, p_gruppo_key text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_gruppi_trascinati_da_uscita(p_lotto_id bigint, p_gruppo_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: gli ALTRI documenti del lotto che condividono una bozza
--        con p_gruppo_key, e che quindi tornerebbero «da emettere»
--        se quel documento uscisse dal giro.
-- Ritorna: array ORDINATO di gruppo_key, [] se non trascina nessuno.
-- ⚠️ Funzione PURA: nessuna scrittura, nessun raise di dominio.
DECLARE
    v_out jsonb;
BEGIN
    IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_gruppi_trascinati_da_uscita', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_lotto_id', 'valore', p_lotto_id),
            NULL::uuid, 'p_lotto_id obbligatorio (> 0)');
    END IF;

    IF COALESCE(btrim(p_gruppo_key), '') = '' THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_gruppi_trascinati_da_uscita', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_gruppo_key', 'valore', p_gruppo_key),
            NULL::uuid, 'p_gruppo_key obbligatorio');
    END IF;

    SELECT COALESCE(jsonb_agg(DISTINCT altri.gruppo_key
                              ORDER BY altri.gruppo_key), '[]'::jsonb)
      INTO v_out
      FROM script.vw_lotto_documento_righe mio
      JOIN script.vw_lotto_documento_righe altri
        ON  altri.lotto_id   = mio.lotto_id
        AND altri.fattura_id = mio.fattura_id
     WHERE mio.lotto_id     = p_lotto_id
       AND mio.gruppo_key   = p_gruppo_key
       AND altri.gruppo_key <> p_gruppo_key;

    RETURN COALESCE(v_out, '[]'::jsonb);
END;
$function$

COMMENT ON FUNCTION script.fn_gruppi_trascinati_da_uscita(p_lotto_id bigint, p_gruppo_key text)
IS 'Gli altri documenti del lotto che condividono una bozza di fattura con quello indicato: se lui esce dal giro la bozza si cancella, e loro tornano «da emettere». [] quando l''uscita non trascina nessuno, come per un documento che una bozza non l''ha mai avuta. Sede unica per la lista dei documenti del lotto (vendite.vw_lotti_gruppi_azioni), che ne mostra il numero prima della conferma, e per vendite.fn_escludi_documento_da_giro, che li riporta indietro. La bozza condivisa non e'' un motivo di rifiuto: rifiutare terrebbe bloccati anche documenti sani. Legge script.vw_lotto_documento_righe. Lotto o gruppo mancanti: E_PARAMETRO_INVALIDO. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
