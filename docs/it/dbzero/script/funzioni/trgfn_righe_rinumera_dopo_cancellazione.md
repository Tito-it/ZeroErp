{% include-markdown "it/dbzero/script/manual/trgfn_righe_rinumera_dopo_cancellazione.md" %}
# ⚙️ Funzione `trgfn_righe_rinumera_dopo_cancellazione`

```sql
CREATE FUNCTION trgfn_righe_rinumera_dopo_cancellazione()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_righe_rinumera_dopo_cancellazione()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_testata_id bigint;     -- nudo: l'id della testata di cinque documenti diversi
    v_righe      bigint[];   -- nudo: id di righe di cinque tabelle diverse
    v_posizioni  integer[];  -- nudo: riga_nr di cinque tabelle diverse
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dopo una cancellazione, ogni riga che resta scala di
    --   quante righe tolte la precedevano nel suo documento.
    --   I buchi di prima restano; quelli della cancellazione
    --   si chiudono.
    --
    -- Montaggio: AFTER DELETE FOR EACH STATEMENT REFERENCING
    --   OLD TABLE AS righe_tolte, fase z10, con un argomento:
    --   la colonna FK della riga verso la testata.
    -- Scrive con script.fn_righe_posizioni_applica, un
    --   documento alla volta.
    -- =========================================================
    IF TG_OP <> 'DELETE' OR TG_WHEN <> 'AFTER' OR TG_LEVEL <> 'STATEMENT'
       OR TG_NARGS <> 1
       OR NOT EXISTS (SELECT 1
                        FROM pg_catalog.pg_attribute a
                       WHERE a.attrelid = TG_RELID
                         AND a.attname = TG_ARGV[0]
                         AND a.attnum > 0
                         AND NOT a.attisdropped) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'table',  TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'tgargs', to_jsonb(TG_ARGV)),
            NULL::uuid,
            TG_NAME || ': AFTER DELETE FOR EACH STATEMENT REFERENCING OLD TABLE AS righe_tolte, un argomento (la colonna FK verso la testata)');
    END IF;

    FOR v_testata_id, v_righe, v_posizioni IN EXECUTE format(
        $q$
        SELECT s.testata_id,
               array_agg(s.id    ORDER BY s.riga_nr),
               array_agg(s.nuovo ORDER BY s.riga_nr)
          FROM (SELECT r.id,
                       r.%1$I AS testata_id,
                       r.riga_nr,
                       (r.riga_nr - (SELECT count(*)
                                       FROM righe_tolte t
                                      WHERE t.%1$I = r.%1$I
                                        AND t.riga_nr < r.riga_nr))::integer AS nuovo
                  FROM %2$s r
                 WHERE r.%1$I IN (SELECT t.%1$I FROM righe_tolte t)) s
         WHERE s.nuovo <> s.riga_nr
         GROUP BY s.testata_id
         ORDER BY s.testata_id
        $q$,
        TG_ARGV[0], TG_RELID::regclass)
    LOOP
        PERFORM script.fn_righe_posizioni_applica(
            TG_RELID::regclass, v_testata_id, v_righe, v_posizioni);
    END LOOP;

    RETURN NULL;
END
$function$

COMMENT ON FUNCTION script.trgfn_righe_rinumera_dopo_cancellazione()
IS 'Building block AFTER DELETE FOR EACH STATEMENT (fase z10, REFERENCING OLD TABLE AS righe_tolte) sulle righe dei documenti di vendita che hanno la posizione: dopo una cancellazione ogni riga che resta scala di quante righe tolte la precedevano nel suo documento. I buchi di prima restano, quelli della cancellazione si chiudono. Scrive con script.fn_righe_posizioni_applica, un documento alla volta, sotto il lucchetto della testata. SECURITY DEFINER del proprietario, search_path fissato: la porta del guard della posizione chiede il proprietario, e la rinumerazione vede tutte le righe del documento. Non riceve nomi: la tabella è quella del trigger, la colonna FK verso la testata l''argomento del montaggio. Una cancellazione in cascata dalla testata non lascia righe da rinumerare; fuori dalla bozza il DELETE lo ferma prima il lucchetto delle righe. Solleva E_TRIGGER_ARGOMENTI_INVALIDI se il montaggio è sbagliato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
