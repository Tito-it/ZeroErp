{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_righe_guard_nascita.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_righe_guard_nascita`

```sql
CREATE FUNCTION trgfn_vendite_contabili_righe_guard_nascita()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_nascita()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: una riga contabile nasce solo negli stati che il catalogo ammette
--   (nascita_ammessa). Le righe di un ripensamento nascono anche in uno
--   stato lavorato: la loro decisione e' gia' presa quando nascono.
-- Uso: BEFORE INSERT FOR EACH ROW, fase a10.
DECLARE
    v_stato    pagamenti.vendite_contabili_righe_stati.codice_interno%TYPE;
    v_nascita  pagamenti.vendite_contabili_righe_stati.nascita_ammessa%TYPE;
    v_lavorata pagamenti.vendite_contabili_righe_stati.lavorata%TYPE;
BEGIN
    -- Uno stato_id NULL lo rifiuta il NOT NULL della colonna, uno che non
    -- esiste il trigger generato dei padri (a09).
    IF num_nulls(NEW.stato_id) = 1 THEN
        RETURN NEW;
    END IF;

    SELECT s.codice_interno, s.nascita_ammessa, s.lavorata
      INTO v_stato, v_nascita, v_lavorata
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.id = NEW.stato_id;

    IF v_nascita IS TRUE
       OR (num_nulls(NEW.ruolo_ripensamento) = 0 AND v_lavorata IS TRUE) THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'database',
        'pagamenti.trgfn_vendite_contabili_righe_guard_nascita',
        'E_RIGA_CONTABILE_NASCITA_NON_AMMESSA',
        jsonb_build_object(
            'contabile_id',       NEW.contabile_id,
            'stato_id',           NEW.stato_id,
            'stato_riga',         v_stato,
            'ruolo_ripensamento', NEW.ruolo_ripensamento),
        NULL::uuid,
        COALESCE(v_stato, NEW.stato_id::text));

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_nascita()
IS 'Guard di nascita della riga contabile (BEFORE INSERT, fase a10): una riga nasce solo in uno stato con vendite_contabili_righe_stati.nascita_ammessa vera (DA_ABBINARE, ABBINATA). Le righe di un ripensamento (ruolo_ripensamento valorizzato, che scrive solo pagamenti.fn_ripensa_righe) nascono anche in uno stato lavorato, perche'' la loro decisione e'' gia'' presa: SOSPESA, SCARTATA. Uno stato con movimento lo rifiuta pagamenti.trgfn_vendite_contabili_righe_guard_movimento, per qualunque riga. La violazione solleva E_RIGA_CONTABILE_NASCITA_NON_AMMESSA (TECNICO): nessun gesto dell''operatore sceglie lo stato di nascita.';
```

</div>

---
{% include-markdown "signature-core.md" %}
