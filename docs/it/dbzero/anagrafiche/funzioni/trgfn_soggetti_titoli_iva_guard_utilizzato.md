{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_titoli_iva_guard_utilizzato.md" %}
# ⚙️ Funzione `trgfn_soggetti_titoli_iva_guard_utilizzato`

```sql
CREATE FUNCTION trgfn_soggetti_titoli_iva_guard_utilizzato()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_guard_utilizzato()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'anagrafiche', 'config', 'script', 'pg_temp'
AS $function$
-- Scopo: tenere imponibile_utilizzato uguale alla somma del registro
--   dei movimenti (D5): un valore che cambia e non e' quella somma si
--   rifiuta. Passa l'accumulatore, che scrive proprio la somma.
--   Uso: BEFORE INSERT OR UPDATE OF imponibile_utilizzato FOR EACH ROW.
--   Brief: brief-db-titoli-iva-restituzione-plafond §4 (D-T10-6).
-- ⛔ SECURITY DEFINER: la somma si legge dal registro, che ha la row
--   level security; il guard non scrive e risponde solo con un rifiuto.
DECLARE
    v_somma      anagrafiche.soggetti_titoli_iva.imponibile_utilizzato%TYPE;
    v_tipo_descr config.tipi_titolo_iva.descrizione%TYPE;
BEGIN
    -- UPDATE OF scatta anche a valore invariato: quel caso passa.
    IF TG_OP = 'UPDATE'
       AND NEW.imponibile_utilizzato IS NOT DISTINCT FROM OLD.imponibile_utilizzato THEN
        RETURN NEW;
    END IF;

    -- Alla nascita il titolo non ha movimenti: la somma e' zero.
    SELECT COALESCE(sum(m.imponibile), 0)
      INTO v_somma
      FROM anagrafiche.soggetti_titoli_iva_movimenti m
     WHERE m.titolo_iva_id = NEW.id;

    IF NEW.imponibile_utilizzato IS DISTINCT FROM v_somma THEN
        SELECT tt.descrizione
          INTO v_tipo_descr
          FROM config.tipi_titolo_iva tt
         WHERE tt.id = NEW.tipo_titolo_iva_id;

        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'trgfn_soggetti_titoli_iva_guard_utilizzato',
            'E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE',
            jsonb_build_object('campo',         'imponibile_utilizzato',
                               'titolo_iva_id', NEW.id,
                               'richiesto',     NEW.imponibile_utilizzato,
                               'somma',         v_somma),
            NULL::uuid,
            -- ⚠️ Nel VARIADIC il tipo di titolo e l'importo che una
            --    persona legge, mai il nome della colonna.
            COALESCE(v_tipo_descr, ''),
            to_char(v_somma, 'FM999G999G990D00'));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_guard_utilizzato()
IS 'Guard BEFORE INSERT OR UPDATE OF imponibile_utilizzato di anagrafiche.soggetti_titoli_iva (trg_soggetti_titoli_iva_a10_guard_utilizzato_ins_upd): il valore, se cambia, deve essere la somma del registro dei movimenti del titolo (D5; alla nascita zero). Passa l''accumulatore (trgfn_soggetti_titoli_iva_movimenti_accumulatore), che scrive proprio quella somma; ogni altra scrittura si rifiuta con E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE (CONFLITTO_STATO, campo imponibile_utilizzato): il plafond usato si corregge con una forzatura. La regola e'' il significato della colonna, non chi scrive: un lucchetto di colonna fermerebbe anche l''accumulatore. Su UPDATE un valore invariato passa senza leggere il registro. SECURITY DEFINER con search_path fissato: la somma si legge senza la row level security di chi scrive.';
```

</div>

---
{% include-markdown "signature-core.md" %}
