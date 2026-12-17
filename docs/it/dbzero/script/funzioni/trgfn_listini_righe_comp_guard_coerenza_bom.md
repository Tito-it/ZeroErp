{% include-markdown "it/dbzero/script/manual/trgfn_listini_righe_comp_guard_coerenza_bom.md" %}
# ⚙️ Funzione `trgfn_listini_righe_comp_guard_coerenza_bom`

```sql
CREATE FUNCTION trgfn_listini_righe_comp_guard_coerenza_bom()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_listini_righe_comp_guard_coerenza_bom()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: la riga dei prezzi bundle e' coerente col suo legame di
--   distinta: il legame c'e' ed e' attivo, padre e figlio sono i suoi,
--   il padre e' composito. Il periodo della riga e' quello del legame,
--   non quello della versione: lo tiene la FK temporale
--   fk_listrighe_comp_articoli_comp_temporal.
DECLARE
    v_ac_prodotto_id   catalogo.articoli_componenti.prodotto_id%TYPE;
    v_ac_componente_id catalogo.articoli_componenti.componente_id%TYPE;
    v_ac_attivo        catalogo.articoli_componenti.attivo%TYPE;
    v_padre_is_comp    catalogo.articoli.is_composito%TYPE;
BEGIN
    -- Il legame e l'articolo padre, in una lettura.
    SELECT ac.prodotto_id, ac.componente_id, ac.attivo,
           a_padre.is_composito
      INTO v_ac_prodotto_id, v_ac_componente_id, v_ac_attivo,
           v_padre_is_comp
      FROM catalogo.articoli_componenti ac
      JOIN catalogo.articoli a_padre ON a_padre.id = ac.prodotto_id
     WHERE ac.id = NEW.articolo_componente_id;

    -- 1. articolo_componente_id deve esistere e essere attivo
    IF NOT FOUND OR NOT v_ac_attivo THEN
        PERFORM script.fn_log_and_raise_error(
            'script', TG_NAME, 'E_LISTINO_COMPONENTE_COERENZA_BOM',
            jsonb_build_object(
                'causa', 'articolo_componente_id non trovato o non attivo',
                'articolo_componente_id', NEW.articolo_componente_id
            ),
            NULL::uuid,
            format('articolo_componente_id=%s non trovato o non attivo',
                   NEW.articolo_componente_id)
        );
    END IF;

    -- 2. articolo_padre_id deve coincidere con ac.prodotto_id
    IF NEW.articolo_padre_id IS DISTINCT FROM v_ac_prodotto_id THEN
        PERFORM script.fn_log_and_raise_error(
            'script', TG_NAME, 'E_LISTINO_COMPONENTE_COERENZA_BOM',
            jsonb_build_object(
                'causa', 'articolo_padre_id non coincide con BoM.prodotto_id',
                'articolo_padre_id_ricevuto', NEW.articolo_padre_id,
                'prodotto_id_atteso',          v_ac_prodotto_id
            ),
            NULL::uuid,
            format('articolo_padre_id=%s atteso=%s',
                   NEW.articolo_padre_id, v_ac_prodotto_id)
        );
    END IF;

    -- 3. articolo_figlio_id deve coincidere con ac.componente_id
    IF NEW.articolo_figlio_id IS DISTINCT FROM v_ac_componente_id THEN
        PERFORM script.fn_log_and_raise_error(
            'script', TG_NAME, 'E_LISTINO_COMPONENTE_COERENZA_BOM',
            jsonb_build_object(
                'causa', 'articolo_figlio_id non coincide con BoM.componente_id',
                'articolo_figlio_id_ricevuto', NEW.articolo_figlio_id,
                'componente_id_atteso',         v_ac_componente_id
            ),
            NULL::uuid,
            format('articolo_figlio_id=%s atteso=%s',
                   NEW.articolo_figlio_id, v_ac_componente_id)
        );
    END IF;

    -- 4. padre deve essere composito
    IF NOT COALESCE(v_padre_is_comp, FALSE) THEN
        PERFORM script.fn_log_and_raise_error(
            'script', TG_NAME, 'E_LISTINO_COMPONENTE_COERENZA_BOM',
            jsonb_build_object(
                'causa', 'articolo padre non e'' composito',
                'articolo_padre_id', NEW.articolo_padre_id
            ),
            NULL::uuid,
            format('articolo_padre_id=%s non e'' composito',
                   NEW.articolo_padre_id)
        );
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_listini_righe_comp_guard_coerenza_bom()
IS 'Guard di coerenza col legame di distinta, BEFORE INSERT e UPDATE su vendite.listini_righe_componenti: il legame (articolo_componente_id) esiste ed e'' attivo, articolo_padre_id e articolo_figlio_id sono i suoi, e il padre e'' composito; altrimenti E_LISTINO_COMPONENTE_COERENZA_BOM, col primo che manca. Il periodo della riga e'' quello del legame, e lo tiene la FK temporale fk_listrighe_comp_articoli_comp_temporal; puo'' uscire dal periodo della versione di listino: quando la versione finisce non viene piu'' scelta, e i suoi prezzi finiscono con lei. L''IVA uguale fra padre e figlio la tiene catalogo.articoli_componenti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
