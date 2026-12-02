{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_titoli_iva_guard_coerenza.md" %}
# ⚙️ Funzione `trgfn_soggetti_titoli_iva_guard_coerenza`

```sql
CREATE FUNCTION trgfn_soggetti_titoli_iva_guard_coerenza()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_guard_coerenza()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: tenere la regola del titolo IVA che un CHECK di colonna
--   non puo' esprimere, perche' guarda fuori dalla riga: il plafond
--   esiste se e solo se config.tipi_titolo_iva dichiara ha_plafond
--   per il tipo del titolo.
--   Brief: brief-db-be-iva-risolutore-e-regime-cliente, I7 / D10.
-- ⚠️ «Un titolo TUTTO non porta righe di ambito» non sta piu' qui: ha
--   una sede sola, anagrafiche.fn_check_titolo_iva_ambito, che leggono
--   il guard AFTER del titolo e quello delle righe di ambito (D-T10-7,
--   brief-db-titoli-iva-restituzione-plafond).
-- ⚠️ SECURITY INVOKER: legge solo il catalogo config.tipi_titolo_iva,
--   che non ha row level security.
DECLARE
    v_ha_plafond   config.tipi_titolo_iva.ha_plafond%TYPE;
    v_tipo_descr   config.tipi_titolo_iva.descrizione%TYPE;
BEGIN
    SELECT t.ha_plafond, t.descrizione
      INTO v_ha_plafond, v_tipo_descr
      FROM config.tipi_titolo_iva t
     WHERE t.id = NEW.tipo_titolo_iva_id;

    -- ⚠️ Se il tipo non c'e' la FK lo dira' con la sua voce: qui
    --   non si inventa un secondo errore per la stessa causa.
    --   ⭐ E il SELECT INTO senza righe AZZERA le variabili, quindi
    --   senza questa uscita i due rami sotto leggerebbero NULL e
    --   non scatterebbero mai — un guard verde per sottrazione.
    IF v_ha_plafond IS NULL THEN
        RETURN NEW;
    END IF;

    -- ── REGOLA 1a — il tetto dichiarato dal tipo dev'esserci.
    IF v_ha_plafond IS TRUE AND NEW.plafond IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'trgfn_soggetti_titoli_iva_guard_coerenza',
            'E_TITOLO_IVA_PLAFOND_MANCANTE',
            jsonb_build_object('campo', 'plafond',
                               'titolo_iva_id', NEW.id,
                               'tipo_titolo_iva_id', NEW.tipo_titolo_iva_id),
            NULL::uuid,
            v_tipo_descr);
    END IF;

    -- ── REGOLA 1b — il verso che si dimentica: un tetto su un
    --    titolo che non ne ha e' un numero che nessuno consuma, e
    --    chi lo legge crede che quel titolo abbia un limite.
    IF v_ha_plafond IS FALSE AND NEW.plafond IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'trgfn_soggetti_titoli_iva_guard_coerenza',
            'E_TITOLO_IVA_PLAFOND_NON_AMMESSO',
            jsonb_build_object('campo', 'plafond',
                               'titolo_iva_id', NEW.id,
                               'tipo_titolo_iva_id', NEW.tipo_titolo_iva_id),
            NULL::uuid,
            v_tipo_descr);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_guard_coerenza()
IS 'La regola di anagrafiche.soggetti_titoli_iva che un CHECK di colonna non puo'' scrivere, perche'' guarda fuori dalla riga: IL PLAFOND ESISTE SE E SOLO SE IL TIPO NE PREVEDE UNO. Legge config.tipi_titolo_iva.ha_plafond, e vale sui DUE versi — un tetto assente dove serve lascia la primitiva di consumo senza capienza da confrontare, un tetto presente dove non serve e'' un numero che nessuno consuma e che chi legge scambia per un limite (E_TITOLO_IVA_PLAFOND_MANCANTE / E_TITOLO_IVA_PLAFOND_NON_AMMESSO). ⚠️ «Un titolo che vale per TUTTO non ha righe di ambito» non sta qui: ha una sede sola, anagrafiche.fn_check_titolo_iva_ambito, letta dal guard AFTER del titolo e da quello delle righe. SECURITY INVOKER: legge solo un catalogo di config senza row level security. Scatta BEFORE INSERT OR UPDATE OF tipo_titolo_iva_id, plafond. I controlli sui padri attivi della tabella (*_require_attivo_*) sono CONSTRAINT TRIGGER AFTER differiti: parlano al COMMIT, e l''ordine dei nomi con questo guard non conta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
