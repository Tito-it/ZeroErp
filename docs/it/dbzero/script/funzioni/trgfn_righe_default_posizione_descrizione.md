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
    v_riga jsonb;  -- NEW in forma generica: la colonna FK la dice il montaggio
BEGIN
    -- =========================================================
    -- Scopo:
    --   Una riga di documento nasce in coda: riga_nr lo assegna
    --   sempre il database, anche se chi scrive ne passa uno
    --   (D-RD-26). E una riga senza descrizione prende quella
    --   dell'articolo.
    --
    -- Montaggio: BEFORE INSERT FOR EACH ROW, fase a01, con un
    --   argomento: la colonna FK della riga verso la testata.
    --   La tabella ha riga_nr, descrizione e articolo_id.
    -- ⭐ La coda la legge script.fn_riga_posizione_in_coda, con gli
    --   occhi del proprietario e sotto il lucchetto della testata.
    -- ⚠️ In modifica riga_nr non si scrive qui: lo cambia solo lo
    --   spostamento della riga.
    -- =========================================================
    v_riga := to_jsonb(NEW);

    IF TG_OP <> 'INSERT' OR TG_WHEN <> 'BEFORE' OR TG_LEVEL <> 'ROW'
       OR TG_NARGS <> 1
       OR NOT jsonb_exists(v_riga, TG_ARGV[0])
       OR NOT jsonb_exists_all(v_riga, ARRAY['riga_nr', 'descrizione', 'articolo_id']) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'table',  TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'tgargs', to_jsonb(TG_ARGV)),
            NULL::uuid,
            TG_NAME || ': BEFORE INSERT FOR EACH ROW, un argomento (la colonna FK verso la testata), su una tabella con riga_nr, descrizione e articolo_id');
    END IF;

    -- NULL solo sotto FORCE (coda taciuta): resta il numero passato.
    NEW.riga_nr := COALESCE(
                       script.fn_riga_posizione_in_coda(
                           TG_RELID, TG_NAME, (v_riga ->> TG_ARGV[0])::bigint),
                       NEW.riga_nr);

    IF NULLIF(btrim(NEW.descrizione), '') IS NULL THEN
        NEW.descrizione := (SELECT a.descrizione
                              FROM catalogo.articoli a
                             WHERE a.id = NEW.articolo_id);
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION script.trgfn_righe_default_posizione_descrizione()
IS 'Building block delle righe di documento, BEFORE INSERT FOR EACH ROW in fase a01: assegna riga_nr in coda, SEMPRE, anche se chi scrive ne passa uno (la posizione la decide solo il database; cambia solo dallo spostamento della riga; sotto FORCE la coda tace e resta quello passato), e se la descrizione e'' vuota la prende dall''articolo (catalogo.articoli.descrizione). Un argomento: la colonna FK della riga verso la testata. La coda la legge script.fn_riga_posizione_in_coda sotto il lucchetto della testata. Montaggio sbagliato (evento, numero di argomenti, colonne mancanti): E_TRIGGER_ARGOMENTI_INVALIDI. Montato su vendite.preventivi_righe, ordini_righe, ddt_righe, fatture_righe, resi_righe.';
```

</div>

---
{% include-markdown "signature-core.md" %}
