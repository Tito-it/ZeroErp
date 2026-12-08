{% include-markdown "it/dbzero/vendite/manual/trgfn_ddt_righe_prelievi_guard.md" %}
# ⚙️ Funzione `trgfn_ddt_righe_prelievi_guard`

```sql
CREATE FUNCTION trgfn_ddt_righe_prelievi_guard()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_ddt_righe_prelievi_guard()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: i prelievi rispettano la regola del kit (D-L3-f): si preleva cio'
--   che il magazzino gestisce, al livello piu' alto. Guard di valore, fase a10:
--   parla dopo la chiave inesistente (a09). La bolla in bozza la dice il
--   building block vendite.trgfn_doc_righe_lock_fuori_bozza (a05); che un
--   prelievo non cambi riga ne' componente, il lucchetto di colonna (a03,
--   dbops.automation_lock_columns).
-- Montaggio: BEFORE INSERT OR UPDATE.
DECLARE
    v_ddt_id        vendite.ddt_righe.ddt_id%TYPE;
    v_riga_nr       vendite.ddt_righe.riga_nr%TYPE;
    v_riga_gestita  catalogo.articoli.gestito_a_magazzino%TYPE;
    v_comp_riga_id  vendite.ddt_righe_componenti.riga_ddt_id%TYPE;
    v_comp_gestito  catalogo.articoli.gestito_a_magazzino%TYPE;
    -- tipo esplicito: la regola violata, una frase per il messaggio.
    v_regola        text;
BEGIN
    -- La riga, sotto RLS. Assente = cascata dalla riga o dalla testata,
    -- oppure fuori perimetro, che il WITH CHECK della policy rifiuta
    -- comunque.
    SELECT dr.ddt_id, dr.riga_nr, a.gestito_a_magazzino
      INTO v_ddt_id, v_riga_nr, v_riga_gestita
      FROM vendite.ddt_righe dr
      JOIN catalogo.articoli a ON a.id = dr.articolo_id
     WHERE dr.id = NEW.ddt_riga_id;
    IF NOT FOUND THEN
        RETURN NEW;
    END IF;

    -- La coerenza con la regola del kit (D-L3-f).
    IF NEW.ddt_riga_componente_id IS NULL THEN
        IF NOT v_riga_gestita THEN
            v_regola := 'l''articolo della riga non e'' gestito a magazzino, quindi non si preleva';
        END IF;
    ELSE
        SELECT drc.riga_ddt_id, c.gestito_a_magazzino
          INTO v_comp_riga_id, v_comp_gestito
          FROM vendite.ddt_righe_componenti drc
          JOIN catalogo.articoli c ON c.id = drc.componente_id
         WHERE drc.id = NEW.ddt_riga_componente_id;
        IF v_comp_riga_id IS DISTINCT FROM NEW.ddt_riga_id THEN
            v_regola := 'il componente indicato non appartiene a questa riga';
        ELSIF v_riga_gestita THEN
            v_regola := 'l''articolo della riga e'' gestito a magazzino: si preleva la riga, non i suoi componenti';
        ELSIF NOT v_comp_gestito THEN
            v_regola := 'il componente non e'' gestito a magazzino, quindi non si preleva';
        END IF;
    END IF;

    IF v_regola IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.trgfn_ddt_righe_prelievi_guard',
            'E_DDT_PRELIEVO_INCOERENTE',
            jsonb_build_object('ddt_id', v_ddt_id, 'riga_id', NEW.ddt_riga_id,
                               'componente_id', NEW.ddt_riga_componente_id),
            NULL::uuid,
            v_riga_nr::text, v_regola);
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION vendite.trgfn_ddt_righe_prelievi_guard()
IS 'Guard BEFORE INSERT OR UPDATE su vendite.ddt_righe_prelievi, fase a10: coerenza con la regola del kit (D-L3-f), E_DDT_PRELIEVO_INCOERENTE, col numero di riga e la regola: senza componente l''articolo della riga e'' gestito; con componente, il componente e'' della riga ed e'' gestito, e la riga no. Una riga che chi scrive non vede (cascata, RLS) non si giudica. Lotto, seriale e ubicazione li giudica la check dell''emissione (script.fn_check_riga_magazzino). La bolla in bozza (salvo l''ubicazione di arrivo in EMESSO o SPEDITO) la dice il building block vendite.trgfn_doc_righe_lock_fuori_bozza (trg_ddt_righe_prelievi_a05_doc_bozza_ins_upd_dlt); che un prelievo non cambi riga ne'' componente, il lucchetto di colonna (dbops.automation_lock_columns, E_DDT_PRELIEVO_RIGA_IMMUTABILE). Tutti e due parlano prima.';
```

</div>

---
{% include-markdown "signature-core.md" %}
