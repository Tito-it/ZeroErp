{% include-markdown "it/dbzero/vendite/manual/trgfn_listini_righe_comp_guard_immutabilita_v5.md" %}
# ⚙️ Funzione `trgfn_listini_righe_comp_guard_immutabilita_v5`

```sql
CREATE FUNCTION trgfn_listini_righe_comp_guard_immutabilita_v5()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_listini_righe_comp_guard_immutabilita_v5()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: BEFORE INS/UPD/DEL su listini_righe_componenti: i prezzi dei
--   componenti si scrivono solo in bozza, come le righe
--   (script.fn_check_listino_riga_scrivibile, la stessa che dice la
--   superficie della versione). Eccezione: la porta del legame (GUC
--   zeroerp.legame_distinta_chiudi = id del legame, col proprietario
--   della tabella) cambia la sola valido_al: piu' corta quando il
--   legame si chiude, uguale alla sua quando si allunga.
--   Il periodo si legge da valido_dal/valido_al: validita e' STORED
--   generated, non visibile nei BEFORE trigger.
DECLARE
    v_porta    text := COALESCE(current_setting('zeroerp.legame_distinta_chiudi', true), '');
    -- Nomi di colonna della tabella: la porta del legame cambia la
    --   sola valido_al; fuori dal confronto anche le tecniche e le
    --   generate, validita compresa (script.fn_colonne_fuori_confronto).
    v_porta_cambia text[] := ARRAY['valido_al']::text[] || script.fn_colonne_fuori_confronto(TG_RELID);
BEGIN
    -- La porta del legame: solo la fine, solo per il legame della
    -- riga, solo dal proprietario. O piu' corta, o quella del legame.
    IF TG_OP = 'UPDATE'
       AND v_porta = OLD.articolo_componente_id::text
       AND script.fn_is_proprietario_tabella(TG_RELID)
       AND (to_jsonb(NEW) - v_porta_cambia) = (to_jsonb(OLD) - v_porta_cambia)
       AND (NEW.valido_al < COALESCE(OLD.valido_al, 'infinity'::date)
            OR NEW.valido_al IS NOT DISTINCT FROM
               (SELECT ac.valido_al
                  FROM catalogo.articoli_componenti ac
                 WHERE ac.id = OLD.articolo_componente_id))
    THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', TG_NAME::text,
        script.fn_check_listino_riga_scrivibile(
            CASE WHEN TG_OP = 'INSERT' THEN NEW.listino_versione_id ELSE OLD.listino_versione_id END,
            CASE WHEN TG_OP = 'INSERT' THEN NULL ELSE OLD.id END,
            TG_OP),
        NULL,
        NULL::uuid,  -- la transazione in corso, non l'ultima scrittura della riga
        jsonb_build_object('operazione', TG_OP, 'tabella', 'listini_righe_componenti'));

    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_listini_righe_comp_guard_immutabilita_v5()
IS 'Trigger BEFORE INS/UPD/DEL su vendite.listini_righe_componenti: i prezzi bundle si scrivono solo in bozza, lo stato iniziale del vocabolario config.stati_doc_listino_versioni, come le righe. Solleva il primo motivo di script.fn_check_listino_riga_scrivibile, la regola che dice anche la superficie vendite.vw_listini_versioni_azioni (prezzi_bundle_blocco_*): finita E_RIGA_LISTINO_VERSIONE_CHIUSA, fuori dalla bozza E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA, per ogni colonna, attivo compreso (disattivare un prezzo bundle cambia il prezzo che il resolver risolve). Una bozza si elimina con le sue righe da vendite.fn_elimina_versione_listino. Una sola eccezione, la fine che segue il legame di distinta: con la GUC transazionale zeroerp.legame_distinta_chiudi = id del legame della riga (articolo_componente_id) e il proprietario della tabella (script.fn_is_proprietario_tabella), la riga cambia la sola valido_al, o piu'' corta di adesso o uguale a quella del legame (aperta compresa), e il resto resta fermo. La porta l''aprono catalogo.fn_chiudi_legame_distinta, che accorcia i prezzi col permesso e la conferma, e catalogo.trgfn_articoli_componenti_prolunga_prezzi, che li allunga quando il legame si allunga: il prezzo porta il periodo del legame (FK temporale fk_listrighe_comp_articoli_comp_temporal). E'' il verbo dell''azione PREZZI_BUNDLE_LISTINO nel registro config.azioni_riga: i prezzi bundle si scrivono direttamente, e chi rifiuta e'' questo guard.';
```

</div>

---
{% include-markdown "signature-core.md" %}
