{% include-markdown "it/dbzero/vendite/manual/trgfn_listini_versioni_guard_per_stato.md" %}
# ⚙️ Funzione `trgfn_listini_versioni_guard_per_stato`

```sql
CREATE FUNCTION trgfn_listini_versioni_guard_per_stato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_listini_versioni_guard_per_stato()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: che cosa si cambia di una versione di listino nello
--   stato in cui e' (BEFORE UPDATE), e se si cancella (BEFORE
--   DELETE). In bozza tutto; fuori dalla bozza la sola fine, e
--   nemmeno quella se la versione e' ferma
--   (vendite.fn_listino_versione_ferma).
DECLARE
    v_stato  config.stati_doc_listino_versioni.codice_interno%TYPE;
    v_iniziale config.stati_doc_listino_versioni.iniziale%TYPE;
    -- Nomi di colonna della tabella: nessuna colonna di cui
    -- siano il riflesso. Libere le colonne fuori dal confronto (le
    -- tecniche e le generate, validita compresa:
    -- script.fn_colonne_fuori_confronto) e lo stato, che cambia dal verbo.
    v_libere text[] := script.fn_colonne_fuori_confronto(TG_RELID)
                        || ARRAY['stato_doc_listino_versione_id']::text[];
    v_campo  text;
    -- La fine cambia? Un confronto, nessuna colonna dietro.
    v_fine_cambia boolean;
BEGIN
    SELECT s.codice_interno, s.iniziale INTO v_stato, v_iniziale
      FROM config.stati_doc_listino_versioni s
     WHERE s.id = OLD.stato_doc_listino_versione_id;

    -- Se si cancella lo dice script.fn_check_versione_listino_eliminabile
    -- (20261028-36): la stessa regola del verbo e del pulsante.
    IF TG_OP = 'DELETE' THEN
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'vendite', TG_NAME::text,
            script.fn_check_versione_listino_eliminabile(OLD.id),
            NULL,
            NULL::uuid,  -- la transazione in corso, non l'ultima scrittura della riga
            jsonb_build_object('versione_id', OLD.id, 'listino_id', OLD.listino_id,
                               'stato', v_stato));
        RETURN OLD;
    END IF;

    -- In bozza (lo stato iniziale del vocabolario) tutto si cambia.
    IF v_iniziale THEN
        RETURN NEW;
    END IF;

    -- Fuori dalla bozza si cambia la sola fine (dai verbi, sotto),
    -- se la versione non e' ferma. Conta la fine di PRIMA: la
    -- funzione legge la riga salvata, e un'attivazione puo' dare
    -- alla precedente una fine gia' passata.
    v_fine_cambia := NEW.valido_al IS DISTINCT FROM OLD.valido_al;
    IF v_fine_cambia AND NOT vendite.fn_listino_versione_ferma(OLD.id) THEN
        v_libere := array_append(v_libere, 'valido_al');
    END IF;

    -- Il primo campo cambiato fuori da quelli liberi, nell'ordine
    -- delle colonne della tabella.
    SELECT a.attname INTO v_campo
      FROM pg_catalog.pg_attribute a
     WHERE a.attrelid = TG_RELID
       AND a.attnum > 0
       AND NOT a.attisdropped
       AND a.attname <> ALL (v_libere)
       AND (to_jsonb(NEW) -> a.attname) IS DISTINCT FROM (to_jsonb(OLD) -> a.attname)
     ORDER BY a.attnum
     LIMIT 1;

    IF FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', TG_NAME::text, 'E_LISTINO_VERSIONE_CAMPO_NON_MODIFICABILE',
            jsonb_build_object('versione_id', OLD.id, 'listino_id', OLD.listino_id,
                               'stato', v_stato, 'campo', v_campo),
            NULL::uuid,  -- la transazione in corso, non l'ultima scrittura della riga
            OLD.codice_versione::text,
            -- La parola che l'operatore vede: in vigore, futura, finita.
            (SELECT sv.descrizione
               FROM vendite.fn_listino_versione_stato_visibile(
                        OLD.stato_doc_listino_versione_id,
                        OLD.valido_dal, OLD.valido_al) sv),
            v_campo);
    END IF;

    -- La fine: solo dalla porta dei verbi («Chiudi»,
    -- l'attivazione), per QUESTA versione, dal proprietario della
    -- tabella.
    IF v_fine_cambia
       AND NOT (COALESCE(current_setting('zeroerp.listino_versione_fine', true), '') = OLD.id::text
                AND script.fn_is_proprietario_tabella(TG_RELID)) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', TG_NAME::text, 'E_LISTINO_VERSIONE_FINE_SOLO_DAL_VERBO',
            jsonb_build_object('versione_id', OLD.id, 'listino_id', OLD.listino_id,
                               'valido_al_prima', OLD.valido_al,
                               'valido_al', NEW.valido_al),
            NULL::uuid,  -- la transazione in corso, non l'ultima scrittura della riga
            OLD.codice_versione::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_listini_versioni_guard_per_stato()
IS 'Guard di una versione di listino, stato per stato (BEFORE UPDATE e BEFORE DELETE): in bozza, lo stato iniziale del vocabolario config.stati_doc_listino_versioni, tutto si cambia e si cancella; fuori dalla bozza si cambia solo valido_al (la chiusura programmata, la riapertura di una finita, la chiusura delle precedenti all''attivazione di una nuova), e solo dalla porta dei verbi vendite.fn_programma_chiusura_versione_listino e vendite.fn_attiva_versione_listino (GUC transazionale zeroerp.listino_versione_fine = id della versione, e il proprietario della tabella, script.fn_is_proprietario_tabella; senza: E_LISTINO_VERSIONE_FINE_SOLO_DAL_VERBO); di una ferma, cioe'' finita con una versione successiva (vendite.fn_listino_versione_ferma, sulla fine di prima), niente. Se si cancella lo dice script.fn_check_versione_listino_eliminabile, la stessa regola del verbo vendite.fn_elimina_versione_listino e del pulsante (vendite.vw_listini_versioni_azioni), e il ramo DELETE ne solleva il primo motivo (fuori dalla bozza E_LISTINO_VERSIONE_NON_ELIMINABILE; una bozza citata da un documento E_LISTINO_VERSIONE_CITATA); un altro campo cambiato fuori dalla bozza: E_LISTINO_VERSIONE_CAMPO_NON_MODIFICABILE, col primo campo nell''ordine delle colonne e lo stato visibile della versione (vendite.fn_listino_versione_stato_visibile). Lo stato non e'' un campo di questa regola (guard di transizione, porta); le colonne fuori dal confronto non contano (script.fn_colonne_fuori_confronto: le tecniche e le generate, validita compresa).';
```

</div>

---
{% include-markdown "signature-core.md" %}
