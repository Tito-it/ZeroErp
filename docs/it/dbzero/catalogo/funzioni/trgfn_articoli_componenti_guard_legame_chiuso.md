{% include-markdown "it/dbzero/catalogo/manual/trgfn_articoli_componenti_guard_legame_chiuso.md" %}
# ⚙️ Funzione `trgfn_articoli_componenti_guard_legame_chiuso`

```sql
CREATE FUNCTION trgfn_articoli_componenti_guard_legame_chiuso()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.trgfn_articoli_componenti_guard_legame_chiuso()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: un legame di distinta la cui fine e' gia' passata non cambia piu'
--   fine: la sua storia e' chiusa, e rimettere il componente nella distinta
--   e' un legame nuovo. Il tempo non torna indietro, quindi fase a03, prima
--   della chiave inesistente (a09), della regola del periodo e dei guard di
--   valore (a10). La regola della chiusura: script.fn_storia_datata_chiusura,
--   sulle date di prima.
-- Montaggio: BEFORE UPDATE, WHEN la fine cambia.
DECLARE
    -- tipo esplicito: il valore di ritorno di script.fn_storia_datata_chiusura,
    -- nessuna colonna dietro.
    v_chiudibile boolean;
BEGIN
    SELECT c.chiudibile
      INTO v_chiudibile
      FROM script.fn_storia_datata_chiusura(OLD.valido_dal, OLD.valido_al,
                                            script.fn_data_operativa()) c;

    IF NOT v_chiudibile THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo',
            'catalogo.trgfn_articoli_componenti_guard_legame_chiuso',
            'E_BOM_LEGAME_CHIUSO',
            jsonb_build_object(
                'campo',         'valido_al',
                'prodotto_id',   OLD.prodotto_id,
                'componente_id', OLD.componente_id,
                'riga_id',       OLD.id,
                'valido_al',     OLD.valido_al),
            NULL::uuid,
            to_char(OLD.valido_al, 'DD/MM/YYYY'));
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION catalogo.trgfn_articoli_componenti_guard_legame_chiuso()
IS 'Guard BEFORE UPDATE di catalogo.articoli_componenti, fase a03: un legame di distinta la cui fine e'' gia'' passata (script.fn_storia_datata_chiusura sulle date di prima, al giorno di script.fn_data_operativa) non cambia piu'' fine -> E_BOM_LEGAME_CHIUSO, campo valido_al, con la fine nel messaggio. Rimettere il componente nella distinta e'' un legame nuovo. Nessuno stato riapre un legame finito: parla prima della chiave inesistente, della regola del periodo e dei guard di valore, anche quando la fine nuova precede l''inizio. La chiusura di un legame aperto la giudica catalogo.trgfn_articoli_componenti_guard_chiusura. Montato WHEN la fine cambia.';
```

</div>

---
{% include-markdown "signature-core.md" %}
