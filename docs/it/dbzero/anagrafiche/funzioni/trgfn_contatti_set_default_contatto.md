{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_contatti_set_default_contatto.md" %}
# ⚙️ Funzione `trgfn_contatti_set_default_contatto`

```sql
CREATE FUNCTION trgfn_contatti_set_default_contatto()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_contatti_set_default_contatto()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- interruttori calcolati qui: nessuna colonna ne e' il riflesso
    v_entra   boolean;
    v_chiesto boolean;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il predefinito della riga di contesto (soggetto, ruolo,
    --   istanza): il primo contatto che entra nel contesto, o
    --   quello che lo chiede.
    --
    -- Regole:
    --   - entra nel contesto chi nasce o cambia soggetto, ruolo
    --     o istanza;
    --   - chiede il segno chi lo passa a true (all'INSERT, o da
    --     false a true); un segno portato da un altro contesto
    --     non e' una richiesta;
    --   1. chi chiede il segno lo toglie agli altri del contesto;
    --   2. chi entra senza chiederlo e' predefinito se il
    --      contesto non ne ha uno;
    --   3. default_context = il livello del predefinito, NULL
    --      sugli altri;
    --   - prima della domanda «il contesto ha un predefinito?» si
    --     prende la riga del soggetto FOR NO KEY UPDATE: due contatti
    --     che entrano insieme in un contesto vuoto si mettono in fila,
    --     e il secondo vede il primo.
    --   Il segno tolto lo giudica trgfn_contatti_guard_predefinito.
    -- =========================================================
    v_entra := TG_OP = 'INSERT'
            OR (OLD.soggetto_id, OLD.soggetto_ruolo_id, OLD.istanza_utility_id)
               IS DISTINCT FROM
               (NEW.soggetto_id, NEW.soggetto_ruolo_id, NEW.istanza_utility_id);
    v_chiesto := NEW.is_default AND (TG_OP = 'INSERT' OR NOT OLD.is_default);

    -- 0) Il lucchetto: chi entra o chiede il segno si mette in fila sul
    --    soggetto, prima di leggere i predefiniti del contesto.
    IF v_chiesto OR v_entra THEN
        PERFORM 1
           FROM anagrafiche.soggetti s
          WHERE s.id = NEW.soggetto_id
            FOR NO KEY UPDATE;
    END IF;

    IF v_chiesto THEN
        -- 1) Il segno passa a questa riga.
        UPDATE anagrafiche.contatti c
           SET is_default = false
         WHERE c.soggetto_id = NEW.soggetto_id
           AND c.soggetto_ruolo_id  IS NOT DISTINCT FROM NEW.soggetto_ruolo_id
           AND c.istanza_utility_id IS NOT DISTINCT FROM NEW.istanza_utility_id
           AND c.is_default
           AND c.id <> NEW.id;
    ELSIF v_entra THEN
        -- 2) Chi entra senza chiederlo: predefinito se il contesto non ne ha.
        NEW.is_default := NOT EXISTS (
            SELECT 1
              FROM anagrafiche.contatti c
             WHERE c.soggetto_id = NEW.soggetto_id
               AND c.soggetto_ruolo_id  IS NOT DISTINCT FROM NEW.soggetto_ruolo_id
               AND c.istanza_utility_id IS NOT DISTINCT FROM NEW.istanza_utility_id
               AND c.is_default
               AND c.id <> NEW.id);
    END IF;

    -- 3) L'etichetta del livello.
    NEW.default_context := CASE
        WHEN NOT NEW.is_default               THEN NULL
        WHEN NEW.istanza_utility_id IS NOT NULL THEN 'istanza'
        WHEN NEW.soggetto_ruolo_id  IS NOT NULL THEN 'ruolo'
        ELSE 'soggetto'
    END;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_contatti_set_default_contatto()
IS 'Trigger BEFORE INSERT OR UPDATE su anagrafiche.contatti (fase a20): il predefinito della riga di contesto (soggetto, ruolo, istanza). Chi chiede il segno (is_default a true all''INSERT, o da false a true) lo toglie agli altri del contesto; chi entra nel contesto (nasce, o cambia soggetto, ruolo o istanza) senza chiederlo e'' predefinito se il contesto non ne ha uno. Un segno portato da un altro contesto non e'' una richiesta. Prima di leggere i predefiniti prende la riga del soggetto FOR NO KEY UPDATE: due contatti che entrano insieme in un contesto vuoto si mettono in fila, e il secondo trova il primo. default_context e'' il livello del predefinito (soggetto|ruolo|istanza), NULL sugli altri. Non scrive anagrafiche.soggetti: il predefinito del soggetto e'' il contatto con default_context = ''soggetto''. Il segno tolto e il predefinito cancellato li giudica anagrafiche.trgfn_contatti_guard_predefinito; l''unicita'' la scrive l''indice uq_contatti_predefinito_contesto. La regola sta nella nota _contatto-predefinito.';
```

</div>

---
{% include-markdown "signature-core.md" %}
