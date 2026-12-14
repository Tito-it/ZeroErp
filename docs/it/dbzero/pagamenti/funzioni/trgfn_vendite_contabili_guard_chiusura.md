{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_guard_chiusura.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_guard_chiusura`

```sql
CREATE FUNCTION trgfn_vendite_contabili_guard_chiusura()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_guard_chiusura()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: una distinta entra in uno stato registrato (is_registrata:
--   CHIUSA) solo con la conferma, e solo se non le resta nessuna riga
--   che la registrazione doveva portare altrove. La chiusura e' una
--   conseguenza della registrazione, non una scelta di chi scrive.
-- Uso: BEFORE UPDATE OF stato_id FOR EACH ROW, fase a10.
DECLARE
    v_registrata  pagamenti.vendite_contabili_stati.is_registrata%TYPE;
    -- NUDO di proposito: un conteggio, non il riflesso di una colonna.
    v_da_registrare integer;
BEGIN
    IF NEW.stato_id IS NOT DISTINCT FROM OLD.stato_id THEN
        RETURN NEW;
    END IF;

    SELECT s.is_registrata
      INTO v_registrata
      FROM pagamenti.vendite_contabili_stati s
     WHERE s.id = NEW.stato_id;

    IF v_registrata IS NOT TRUE THEN
        RETURN NEW;
    END IF;

    -- ⚠️ La conferma prima delle righe: e' la registrazione che la
    --    scrive, e senza vuol dire che a chiudere non e' lei.
    IF NEW.data_conferma IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_guard_chiusura',
            'E_CONTABILE_CHIUSURA_SENZA_CONFERMA',
            jsonb_build_object(
                'contabile_id', NEW.id,
                'codice',       NEW.codice),
            NULL::uuid,
            NEW.codice);
    END IF;

    -- Le righe che la registrazione porta altrove (abbinate e
    -- sospese): se ne resta una, la distinta non e' stata registrata.
    -- La SCARTATA no: resta com'e'.
    SELECT count(*)
      INTO v_da_registrare
      FROM pagamenti.vendite_contabili_righe cr
      JOIN pagamenti.vendite_contabili_righe_stati s ON s.id = cr.stato_id
     WHERE cr.contabile_id = NEW.id
       AND cr.attivo IS TRUE
       AND s.codice_interno_alla_registrazione IS NOT NULL;

    IF v_da_registrare > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_guard_chiusura',
            'E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE',
            jsonb_build_object(
                'contabile_id',  NEW.id,
                'codice',        NEW.codice,
                'righe_pronte',  v_da_registrare),
            NULL::uuid,
            NEW.codice,
            v_da_registrare::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_guard_chiusura()
IS 'Guard della chiusura della distinta contabile (BEFORE UPDATE OF stato_id, fase a10). Entrare in uno stato con vendite_contabili_stati.is_registrata vera (CHIUSA) pretende due cose: la data di conferma, che scrive la registrazione nello stesso UPDATE (senza, E_CONTABILE_CHIUSURA_SENZA_CONFERMA: a chiudere non e'' la registrazione); e nessuna riga attiva in uno stato che la registrazione porta altrove, cioe'' con codice_interno_alla_registrazione valorizzato (abbinate e sospese: E_CONTABILE_CHIUSURA_CON_RIGHE_PRONTE). Le scartate restano: non diventano movimento. Non vale entrando in ANNULLATA: annullare vuol dire che la distinta non e'' mai esistita. La chiusura e'' una conseguenza della registrazione (pagamenti.fn_registra_distinta_interna), anche a zero righe.';
```

</div>

---
{% include-markdown "signature-core.md" %}
