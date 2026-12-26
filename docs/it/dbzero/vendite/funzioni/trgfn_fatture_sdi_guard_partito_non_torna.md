{% include-markdown "it/dbzero/vendite/manual/trgfn_fatture_sdi_guard_partito_non_torna.md" %}
# ⚙️ Funzione `trgfn_fatture_sdi_guard_partito_non_torna`

```sql
CREATE FUNCTION trgfn_fatture_sdi_guard_partito_non_torna()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_fatture_sdi_guard_partito_non_torna()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: un tentativo SDI partito (stato diverso da «da inviare»)
--   non si cancella e non torna «da inviare».
DECLARE
    v_stato_old       config.stati_sdi.codice_interno%TYPE;
    v_descrizione_old config.stati_sdi.descrizione%TYPE;
    v_stato_new       config.stati_sdi.codice_interno%TYPE;
BEGIN
    -- In modifica giudica solo quando cambia lo stato.
    IF TG_OP = 'UPDATE'
       AND NEW.stato_sdi_id IS NOT DISTINCT FROM OLD.stato_sdi_id THEN
        RETURN NEW;
    END IF;

    SELECT s.codice_interno, s.descrizione
      INTO v_stato_old, v_descrizione_old
      FROM config.stati_sdi s
     WHERE s.id = OLD.stato_sdi_id;

    -- Il tentativo ancora da inviare non e' uscito: si cancella e
    -- cambia stato (verso un partito lo giudica il guard _a10_).
    -- ⛔ IS NOT DISTINCT FROM: uno stato che non si risolve conta
    --   come partito, come in vendite.fn_fattura_partita_sdi.
    IF v_stato_old IS NOT DISTINCT FROM 'DA_INVIARE' THEN
        IF TG_OP = 'DELETE' THEN
            RETURN OLD;
        END IF;
        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        SELECT s.codice_interno INTO v_stato_new
          FROM config.stati_sdi s
         WHERE s.id = NEW.stato_sdi_id;

        -- Fra gli stati partiti si passa: l'esito dello SDI arriva dopo.
        IF v_stato_new IS DISTINCT FROM 'DA_INVIARE' THEN
            RETURN NEW;
        END IF;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'vendite',
        TG_NAME::text,
        'E_SDI_TENTATIVO_PARTITO_NON_TORNA',
        jsonb_build_object(
            'operazione',     TG_OP,
            'fattura_sdi_id', OLD.id,
            'fattura_id',     OLD.fattura_id,
            'tentativo_num',  OLD.tentativo_num,
            'stato_sdi_id',   OLD.stato_sdi_id,
            'stato',          v_stato_old,
            'campo',          'stato_sdi_id',
            'bersaglio', jsonb_build_array(
                jsonb_build_object('tipo', 'FATTURA',
                                   'id',   OLD.fattura_id::text))),
        NULL::uuid,
        OLD.tentativo_num::text,
        COALESCE(v_descrizione_old, v_stato_old, OLD.stato_sdi_id::text));

    -- Non ci si arriva: il rubinetto solleva sempre.
    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_fatture_sdi_guard_partito_non_torna()
IS 'Guard: un tentativo SDI partito, cioe'' in uno stato diverso da DA_INVIARE, non si cancella e non torna DA_INVIARE; altrimenti E_SDI_TENTATIVO_PARTITO_NON_TORNA (CONFLITTO_STATO). Che una fattura e'' partita si legge da questi tentativi (vendite.fn_fattura_partita_sdi), e una fattura non partita si recupera e il suo numero si libera: un tentativo partito che sparisce o torna indietro riaprirebbe quella porta. Uno stato che non si risolve conta come partito. Fra gli stati partiti si passa (in invio, inviata, consegnata, scartata); dopo uno scarto la fattura si rimanda con un tentativo nuovo. Il tentativo ancora DA_INVIARE si cancella e cambia stato: lo cancella la procedura di recupero, e verso uno stato partito lo giudica vendite.trgfn_fatture_sdi_guard_fattura_numerata. Nessuna porta. In UPDATE giudica solo quando cambia lo stato; fattura_id e tentativo_num sono fermi per un lucchetto di colonna. SECURITY INVOKER: legge il solo vocabolario config.stati_sdi. Trigger trg_fatture_sdi_a05_guard_partito_non_torna_upd_dlt, BEFORE UPDATE OR DELETE. Contesto: operazione, fattura_sdi_id, fattura_id, tentativo_num, stato_sdi_id, stato, campo, bersaglio. Valori: il numero del tentativo e la descrizione dello stato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
