{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_guard_nascita.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_guard_nascita`

```sql
CREATE FUNCTION trgfn_vendite_contabili_guard_nascita()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_guard_nascita()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: una distinta nasce solo dove il modello la ammette. Lo stato lo
--   dice il catalogo (nascita_ammessa); la specie aggiunge due rifiuti:
--   la manuale non nasce in uno stato registrabile, l'automatica non nasce
--   finche' non esiste l'import che la riempie.
-- Uso: BEFORE INSERT FOR EACH ROW, fase a10.
DECLARE
    v_stato        pagamenti.vendite_contabili_stati.descrizione%TYPE;
    v_nascita      pagamenti.vendite_contabili_stati.nascita_ammessa%TYPE;
    v_registrabile pagamenti.vendite_contabili_stati.is_registrabile%TYPE;
BEGIN
    -- Uno stato_id che non esiste lo rifiuta prima il trigger generato
    -- dei padri (a09, E_PADRE_INESISTENTE). Uno stato_id NULL lo rifiuta
    -- il NOT NULL della colonna, che parla dopo i trigger: qui si tace,
    -- perche' il rifiuto giusto e' il suo.
    IF num_nulls(NEW.stato_id) = 1 THEN
        RETURN NEW;
    END IF;

    SELECT s.descrizione, s.nascita_ammessa, s.is_registrabile
      INTO v_stato, v_nascita, v_registrabile
      FROM pagamenti.vendite_contabili_stati s
     WHERE s.id = NEW.stato_id;

    IF v_nascita IS NOT TRUE
       OR (v_registrabile IS TRUE AND NEW.origine = 'MANUALE')
       OR NEW.origine = 'AUTOMATICA' THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_guard_nascita',
            'E_CONTABILE_NASCITA_NON_AMMESSA',
            jsonb_build_object(
                'stato_id',          NEW.stato_id,
                'origine',           NEW.origine,
                'nascita_ammessa',   v_nascita,
                'is_registrabile',   v_registrabile),
            NULL::uuid,
            CASE NEW.origine
                WHEN 'MANUALE'    THEN 'compilata a mano'
                WHEN 'AUTOMATICA' THEN 'arrivata da un file'
                WHEN 'GENERATA'   THEN 'prodotta dal sistema'
                ELSE NEW.origine
            END,
            lower(COALESCE(v_stato, NEW.stato_id::text)));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_guard_nascita()
IS 'Guard di nascita della distinta contabile (BEFORE INSERT, fase a10). Una distinta nasce solo in uno stato con vendite_contabili_stati.nascita_ammessa vera (BOZZA, VALIDATA). Due rifiuti in piu'', che dipendono dalla specie: una distinta MANUALE non nasce in uno stato registrabile (is_registrabile), perche'' «ho finito» e'' il gesto dell''operatore; una distinta AUTOMATICA non nasce finche'' non esiste l''import del flusso che la riempie. Uno stato_id NULL non lo giudica: lo rifiuta il NOT NULL della colonna. Ogni rifiuto e'' E_CONTABILE_NASCITA_NON_AMMESSA, classe TECNICO: nessun gesto dell''operatore ci arriva, lo produce solo un chiamante interno rotto. Le regole stanno nel catalogo e nella specie, non nel letterale dello stato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
