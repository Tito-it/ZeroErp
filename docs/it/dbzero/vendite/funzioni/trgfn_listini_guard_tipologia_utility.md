{% include-markdown "it/dbzero/vendite/manual/trgfn_listini_guard_tipologia_utility.md" %}
# ⚙️ Funzione `trgfn_listini_guard_tipologia_utility`

```sql
CREATE FUNCTION trgfn_listini_guard_tipologia_utility()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_listini_guard_tipologia_utility()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: il listino nasce, o cambia utility e tipo, solo su una coppia
--   (utility_id, tipologia_id) che l'utility ammette.
-- Regole:
--   - La coppia la giudica config.fn_tipologia_listino_ammessa: qui non si
--     legge la matrice
--   - Coppia non ammessa → errore E_LISTINO_TIPOLOGIA_UTILITY
--   - Scatta su INSERT e UPDATE OF utility_id, tipologia_id: la seconda
--     forma vale anche quando le colonne sono nominate senza cambiare,
--     e allora non si giudica. Un listino che c'e' resta com'e' anche
--     se il suo tipo e' stato spento
--   - La frase nomina l'utility e il tipo con le loro descrizioni: gli id
--     restano nel contesto
DECLARE
    v_utility   config.utilities.descrizione%TYPE;
    v_tipologia config.listini_tipologie.descrizione%TYPE;
BEGIN
    -- La stessa coppia di prima: niente da giudicare.
    IF TG_OP = 'UPDATE' THEN
        IF NEW.utility_id IS NOT DISTINCT FROM OLD.utility_id
           AND NEW.tipologia_id IS NOT DISTINCT FROM OLD.tipologia_id THEN
            RETURN NEW;
        END IF;
    END IF;

    IF NOT config.fn_tipologia_listino_ammessa(NEW.utility_id, NEW.tipologia_id) THEN
        SELECT u.descrizione INTO v_utility
          FROM config.utilities u
         WHERE u.id = NEW.utility_id;

        SELECT lt.descrizione INTO v_tipologia
          FROM config.listini_tipologie lt
         WHERE lt.id = NEW.tipologia_id;

        PERFORM script.fn_log_and_raise_error(
            'vendite',
            'vendite.trgfn_listini_guard_tipologia_utility',
            'E_LISTINO_TIPOLOGIA_UTILITY',
            jsonb_build_object(
                'campo', 'tipologia_id',
                'listino_id', NEW.id,
                'utility_id', NEW.utility_id,
                'tipologia_id', NEW.tipologia_id
            ),
            NULL::uuid,
            COALESCE(v_utility, NEW.utility_id::text, '?'),
            COALESCE(v_tipologia, NEW.tipologia_id::text, '?')
        );
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_listini_guard_tipologia_utility()
IS 'Guard: il listino nasce, o cambia utility e tipo, solo su una coppia che l''utility ammette. Un UPDATE che rimanda la stessa coppia passa: un listino che c''e'' resta modificabile anche se il suo tipo e'' stato spento. La coppia la giudica config.fn_tipologia_listino_ammessa; se non e'' ammessa solleva E_LISTINO_TIPOLOGIA_UTILITY, con le descrizioni dell''utility e del tipo nella frase e gli id nel contesto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
