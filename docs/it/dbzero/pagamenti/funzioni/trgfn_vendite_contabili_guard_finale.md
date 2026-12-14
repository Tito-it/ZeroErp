{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_guard_finale.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_guard_finale`

```sql
CREATE FUNCTION trgfn_vendite_contabili_guard_finale()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_guard_finale()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: sotto uno stato finale (is_final del catalogo) la distinta non
--   cambia piu'. Si giudica lo stato di PARTENZA: entrare in uno stato
--   finale e' il gesto che lo chiude, e passa.
-- Uso: BEFORE UPDATE FOR EACH ROW, fase a05.
DECLARE
    v_finale  pagamenti.vendite_contabili_stati.is_final%TYPE;
    v_stato   pagamenti.vendite_contabili_stati.descrizione%TYPE;
    -- NUDO di proposito: l'elenco non riflette nessuna colonna.
    v_fuori   text[];
BEGIN
    SELECT s.is_final, s.descrizione
      INTO v_finale, v_stato
      FROM pagamenti.vendite_contabili_stati s
     WHERE s.id = OLD.stato_id;

    IF v_finale IS NOT TRUE THEN
        RETURN NEW;
    END IF;

    v_fuori := script.fn_colonne_fuori_confronto(TG_RELID);

    IF (to_jsonb(NEW) - v_fuori) IS DISTINCT FROM (to_jsonb(OLD) - v_fuori) THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_guard_finale',
            'E_CONTABILE_FINALE_IMMUTABILE',
            jsonb_build_object(
                'contabile_id', OLD.id,
                'codice',       OLD.codice,
                'stato_id',     OLD.stato_id),
            NULL::uuid,
            OLD.codice,
            lower(v_stato));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_guard_finale()
IS 'Guard della distinta contabile in uno stato finale (BEFORE UPDATE, fase a05). Se lo stato di partenza ha vendite_contabili_stati.is_final vera (CHIUSA, ANNULLATA), nessuna colonna cambia: si confronta la riga intera tolte quelle di script.fn_colonne_fuori_confronto, e una differenza solleva E_CONTABILE_FINALE_IMMUTABILE. Un salvataggio identico passa. L''ingresso in uno stato finale passa, perche'' parte da uno stato che non lo e'': la registrazione e l''annullo scrivono stato e conferma in quel momento. Una distinta registrata si rimedia con una distinta nuova, una annullata non e'' mai esistita.';
```

</div>

---
{% include-markdown "signature-core.md" %}
