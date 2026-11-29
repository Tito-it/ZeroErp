# ⚙️ Funzione `trgfn_legame_ruolo_conto_guard_non_ritirato`

```sql
CREATE FUNCTION trgfn_legame_ruolo_conto_guard_non_ritirato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_legame_ruolo_conto_guard_non_ritirato()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- la colonna della figlia che nomina il legame: la dice il montaggio
    v_fk_col       text;   -- un nome di colonna, non il riflesso di una colonna
    v_nuova        jsonb;  -- la riga NEW intera, letta per nome di colonna
    v_legame_id    anagrafiche.soggetti_ruoli_conti_bancari.id%TYPE;
    v_conto_id     anagrafiche.conti_bancari.id%TYPE;
    v_obsoleto_dal anagrafiche.conti_bancari.obsoleto_dal%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: una riga nuova che poggia su un legame del ruolo
    --   (mandato SEPA, canale d'incasso), o una riga che cambia
    --   legame, non nasce se il conto del legame e' ritirato
    --   alla data operativa (script.fn_e_obsoleto).
    --   Argomento (TG_ARGV[0]): la colonna della figlia che
    --   nomina anagrafiche.soggetti_ruoli_conti_bancari(id).
    -- =========================================================
    v_nuova := to_jsonb(NEW);
    v_fk_col := CASE WHEN TG_NARGS = 1 THEN TG_ARGV[0] END;

    IF v_fk_col IS NULL OR NOT jsonb_exists(v_nuova, v_fk_col) THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'trigger', TG_NAME,
                'table',   TG_TABLE_SCHEMA||'.'||TG_TABLE_NAME,
                'tg_argv', to_jsonb(TG_ARGV)
            ),
            NULL::uuid,
            format('%s su %s.%s: %s', TG_NAME, TG_TABLE_SCHEMA, TG_TABLE_NAME,
                   CASE WHEN v_fk_col IS NULL
                        THEN 'serve un argomento, la colonna del legame'
                        ELSE format('la tabella non ha la colonna %s', v_fk_col) END)
        );
    END IF;

    -- il testo si converte nel tipo della variabile, ancorata all'id del legame
    v_legame_id := v_nuova->>v_fk_col;
    IF v_legame_id IS NULL THEN
        RETURN NEW;
    END IF;

    -- Su UPDATE conta solo il cambio di legame: le righe esistenti
    -- avanzano (stato, date) anche sul conto ritirato.
    IF TG_OP = 'UPDATE'
       AND (to_jsonb(OLD)->>v_fk_col) IS NOT DISTINCT FROM (v_nuova->>v_fk_col) THEN
        RETURN NEW;
    END IF;

    SELECT c.id, c.obsoleto_dal
      INTO v_conto_id, v_obsoleto_dal
      FROM anagrafiche.soggetti_ruoli_conti_bancari l
      JOIN anagrafiche.conti_bancari c ON c.id = l.conto_bancario_id
     WHERE l.id = v_legame_id;

    -- legame assente: lo rifiuta la FK, col suo messaggio
    IF v_conto_id IS NOT NULL AND script.fn_e_obsoleto(v_obsoleto_dal) THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
            jsonb_build_object(
                'parent_table', 'anagrafiche.conti_bancari',
                'ref_col',      'id',
                'ref_val',      v_conto_id,
                'obsoleto_dal', v_obsoleto_dal,
                'legame_id',    v_legame_id,
                'campo',        v_fk_col
            ) || jsonb_strip_nulls(jsonb_build_object(
                'bersaglio', script.fn_bersaglio_di_riga('anagrafiche', 'conti_bancari',
                                                         'id', v_conto_id::text))),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]
        );
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_legame_ruolo_conto_guard_non_ritirato()
IS 'Guard OBSOLETO a due passi, per le righe che poggiano su un legame del ruolo (anagrafiche.soggetti_ruoli_conti_bancari): la riga nuova, o quella che cambia legame, non nasce se il conto del legame e'' ritirato alla data operativa (anagrafiche.conti_bancari.obsoleto_dal, script.fn_e_obsoleto). Solleva E_CATALOGO_OBSOLETO_NUOVA_ISTANZA, come il guard generico dbops.trgfn_child_requires_non_obsolete_parent sui legami, col campo sulla colonna del legame; un montaggio senza la colonna solleva E_TRIGGER_ARGOMENTI_INVALIDI. Argomento del trigger: la colonna della figlia che nomina il legame. Le righe esistenti si modificano anche sul conto ritirato. Montata su pagamenti.sepa_mandati e pagamenti.enti_incasso.';
```

</div>

---
{% include-markdown "signature-core.md" %}
