{% include-markdown "it/dbzero/script/manual/trgfn_righe_default_posizione_descrizione.md" %}
# ⚙️ Funzione `trgfn_righe_default_posizione_descrizione`

```sql
CREATE FUNCTION trgfn_righe_default_posizione_descrizione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_righe_default_posizione_descrizione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_riga           jsonb;    -- NEW in forma generica: la colonna FK la dice il montaggio
    v_con_posizione  boolean;  -- la tabella ha riga_nr: la riga ha una posizione nel documento
BEGIN
    -- =========================================================
    -- Scopo:
    --   Una riga di documento nasce in coda: riga_nr lo assegna
    --   sempre il database, anche se chi scrive ne passa uno
    --   (D-RD-26). E una riga senza descrizione prende quella
    --   dell'articolo.
    --
    -- Montaggio: BEFORE INSERT FOR EACH ROW, fase a01. La tabella
    --   ha descrizione e articolo_id. Se ha anche riga_nr la riga ha
    --   una posizione nel documento, e il montaggio porta un
    --   argomento: la colonna FK della riga verso la testata. Se
    --   riga_nr non c'e' (le attivita' di commessa e fatturabili:
    --   la loro riga non si stampa in un ordine scelto) il montaggio
    --   non porta argomenti, e resta la sola descrizione. Il numero
    --   degli argomenti lo dice la tabella, non chi monta: un
    --   montaggio senza argomento su una tabella con riga_nr
    --   solleva.
    -- ⭐ La coda la legge script.fn_riga_posizione_in_coda, con gli
    --   occhi del proprietario e sotto il lucchetto della testata.
    -- ⚠️ In modifica riga_nr non si scrive qui: lo cambia solo lo
    --   spostamento della riga.
    -- =========================================================
    v_riga := to_jsonb(NEW);
    v_con_posizione := jsonb_exists(v_riga, 'riga_nr');

    IF TG_OP <> 'INSERT' OR TG_WHEN <> 'BEFORE' OR TG_LEVEL <> 'ROW'
       OR NOT jsonb_exists_all(v_riga, ARRAY['descrizione', 'articolo_id'])
       OR (v_con_posizione
           AND (TG_NARGS <> 1 OR NOT jsonb_exists(v_riga, TG_ARGV[0])))
       OR (NOT v_con_posizione AND TG_NARGS <> 0) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'table',  TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'tgargs', to_jsonb(TG_ARGV)),
            NULL::uuid,
            TG_NAME || ': BEFORE INSERT FOR EACH ROW, su una tabella con descrizione e articolo_id; con riga_nr un argomento (la colonna FK verso la testata), senza riga_nr nessuno');
    END IF;

    -- NULL solo sotto FORCE (coda taciuta): resta il numero passato.
    IF v_con_posizione THEN
        NEW.riga_nr := COALESCE(
                           script.fn_riga_posizione_in_coda(
                               TG_RELID, TG_NAME, (v_riga ->> TG_ARGV[0])::bigint),
                           NEW.riga_nr);
    END IF;

    IF NULLIF(btrim(NEW.descrizione), '') IS NULL THEN
        NEW.descrizione := (SELECT a.descrizione
                              FROM catalogo.articoli a
                             WHERE a.id = NEW.articolo_id);
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION script.trgfn_righe_default_posizione_descrizione()
IS 'Building block delle righe di documento, BEFORE INSERT FOR EACH ROW in fase a01: se la descrizione è vuota la prende dall''articolo (catalogo.articoli.descrizione); sulle righe con la posizione (la tabella ha riga_nr) assegna riga_nr in coda, SEMPRE, anche se chi scrive ne passa uno (la posizione la decide solo il database; cambia solo dallo spostamento della riga; sotto FORCE la coda tace e resta quello passato). Su una tabella con riga_nr il montaggio porta un argomento, la colonna FK della riga verso la testata; senza riga_nr nessuno. La coda la legge script.fn_riga_posizione_in_coda sotto il lucchetto della testata. Montaggio sbagliato (evento, numero di argomenti, colonne mancanti): E_TRIGGER_ARGOMENTI_INVALIDI. Montato con la posizione su vendite.preventivi_righe, ordini_righe, ddt_righe, fatture_righe, resi_righe; senza su vendite.commesse_attivita e attivita_fatturabili.';
```

</div>

---
{% include-markdown "signature-core.md" %}
