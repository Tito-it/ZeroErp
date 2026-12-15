{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_lotti_guard_emittente.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_lotti_guard_emittente`

```sql
CREATE FUNCTION trgfn_vendite_contabili_lotti_guard_emittente()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_lotti_guard_emittente()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: un legame fra distinta e lotto di fatturazione unisce due
--   oggetti della stessa azienda. Un lotto o una distinta che non
--   esistono li rifiuta prima il trigger generato dei padri (a09).
-- Uso: BEFORE INSERT OR UPDATE OF lotto_id, contabile_id FOR EACH ROW, fase a10.
DECLARE
    v_azienda_lotto     vendite.fatturazione_lotti.emittente_soggetto_ruolo_id%TYPE;
    v_azienda_distinta  pagamenti.vendite_contabili.emittente_soggetto_ruolo_id%TYPE;
BEGIN
    SELECT l.emittente_soggetto_ruolo_id
      INTO v_azienda_lotto
      FROM vendite.fatturazione_lotti l
     WHERE l.id = NEW.lotto_id;

    SELECT c.emittente_soggetto_ruolo_id
      INTO v_azienda_distinta
      FROM pagamenti.vendite_contabili c
     WHERE c.id = NEW.contabile_id;

    IF v_azienda_lotto IS DISTINCT FROM v_azienda_distinta THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_lotti_guard_emittente',
            'E_CONTABILE_LOTTO_ALTRA_AZIENDA',
            jsonb_build_object(
                'contabile_id',          NEW.contabile_id,
                'lotto_id',              NEW.lotto_id,
                'emittente_lotto',       v_azienda_lotto,
                'emittente_distinta',    v_azienda_distinta),
            NULL::uuid,
            NEW.contabile_id::text,
            NEW.lotto_id::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_lotti_guard_emittente()
IS 'Guard del legame fra distinta contabile e lotto di fatturazione (BEFORE INSERT OR UPDATE OF lotto_id, contabile_id, fase a10): il lotto e la distinta devono avere la stessa azienda emittente, altrimenti E_CONTABILE_LOTTO_ALTRA_AZIENDA, classe TECNICO (nessun gesto dell''operatore scrive un legame: lo scrivono le funzioni del proprietario). Il legame lo scrivono solo funzioni del proprietario, dove nessuna policy nasconde il lotto: questo guard e'' l''unico presidio dell''azienda del legame.';
```

</div>

---
{% include-markdown "signature-core.md" %}
