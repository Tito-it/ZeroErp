{% include-markdown "it/dbzero/script/manual/trgfn_seed_primo_impianto.md" %}
# ⚙️ Funzione `trgfn_seed_primo_impianto`

```sql
CREATE FUNCTION trgfn_seed_primo_impianto()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_seed_primo_impianto()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
    v_arg       record;   -- riga di dbops.fn_seed_primo_impianto_argomenti
    -- boolean nudo: la risposta di dbops.fn_sessione_del_migratore
    v_software  boolean;
    v_seed_id   dbops.seed_righe.id%TYPE;
    v_pers      dbops.seed_righe.personalizzata_il%TYPE;
    v_riga_id   dbops.seed_righe.riga_id%TYPE;
    v_scartati  dbops.seed_righe.scartati%TYPE;
    v_inst      dbops.automazione_seed_primo_impianto.colonne_installazione%TYPE;
    v_sw        dbops.automazione_seed_primo_impianto.colonne_software%TYPE;
    -- jsonb nudi: la riga intera, vecchia e nuova, e la toppa che
    -- rimette le colonne; non il riflesso di una colonna
    v_old       jsonb;
    v_new       jsonb;
    v_patch     jsonb;
    -- text[] nudi: le colonne cambiate in questa scrittura, un
    -- sottoinsieme degli elenchi calcolato qui
    v_cambiate_inst text[];
    v_cambiate_sw   text[];
    -- text[] nudo: le colonne fuori dal confronto, dal BB
    v_fuori         text[];
    -- forma COLONNA: le colonne derivate, dal quarto argomento validato
    v_derivate  dbops.automazione_seed_primo_impianto.colonne_derivate%TYPE;
    -- forma FIGLIA: il padre e l'id del padre letti dagli argomenti
    -- validati (regclass e text nudi: un nome e un valore, non un riflesso)
    v_padre     regclass;
    v_padre_id  dbops.seed_righe.riga_id%TYPE;
BEGIN
    SELECT * INTO v_arg FROM dbops.fn_seed_primo_impianto_argomenti(TG_ARGV);

    IF NOT v_arg.valido OR TG_LEVEL <> 'ROW' OR TG_WHEN <> 'BEFORE' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'table',     TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'tgargs',    to_jsonb(TG_ARGV),
                'dettaglio', COALESCE(v_arg.dettaglio, 'atteso BEFORE … FOR EACH ROW')),
            NULL::uuid,
            format('%s: %s', TG_NAME, COALESCE(v_arg.dettaglio, 'atteso BEFORE … FOR EACH ROW')));
    END IF;

    v_software := dbops.fn_sessione_del_migratore();

    -- ── FIGLIA: la composizione segue il suo padre ──────────
    -- L'installazione la scrive sempre (e personalizza il padre se il padre
    -- se ne accorge). Il software la scrive solo sotto un padre che e' una
    -- riga di seed intatta; il DELETE del software passa (una colonna che il
    -- software ritira esce dalle composizioni).
    IF v_arg.forma = 'FIGLIA' THEN
        IF NOT v_software THEN
            IF TG_OP = 'DELETE' THEN
                RETURN OLD;
            END IF;
            RETURN NEW;
        END IF;
        IF TG_OP = 'DELETE' THEN
            RETURN OLD;
        END IF;

        v_padre    := to_regclass(TG_ARGV[2]);
        v_padre_id := to_jsonb(NEW) ->> TG_ARGV[1];
        IF v_padre IS NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'database', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
                jsonb_build_object(
                    'table',     TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                    'tgargs',    to_jsonb(TG_ARGV),
                    'dettaglio', format('il padre %s non esiste', TG_ARGV[2])),
                NULL::uuid,
                format('%s: il padre %s non esiste', TG_NAME, TG_ARGV[2]));
        END IF;

        SELECT s.seed_riga_id, s.personalizzata_il
          INTO v_seed_id, v_pers
          FROM dbops.fn_seed_riga(v_padre, v_padre_id) s;

        IF v_seed_id IS NOT NULL AND v_pers IS NULL THEN
            RETURN NEW;
        END IF;

        RAISE WARNING '%.%: il padre % id % non e'' una riga di seed intatta, la riga della composizione non si scrive',
            TG_TABLE_SCHEMA, TG_TABLE_NAME, TG_ARGV[2], v_padre_id;
        IF TG_OP = 'UPDATE' THEN
            RETURN OLD;   -- l'UPDATE del mirror trova la riga: niente INSERT dopo
        END IF;
        RETURN NULL;      -- l'INSERT di una riga che manca: nessuna riga, nessun conflitto
    END IF;

    -- ── INSERT ─────────────────────────────────────────────
    IF TG_OP = 'INSERT' THEN
        IF v_software THEN
            v_riga_id := to_jsonb(NEW) ->> 'id';
            IF v_riga_id IS NULL THEN
                PERFORM script.fn_log_and_raise_error(
                    'database', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
                    jsonb_build_object(
                        'table',     TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                        'dettaglio', 'la tabella non ha una colonna id valorizzata'),
                    NULL::uuid,
                    format('%s: la tabella %s.%s non ha una colonna id valorizzata',
                           TG_NAME, TG_TABLE_SCHEMA, TG_TABLE_NAME));
            END IF;

            INSERT INTO dbops.seed_righe (schema_name, table_name, riga_id, segnata_da)
            VALUES (TG_TABLE_SCHEMA, TG_TABLE_NAME, v_riga_id, 'INSERT')
            ON CONFLICT ON CONSTRAINT uq_seed_righe_tabella_riga DO NOTHING;
        END IF;
        RETURN NEW;
    END IF;

    -- ── UPDATE e DELETE: la riga e' nata dal seed? ─────────
    v_old     := to_jsonb(OLD);
    v_riga_id := v_old ->> 'id';

    -- La voce del registro dal building block che leggono anche le superfici
    -- dei campi spenti: la domanda «nata dal seed» ha una sede sola.
    SELECT s.seed_riga_id, s.personalizzata_il
      INTO v_seed_id, v_pers
      FROM dbops.fn_seed_riga(TG_RELID::regclass, v_riga_id) s;

    -- ── DELETE ─────────────────────────────────────────────
    IF TG_OP = 'DELETE' THEN
        IF v_seed_id IS NULL THEN
            RETURN OLD;   -- riga dell'installazione
        END IF;

        IF script.fn_porta_manutenzione_aperta(
               'zeroerp.allow_seed_primo_impianto_override', TG_RELID, TG_OP, v_riga_id) THEN
            DELETE FROM dbops.seed_righe WHERE id = v_seed_id;
            RETURN OLD;
        END IF;

        PERFORM script.fn_log_and_raise_error(
            TG_TABLE_SCHEMA::text, TG_NAME::text, 'E_SEED_RIGA_NON_CANCELLABILE',
            jsonb_build_object(
                'table', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'id',    v_riga_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
        RETURN OLD;
    END IF;

    -- ── UPDATE: quali colonne sono cambiate ────────────────
    v_new := to_jsonb(NEW);
    -- Fuori dal confronto le tecniche e le generate (vuote in NEW, in
    -- un BEFORE): script.fn_colonne_fuori_confronto, in tutte e due le forme.
    v_fuori := script.fn_colonne_fuori_confronto(TG_RELID);

    IF v_arg.forma = 'COLONNA' THEN
        v_inst := v_arg.colonne_installazione;
        v_sw   := v_arg.colonne_software;
    ELSE
        -- Per riga: dell'installazione tutte le colonne non libere.
        SELECT COALESCE(array_agg(a.attname::text ORDER BY a.attnum), ARRAY[]::text[])
          INTO v_inst
          FROM pg_catalog.pg_attribute a
         WHERE a.attrelid = TG_RELID
           AND a.attnum > 0
           AND NOT a.attisdropped
           AND NOT (a.attname::text = ANY (v_arg.colonne_libere));
        v_sw := ARRAY[]::text[];
    END IF;

    SELECT COALESCE(array_agg(k ORDER BY k), ARRAY[]::text[])
      INTO v_cambiate_inst
      FROM unnest(v_inst) AS k
     WHERE k <> ALL (v_fuori)
       AND (v_new -> k) IS DISTINCT FROM (v_old -> k);

    SELECT COALESCE(array_agg(k ORDER BY k), ARRAY[]::text[])
      INTO v_cambiate_sw
      FROM unnest(v_sw) AS k
     WHERE k <> ALL (v_fuori)
       AND (v_new -> k) IS DISTINCT FROM (v_old -> k);

    -- ── UPDATE dell'installazione ──────────────────────────
    IF NOT v_software THEN
        IF v_seed_id IS NULL THEN
            RETURN NEW;   -- riga dell'installazione
        END IF;

        IF cardinality(v_cambiate_sw) > 0 THEN
            PERFORM script.fn_log_and_raise_error(
                TG_TABLE_SCHEMA::text, TG_NAME::text, 'E_SEED_COLONNA_DEL_SOFTWARE',
                jsonb_build_object(
                    'campo', v_cambiate_sw[1],
                    'table', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                    'id',    v_riga_id,
                    'colonne', to_jsonb(v_cambiate_sw)),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;

        IF cardinality(v_cambiate_inst) > 0 AND v_pers IS NULL THEN
            UPDATE dbops.seed_righe
               SET personalizzata_il = now(),
                   personalizzata_da = script.fn_nome_utente_di_sessione()
             WHERE id = v_seed_id;
        END IF;
        RETURN NEW;
    END IF;

    -- ── UPDATE del software ────────────────────────────────
    IF v_seed_id IS NOT NULL AND v_riga_id IS DISTINCT FROM (v_new ->> 'id') THEN
        -- La chiave della riga cambia: il registro la segue.
        UPDATE dbops.seed_righe SET riga_id = v_new ->> 'id' WHERE id = v_seed_id;
    END IF;

    IF v_seed_id IS NOT NULL AND v_pers IS NULL AND v_arg.forma <> 'SOLO_INSERIMENTO' THEN
        RETURN NEW;   -- riga di seed intatta: segue il CSV
    END IF;

    -- Le colonne derivate le ha cambiate il database (un trigger della
    -- tabella figlia), non il CSV: non si riportano a OLD e non vanno
    -- negli scartati. Il quarto argomento l'ha validato la grammatica,
    -- e si legge con la sua stessa lettura (dbops.fn_seed_elenco_colonne).
    IF v_arg.forma = 'COLONNA' AND TG_NARGS = 4 THEN
        v_derivate := dbops.fn_seed_elenco_colonne(TG_ARGV[3]);
        v_cambiate_inst := ARRAY(SELECT k FROM unnest(v_cambiate_inst) AS k
                                  WHERE NOT (k = ANY (v_derivate))
                                  ORDER BY k);
    END IF;

    IF cardinality(v_cambiate_inst) = 0 THEN
        RETURN NEW;   -- niente dell'installazione da scartare
    END IF;

    IF script.fn_porta_manutenzione_aperta(
           'zeroerp.allow_seed_primo_impianto_override', TG_RELID, TG_OP, v_riga_id) THEN
        RETURN NEW;   -- bonifica voluta: la riga resta personalizzata (D6)
    END IF;

    SELECT jsonb_object_agg(k, v_old -> k), jsonb_object_agg(k, v_new -> k)
      INTO v_patch, v_scartati
      FROM unnest(v_cambiate_inst) AS k;

    NEW := jsonb_populate_record(NEW, v_patch);

    IF v_seed_id IS NOT NULL AND v_arg.forma = 'SOLO_INSERIMENTO' THEN
        -- Il salto atteso, ma non muto (Q22): chi scrive a mano con
        -- l'utente del migratore deve sapere che la scrittura non e'
        -- entrata. Nel registro non va niente: la riga non e'
        -- personalizzata, e' dell'installazione per costruzione.
        RAISE WARNING '%.% id %: riga in solo inserimento, e'' dell''installazione: non riscritte le colonne %',
            TG_TABLE_SCHEMA, TG_TABLE_NAME, v_riga_id, array_to_string(v_cambiate_inst, ', ');
        RETURN NEW;
    END IF;

    IF v_seed_id IS NOT NULL THEN
        UPDATE dbops.seed_righe
           SET scartati = v_scartati, scartati_il = now()
         WHERE id = v_seed_id;
        RAISE WARNING '%.% id %: riga personalizzata dall''installazione, non riscritte le colonne %',
            TG_TABLE_SCHEMA, TG_TABLE_NAME, v_riga_id, array_to_string(v_cambiate_inst, ', ');
    ELSE
        RAISE WARNING '%.% id %: riga creata dall''installazione, non riscritte le colonne %',
            TG_TABLE_SCHEMA, TG_TABLE_NAME, v_riga_id, array_to_string(v_cambiate_inst, ', ');
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_seed_primo_impianto()
IS 'Sulle tabelle del seed di primo impianto (dbops.automazione_seed_primo_impianto) il CSV crea la riga, e dopo che l''installazione l''ha modificata non la riscrive piu''. BEFORE INSERT OR UPDATE OR DELETE FOR EACH ROW, in fase a00 (scatta per primo), montato dal runner dbops.fn_run_automations_seed_primo_impianto; argomenti secondo dbops.fn_seed_primo_impianto_argomenti (forma RIGA, COLONNA, SOLO_INSERIMENTO o FIGLIA). Chi scrive: il software e'' la sessione del migratore (dbops.fn_sessione_del_migratore), tutto il resto e'' l''installazione. INSERT del software: la riga entra in dbops.seed_righe, nata dal seed. UPDATE del software: su una riga di seed intatta passa; su una riga personalizzata, su una riga dell''installazione o in SOLO_INSERIMENTO rimette da OLD le colonne dell''installazione e lascia passare quelle del software; su una riga personalizzata salva i valori scartati nel registro e alza un WARNING; nella forma COLONNA le colonne derivate (il quarto argomento, dbops.automazione_seed_primo_impianto.colonne_derivate) non si rimettono da OLD e non vanno negli scartati: le ha cambiate il database, da una tabella figlia; in SOLO_INSERIMENTO alza il WARNING e non scrive il registro. UPDATE dell''installazione su una riga di seed: una colonna del software cambiata e'' E_SEED_COLONNA_DEL_SOFTWARE (campo = la colonna); una colonna dell''installazione cambiata fa la riga personalizzata (meta, colonne d''audit e tx_id non contano). DELETE di una riga di seed: E_SEED_RIGA_NON_CANCELLABILE (la riga si spegne, attivo = false). La domanda «nata dal seed» la fa dbops.fn_seed_riga, la stessa che leggono le superfici dei campi spenti. Le righe dell''installazione si scrivono e si cancellano liberamente. Forma FIGLIA (una tabella di composizione senza colonna id): l''installazione scrive e cancella sempre; il software scrive una riga solo sotto un padre che e'' una riga di seed intatta (dbops.fn_seed_riga del padre), altrimenti alza un WARNING e restituisce OLD all''UPDATE e NULL all''INSERT di una riga che manca; il DELETE del software passa. Porta di manutenzione zeroerp.allow_seed_primo_impianto_override, solo per la sessione del migratore (script.fn_porta_manutenzione_aperta): lascia passare la bonifica e il DELETE forward-only, la riga resta personalizzata. Montaggio sbagliato: E_TRIGGER_ARGOMENTI_INVALIDI. Restituisce sempre la riga, mai NULL, salvo l''INSERT saltato della forma FIGLIA: il blocco UPDATE … IF not found THEN INSERT del mirror non va in chiave duplicata. SECURITY DEFINER, search_path pg_catalog: scrive il registro, che l''app legge soltanto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
