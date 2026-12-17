{% include-markdown "it/dbzero/vendite/manual/trgfn_contratti_freeze_listino_versione.md" %}
# ⚙️ Funzione `trgfn_contratti_freeze_listino_versione`

```sql
CREATE FUNCTION trgfn_contratti_freeze_listino_versione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_contratti_freeze_listino_versione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$

-- Scopo: al momento dell'attivazione (dallo stato iniziale allo stato di
--   emissione, che il vocabolario marca), verifica il negoziato puro o il
--   listino, e fissa la versione dei contratti a prezzi bloccati.
-- A) listino_id IS NULL: almeno una AGGIUNTA con prezzo
--    (E_CONTRATTO_NEGOZIATO_PURO_SENZA_RIGHE).
-- B) con listino: deve avere una versione in vigore alla piu' tarda fra
--    oggi e l'inizio del contratto, o non si attiva: il primo motivo di
--    script.fn_check_listino_congelabile, lo stesso della capability.
-- C) a prezzi bloccati fissa quella versione; se l'ha gia' portata
--    l'offerta, resta quella. Gli altri seguono il listino e la versione
--    resta vuota.
-- Esce senza effetti su qualsiasi altra transizione.
DECLARE
    v_codice_da   config.stati_doc_contratti.codice_interno%TYPE;
    v_codice_a    config.stati_doc_contratti.codice_interno%TYPE;
    -- La partenza e' lo stato iniziale, la destinazione quello di emissione?
    v_iniziale_da config.stati_doc_contratti.iniziale%TYPE;
    v_emissione_a config.stati_doc_contratti.emissione%TYPE;
BEGIN
    SELECT
        max(CASE WHEN id = OLD.stato_doc_contratto_id THEN codice_interno END),
        max(CASE WHEN id = NEW.stato_doc_contratto_id THEN codice_interno END),
        bool_or(iniziale)  FILTER (WHERE id = OLD.stato_doc_contratto_id),
        bool_or(emissione) FILTER (WHERE id = NEW.stato_doc_contratto_id)
      INTO v_codice_da, v_codice_a, v_iniziale_da, v_emissione_a
      FROM config.stati_doc_contratti
     WHERE id IN (OLD.stato_doc_contratto_id, NEW.stato_doc_contratto_id);

    -- Attivo solo dallo stato iniziale allo stato di emissione.
    IF (v_iniziale_da AND v_emissione_a) IS NOT TRUE THEN
        RETURN NEW;
    END IF;

    IF NEW.listino_id IS NULL THEN
        -- Negoziato puro: almeno una AGGIUNTA con prezzo valorizzato
        IF NOT EXISTS (
            SELECT 1
              FROM vendite.contratti_righe cr
             WHERE cr.contratto_id = NEW.id
               AND cr.tipo_eccezione = 'AGGIUNTA'::vendite.tipo_eccezione_contratto
               AND cr.prezzo_unitario IS NOT NULL
               AND cr.attivo = TRUE
        ) THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite',
                TG_NAME::text,
                'E_CONTRATTO_NEGOZIATO_PURO_SENZA_RIGHE',
                jsonb_build_object('contratto_id', NEW.id, 'numero', NEW.numero),
                NULL::uuid,
                NEW.id::text
            );
        END IF;
        RETURN NEW;
    END IF;

    -- Con listino: prima il predicato, poi il congelamento.
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', TG_NAME::text,
        script.fn_check_listino_congelabile('CONTRATTO', NEW.listino_id, NEW.listino_versione_id, NEW.valido_dal),
        NULL,
        NULL::uuid,
        jsonb_build_object('contratto_id', NEW.id, 'numero', NEW.numero));

    IF NEW.listino_versione_bloccata THEN
        NEW.listino_versione_id := vendite.fn_listino_versione_operativa(
            NEW.listino_id, NEW.listino_versione_id, NEW.valido_dal);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_contratti_freeze_listino_versione()
IS 'Trigger BEFORE UPDATE su vendite.contratti, solo sul passaggio dallo stato iniziale allo stato di emissione (le colonne iniziale ed emissione di config.stati_doc_contratti: l''attivazione). Negoziato puro (listino_id NULL): richiede almeno un''AGGIUNTA attiva con prezzo (E_CONTRATTO_NEGOZIATO_PURO_SENZA_RIGHE). Con listino: solleva il primo motivo di script.fn_check_listino_congelabile(''CONTRATTO'', ...), cioe'' nessuna versione in vigore alla piu'' tarda fra oggi e l''inizio del contratto (E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO). Solo se il contratto e'' a prezzi bloccati (listino_versione_bloccata) fissa listino_versione_id con vendite.fn_listino_versione_operativa; una versione gia'' portata dall''offerta resta, anche se nel frattempo e'' finita: e'' quella che il cliente ha accettato. Gli altri contratti seguono il listino e non portano una versione. La capability script.fn_available_actions_contratto legge la stessa check e spegne «Attiva» col motivo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
