# ⚙️ Funzione `trgfn_registri_fatturazione_progressivi_guard_non_arretra`

```sql
CREATE FUNCTION trgfn_registri_fatturazione_progressivi_guard_non_arretra()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
DECLARE
    v_seme vendite.registri_fatturazione_progressivi.last_numero%TYPE;
    -- ⛔ NUDO: e' il NOME della colonna da accendere nel form, non
    --   un suo valore. Non c'e' niente da ancorare.
    v_campo text;
    v_famiglia vendite.registri_fatturazione.famiglia_documento%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Un contatore di registro va solo avanti, da qualunque
    --   strada lo si scriva.
    --
    -- ⭐ La regola e' sulla tabella e non nel motore: il motore
    --   non scende mai, ma un UPDATE, un INSERT o un DELETE
    --   diretti non passano da lui.
    -- ⚠️ NULL::uuid al log: questo trigger (a10) ordina prima del
    --   gen_tx_id, e il tx_id della riga sarebbe quello vecchio.
    -- =========================================================

    IF TG_OP = 'INSERT' THEN
        -- ⚠️ Una chiave incompleta non e' affar suo: la rifiutano
        --   il NOT NULL e la FK, ciascuno col suo errore.
        IF num_nulls(NEW.registro_id, NEW.anno, NEW.serie, NEW.last_numero) > 0 THEN
            RETURN NEW;
        END IF;

        -- ⭐ Il lock prima del seme, come il motore: senza, un
        --   INSERT concorrente con una numerazione leggerebbe il
        --   massimo di prima. Dentro il motore il lock e' gia'
        --   preso, e riprenderlo nella stessa transazione e' un
        --   no-op.
        PERFORM vendite.fn_blocca_sequenza_progressivo(NEW.registro_id, NEW.serie);
        v_seme := vendite.fn_seme_secchio_progressivo(NEW.registro_id, NEW.anno, NEW.serie);

        IF NEW.last_numero < v_seme
           AND NOT script.fn_porta_manutenzione_aperta(
                       'zeroerp.maintenance_progressivi', TG_RELID, TG_OP, NEW.id::text) THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite', 'trgfn_registri_fatturazione_progressivi_guard_non_arretra',
                'E_CONTATORE_SOTTO_IL_SEME',
                jsonb_build_object(
                    'campo',       'last_numero',
                    'registro_id', NEW.registro_id,
                    'anno',        NEW.anno,
                    'serie',       NEW.serie,
                    'last_numero', NEW.last_numero,
                    'seme',        v_seme),
                NULL::uuid,
                NEW.last_numero::text,
                v_seme::text);
        END IF;

        RETURN NEW;
    END IF;

    -- UPDATE. ⭐ Si confrontano i valori: UPDATE OF scatta anche a
    --   valore invariato, e un salvataggio identico passa.
    -- ⚠️ ultima_data NULL vuol dire «non e' ancora uscito niente»:
    --   da NULL a una data e' un passo avanti, da una data a NULL
    --   e' tornare indietro.
    v_campo := CASE
        WHEN NEW.last_numero < OLD.last_numero THEN 'last_numero'
        WHEN OLD.ultima_data IS NOT NULL
         AND (NEW.ultima_data IS NULL OR NEW.ultima_data < OLD.ultima_data)
        THEN 'ultima_data'
    END;

    IF v_campo IS NULL THEN
        RETURN NEW;
    END IF;

    -- ── La porta della procedura di recupero dei numeri ──────────
    -- Si apre solo su un registro di fatture; il contatore scende
    -- con la sua ultima data, ma non sotto il seme del secchio.
    -- ⚠️ La famiglia si legge QUI e non nel verbo: e' il guard a
    --   dire per quali registri la porta esiste.
    IF vendite.fn_porta_recupero_numeri_aperta(TG_RELID) THEN
        SELECT r.famiglia_documento
          INTO v_famiglia
          FROM vendite.registri_fatturazione r
         WHERE r.id = OLD.registro_id;

        IF v_famiglia = 'FATTURA' THEN
            v_seme := vendite.fn_seme_secchio_progressivo(OLD.registro_id, OLD.anno, OLD.serie);

            IF NEW.last_numero < v_seme THEN
                PERFORM script.fn_log_and_raise_error(
                    'vendite', 'trgfn_registri_fatturazione_progressivi_guard_non_arretra',
                    'E_CONTATORE_SOTTO_IL_SEME',
                    jsonb_build_object(
                        'campo',       'last_numero',
                        'registro_id', OLD.registro_id,
                        'anno',        OLD.anno,
                        'serie',       OLD.serie,
                        'last_numero', NEW.last_numero,
                        'seme',        v_seme),
                    NULL::uuid,
                    NEW.last_numero::text,
                    v_seme::text);
            END IF;

            RETURN NEW;
        END IF;
    END IF;

    IF NOT script.fn_porta_manutenzione_aperta(
               'zeroerp.maintenance_progressivi', TG_RELID, TG_OP, OLD.id::text) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'trgfn_registri_fatturazione_progressivi_guard_non_arretra',
            'E_CONTATORE_NON_ARRETRA',
            jsonb_build_object(
                'campo',           v_campo,
                'registro_id',     OLD.registro_id,
                'anno',            OLD.anno,
                'serie',           OLD.serie,
                'last_numero',     OLD.last_numero,
                'last_numero_new', NEW.last_numero,
                'ultima_data',     OLD.ultima_data,
                'ultima_data_new', NEW.ultima_data),
            NULL::uuid,
            -- La frase non ha valori; il VARIADIC ne chiede uno,
            -- e porta la colonna, come i lucchetti.
            v_campo);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra()
IS 'Guard _a10_ su vendite.registri_fatturazione_progressivi, BEFORE INSERT OR UPDATE OF last_numero, ultima_data: un contatore di registro va solo avanti. In UPDATE rifiuta con E_CONTATORE_NON_ARRETRA un last_numero che scende e una ultima_data che scende o torna NULL: il primo ridarebbe un numero gia'' consegnato, la seconda abbasserebbe il pavimento del cancello delle date. In INSERT rifiuta con E_CONTATORE_SOTTO_IL_SEME un last_numero sotto il seme del secchio (vendite.fn_seme_secchio_progressivo), letto sotto il lock della sequenza (vendite.fn_blocca_sequenza_progressivo) come fa il motore. Confronta i valori: un salvataggio identico passa. Due porte. La procedura di recupero dei numeri (vendite.fn_porta_recupero_numeri_aperta: GUC accesa dal verbo vendite.fn_recupera_numeri_fatture e proprietario della tabella) fa scendere contatore e ultima data, ma solo su un registro della famiglia FATTURA e mai sotto il seme (E_CONTATORE_SOTTO_IL_SEME); su un altro registro la porta non esiste. La porta di manutenzione zeroerp.maintenance_progressivi apre al solo migratore (script.fn_porta_manutenzione_aperta), con la traccia in dbops.porte_manutenzione_passaggi. La cancellazione e la chiave del contatore non sono qui: le fermano DELETE_BLOCK e LOCK_COLUMNS. Il contesto porta campo, la colonna che arretra.';
```

</div>

---
{% include-markdown "signature-core.md" %}
