# ⚙️ Funzione `trgfn_note_fatture_guard_riga_dalla_generazione`

```sql
CREATE FUNCTION trgfn_note_fatture_guard_riga_dalla_generazione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_note_fatture_guard_riga_dalla_generazione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_riga   vendite.note_fatture.target_riga_id%TYPE;  -- la riga di fattura della nota
    v_kit    vendite.note_fatture.target_kit_key%TYPE;  -- la testa del kit della nota
    v_porta  text;     -- nudo: il valore della GUC della copia
    v_aperta boolean;  -- nudo: la porta della copia vale per questa nota
BEGIN
    -- =========================================================
    -- Scopo: le note di RIGA e quelle della testa di un KIT della
    --   fattura le scrive solo la generazione, copiandole
    --   dall'attivita' fatturabile quando l'attivita' si lega alla riga
    --   (vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura).
    --   Le note di testata restano libere (fino al congelamento).
    -- Porte:
    --   * la copia: GUC zeroerp.note_fattura_riga = la riga di
    --     fattura che si sta legando, e il proprietario della tabella.
    --     La nota di RIGA e' di quella riga; la nota KIT non ha una
    --     riga, e la riga della porta deve essere un pezzo di quel kit
    --     in quella fattura (cosi' la chiave e' verificata senza una FK);
    --   * il reset del lotto (vendite.fn_porta_reset_lotto_aperta),
    --     da cui vendite.fn_cleanup_fatture_by_ids toglie le note
    --     delle fatture che pulisce.
    -- Su UPDATE guarda la riga di prima e quella dopo: una nota di
    --   testata non diventa di riga ne' di kit, e viceversa.
    -- =========================================================
    IF NOT ((TG_OP <> 'INSERT' AND OLD.anchor_tipo IN ('RIGA', 'KIT'))
            OR (TG_OP <> 'DELETE' AND NEW.anchor_tipo IN ('RIGA', 'KIT'))) THEN
        IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
    END IF;

    IF vendite.fn_porta_reset_lotto_aperta(TG_RELID) THEN
        IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
    END IF;

    v_riga := CASE WHEN TG_OP = 'DELETE' THEN OLD.target_riga_id ELSE NEW.target_riga_id END;
    v_kit  := CASE WHEN TG_OP = 'DELETE' THEN OLD.target_kit_key ELSE NEW.target_kit_key END;

    IF TG_OP = 'INSERT' AND script.fn_is_proprietario_tabella(TG_RELID) THEN
        v_porta := NULLIF(current_setting('zeroerp.note_fattura_riga', true), '');
        IF NEW.anchor_tipo = 'RIGA' THEN
            v_aperta := v_porta = v_riga::text;
        ELSE
            v_aperta := EXISTS (
                SELECT 1
                  FROM vendite.fatture_righe fr
                 WHERE fr.id = CASE WHEN pg_input_is_valid(v_porta, 'bigint')
                                    THEN v_porta::bigint END
                   AND fr.fattura_id = NEW.target_id
                   AND fr.kit_key    = NEW.target_kit_key);
        END IF;
        IF v_aperta THEN
            RETURN NEW;
        END IF;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'vendite', TG_NAME::text, 'E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE',
        jsonb_build_object('table',          TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                           'operazione',     TG_OP,
                           'id',             CASE WHEN TG_OP = 'INSERT' THEN NULL ELSE OLD.id END,
                           'fattura_id',     CASE WHEN TG_OP = 'DELETE' THEN OLD.target_id ELSE NEW.target_id END,
                           'target_riga_id', v_riga,
                           'target_kit_key', v_kit),
        NULL::uuid,
        COALESCE(v_riga::text, v_kit, ''));
    RETURN NULL;  -- non si arriva: l'errore interrompe
END
$function$

COMMENT ON FUNCTION vendite.trgfn_note_fatture_guard_riga_dalla_generazione()
IS 'Guard (BEFORE INSERT OR UPDATE OR DELETE FOR EACH ROW su vendite.note_fatture): le note ancorate a una RIGA della fattura o alla testa di un KIT le scrive solo la generazione, che le copia dall''attività fatturabile quando l''attività si lega alla riga (vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura). Un INSERT passa dalla porta della copia: GUC zeroerp.note_fattura_riga uguale alla riga di fattura che si sta legando, e il proprietario della tabella (script.fn_is_proprietario_tabella). La nota di RIGA deve essere di quella riga; la nota KIT, che una riga non ce l''ha, deve avere la fattura e la kit_key di quella riga. Passa ogni scrittura dalla porta del reset del lotto (vendite.fn_porta_reset_lotto_aperta), da cui vendite.fn_cleanup_fatture_by_ids toglie le note delle fatture che pulisce. Ogni altra scrittura che tocca una nota di riga o di kit, prima o dopo, è E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE (TECNICO; valore: la riga di fattura, o la chiave del kit). Le note di testata passano: le ferma, sulla fattura congelata e se si stampano, il guard di congelamento (a03).';
```

</div>

---
{% include-markdown "signature-core.md" %}
