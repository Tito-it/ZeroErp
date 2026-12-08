{% include-markdown "it/dbzero/documenti/manual/trgfn_template_documenti_versioni_protect_pubblicata.md" %}
# ⚙️ Funzione `trgfn_template_documenti_versioni_protect_pubblicata`

```sql
CREATE FUNCTION trgfn_template_documenti_versioni_protect_pubblicata()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION documenti.trgfn_template_documenti_versioni_protect_pubblicata()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo:
--   Lo stato di una versione di template ha un verbo solo,
--   documenti.fn_pubblica_template_documento_versione:
--   1. una versione nasce in BOZZA;
--   2. esce dalla bozza solo pubblicandosi: BOZZA -> PUBBLICATA,
--      con le sole date cambiate, a porta aperta;
--   3. fuori bozza (PUBBLICATA o OBSOLETA) non si modifica: le
--      colonne del montaggio restano quelle della pubblicazione
--      (titolo, meta e attivo, fuori dal montaggio, restano
--      correggibili). Per ogni cambio si crea una BOZZA. Unica
--      eccezione: la chiusura che la pubblicazione fa della versione
--      precedente, PUBBLICATA -> OBSOLETA con valido_al che si
--      accorcia, a porta aperta. Nella chiusura il confronto e' il
--      complemento (cambiano solo stato e valido_al, e le colonne
--      fuori confronto: audit, tx_id, generate), non un elenco:
--      dentro il verbo anche titolo, meta, attivo e l'origine della
--      copia restano ferme, e una colonna nuova nasce ferma.
--   La porta e' zeroerp.allow_template_versione_pubblicazione_override,
--   ed e' aperta solo se vale l'id del modello della riga E chi scrive
--   e' il proprietario della tabella (script.fn_is_proprietario_tabella):
--   cioe' solo dentro il verbo, che e' SECURITY DEFINER. L'applicazione
--   non la apre, nemmeno accendendo la GUC: una scrittura diretta che
--   la accende resta fuori dal verbo.
--
-- La sessione del migratore (seed, changeSet:
-- dbops.fn_sessione_del_migratore, che legge session_user) scrive lo
-- stato senza porta (regole 1 e 2): e' come nasce uno standard. Non e'
-- il proprietario per current_user, che dentro il verbo DEFINER lo e'
-- anche per l'applicazione. L'immutabilita' (regola 3) vale per tutti.
--
-- Errori:
--   E_DOCUMENTI_VERSIONE_STATO_FUORI_VERBO      (regole 1 e 2)
--   E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE  (regola 3)
DECLARE
  -- la porta: la GUC sulla riga (l'id del modello) e il proprietario; un
  --   esito, non il riflesso di una colonna
  v_mobili text[];  -- le colonne che la chiusura cambia: un elenco, nessuna colonna
  v_porta boolean := current_setting(
      'zeroerp.allow_template_versione_pubblicazione_override', true)
        IS NOT DISTINCT FROM NEW.template_documento_id::text
      AND script.fn_is_proprietario_tabella(TG_RELID);
BEGIN
  -- 1. La nascita. IF annidati: OLD si legge solo sull'UPDATE.
  IF TG_OP = 'INSERT' THEN
    IF NEW.stato <> 'BOZZA'
       AND NOT dbops.fn_sessione_del_migratore() THEN
      PERFORM script.fn_log_and_raise_error(
        'documenti', 'trgfn_template_documenti_versioni_protect_pubblicata',
        'E_DOCUMENTI_VERSIONE_STATO_FUORI_VERBO',
        jsonb_build_object(
          'template_documento_id', NEW.template_documento_id,
          'versione',              NEW.versione,
          'operazione',            TG_OP,
          'stato_nuovo',           NEW.stato),
        NULL::uuid,
        NEW.versione::text);
    END IF;
    RETURN NEW;
  END IF;

  -- 2. L'uscita dalla bozza.
  IF OLD.stato = 'BOZZA' THEN
    IF NEW.stato = 'BOZZA'
       OR dbops.fn_sessione_del_migratore() THEN
      RETURN NEW;
    END IF;

    IF NEW.stato = 'PUBBLICATA'
       AND v_porta
       AND (NEW.html_template, NEW.css_template, NEW.markdown_template,
            NEW.render_engine_id, NEW.formato_template, NEW.page_format,
            NEW.page_orientation, NEW.margin_top_mm, NEW.margin_right_mm,
            NEW.margin_bottom_mm, NEW.margin_left_mm,
            NEW.context_schema, NEW.versione_contesto,
            NEW.template_documento_id, NEW.versione)
           IS NOT DISTINCT FROM
           (OLD.html_template, OLD.css_template, OLD.markdown_template,
            OLD.render_engine_id, OLD.formato_template, OLD.page_format,
            OLD.page_orientation, OLD.margin_top_mm, OLD.margin_right_mm,
            OLD.margin_bottom_mm, OLD.margin_left_mm,
            OLD.context_schema, OLD.versione_contesto,
            OLD.template_documento_id, OLD.versione)
    THEN
      RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
      'documenti', 'trgfn_template_documenti_versioni_protect_pubblicata',
      'E_DOCUMENTI_VERSIONE_STATO_FUORI_VERBO',
      jsonb_build_object(
        'template_documento_id', OLD.template_documento_id,
        'versione',              OLD.versione,
        'operazione',            TG_OP,
        'stato',                 OLD.stato,
        'stato_nuovo',           NEW.stato,
        'porta',                 v_porta),
      NULL::uuid,
      OLD.versione::text);
  END IF;

  -- 3. Fuori bozza. La chiusura cambia solo stato e valido_al: il
  --    resto si confronta per complemento.
  IF OLD.stato IN ('PUBBLICATA', 'OBSOLETA') THEN
    v_mobili := ARRAY['stato', 'valido_al']::text[]
                || script.fn_colonne_fuori_confronto(TG_RELID);
    IF OLD.stato = 'PUBBLICATA'
       AND NEW.stato = 'OBSOLETA'
       AND v_porta
       AND NEW.valido_al IS NOT NULL
       AND (OLD.valido_al IS NULL OR NEW.valido_al <= OLD.valido_al)
       AND (to_jsonb(NEW) - v_mobili) IS NOT DISTINCT FROM (to_jsonb(OLD) - v_mobili)
    THEN
      RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
      'documenti', 'trgfn_template_documenti_versioni_protect_pubblicata',
      'E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE',
      jsonb_build_object(
        'template_documento_id', OLD.template_documento_id,
        'versione', OLD.versione,
        'stato', OLD.stato,
        'stato_nuovo', NEW.stato
      ),
      NULL::uuid,
      VARIADIC ARRAY[]::text[]
    );
  END IF;
  RETURN NEW;
END;
$function$

COMMENT ON FUNCTION documenti.trgfn_template_documenti_versioni_protect_pubblicata()
IS 'Lo stato di una versione di template ha un verbo solo, documenti.fn_pubblica_template_documento_versione. Una versione nasce in BOZZA; ne esce solo pubblicandosi, da BOZZA a PUBBLICATA con le sole date cambiate; fuori bozza (PUBBLICATA o OBSOLETA) le colonne del montaggio, origine della copia (derivata_da_versione_id) compresa, non cambiano e lo stato non torna indietro; titolo, meta e attivo, fuori dal montaggio, restano correggibili. Fa eccezione la chiusura che la pubblicazione fa della versione precedente, da PUBBLICATA a OBSOLETA con valido_al accorciato e nient''altro cambiato. Il «nient''altro» e'' un complemento: nella chiusura cambiano solo stato e valido_al, piu'' le colonne fuori confronto (script.fn_colonne_fuori_confronto); titolo, meta, attivo, l''origine della copia e ogni colonna nuova restano ferme. Le due scritture della pubblicazione passano dalla porta zeroerp.allow_template_versione_pubblicazione_override, aperta solo se vale l''id del modello della riga e chi scrive e'' il proprietario della tabella (script.fn_is_proprietario_tabella): cioe'' solo dentro il verbo, SECURITY DEFINER. L''applicazione non la apre, nemmeno accendendo la GUC. La sessione del migratore (dbops.fn_sessione_del_migratore) scrive lo stato senza porta, come nasce uno standard; l''immutabilita'' fuori bozza vale per tutti. Rifiuti: E_DOCUMENTI_VERSIONE_STATO_FUORI_VERBO (nascita o uscita dalla bozza fuori dal verbo), E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE (una versione fuori bozza modificata).';
```

</div>

---
{% include-markdown "signature-core.md" %}
