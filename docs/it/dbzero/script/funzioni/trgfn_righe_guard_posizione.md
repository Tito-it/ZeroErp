{% include-markdown "it/dbzero/script/manual/trgfn_righe_guard_posizione.md" %}
# ⚙️ Funzione `trgfn_righe_guard_posizione`

```sql
CREATE FUNCTION trgfn_righe_guard_posizione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_righe_guard_posizione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_vecchia jsonb;  -- OLD in forma generica: la colonna FK la dice il montaggio
    v_porta   text;   -- nudo: '<oid tabella>:<id testata>', la chiave della porta
BEGIN
    -- =========================================================
    -- Scopo:
    --   riga_nr (la posizione della riga nel documento) si
    --   cambia solo dal database: dallo spostamento e dalla
    --   rinumerazione dopo una cancellazione, che passano da
    --   script.fn_righe_posizioni_applica.
    --
    -- Montaggio: BEFORE UPDATE OF riga_nr FOR EACH ROW, fase
    --   a05, con un argomento: la colonna FK della riga verso
    --   la testata.
    -- La porta: GUC zeroerp.righe_posizione uguale a
    --   '<oid tabella>:<id testata>' E chi scrive e' il
    --   proprietario della tabella.
    -- Solleva E_RIGA_POSIZIONE_SOLO_DAL_DATABASE.
    -- =========================================================
    v_vecchia := to_jsonb(OLD);

    IF TG_OP <> 'UPDATE' OR TG_WHEN <> 'BEFORE' OR TG_LEVEL <> 'ROW'
       OR TG_NARGS <> 1
       OR NOT jsonb_exists(v_vecchia, TG_ARGV[0])
       OR NOT jsonb_exists(v_vecchia, 'riga_nr') THEN
        PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'table',  TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'tgargs', to_jsonb(TG_ARGV)),
            NULL::uuid,
            TG_NAME || ': BEFORE UPDATE OF riga_nr FOR EACH ROW, un argomento (la colonna FK verso la testata), su una tabella con riga_nr');
    END IF;

    -- Lo stesso numero (un salvataggio della riga intera) passa.
    IF (to_jsonb(NEW) -> 'riga_nr') IS NOT DISTINCT FROM (v_vecchia -> 'riga_nr') THEN
        RETURN NEW;
    END IF;

    v_porta := TG_RELID::text || ':' || (v_vecchia ->> TG_ARGV[0]);

    IF current_setting('zeroerp.righe_posizione', true) = v_porta
       AND script.fn_is_proprietario_tabella(TG_RELID) THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'database', TG_NAME::text, 'E_RIGA_POSIZIONE_SOLO_DAL_DATABASE',
        jsonb_build_object(
            'table',      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
            'id',         v_vecchia ->> 'id',
            'testata_id', v_vecchia ->> TG_ARGV[0],
            'old_value',  v_vecchia -> 'riga_nr',
            'new_value',  to_jsonb(NEW) -> 'riga_nr'),
        NULL::uuid,
        v_vecchia ->> 'riga_nr');
    RETURN NEW;  -- non raggiunto: il log solleva
END
$function$

COMMENT ON FUNCTION script.trgfn_righe_guard_posizione()
IS 'Guard BEFORE UPDATE OF riga_nr (fase a05) sulle righe dei documenti di vendita che hanno la posizione: riga_nr, la posizione della riga nel documento, si cambia solo dal database, cioè dallo scambio con la vicina (vendite.fn_documento_riga_scambia) e dalla rinumerazione dopo una cancellazione (script.trgfn_righe_rinumera_dopo_cancellazione), che passano da script.fn_righe_posizioni_applica. La porta: la GUC zeroerp.righe_posizione uguale a ''<oid tabella>:<id testata>'' e chi scrive è il proprietario della tabella. Un UPDATE che riscrive lo stesso numero passa. Argomento: la colonna FK della riga verso la testata. Solleva E_RIGA_POSIZIONE_SOLO_DAL_DATABASE (TECNICO), ed E_TRIGGER_ARGOMENTI_INVALIDI se il montaggio è sbagliato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
