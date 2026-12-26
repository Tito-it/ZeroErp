{% include-markdown "it/dbzero/vendite/manual/fn_snapshot_fattura_lotto.md" %}
# ⚙️ Funzione `fn_snapshot_fattura_lotto`

```sql
CREATE FUNCTION fn_snapshot_fattura_lotto(p_lotto_id bigint, p_batch_size integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_snapshot_fattura_lotto(p_lotto_id bigint, p_batch_size integer DEFAULT 1000)
 RETURNS TABLE(fatture_count integer, inserted_rows integer, updated_rows integer, intestazioni_scritte integer, skipped_rows integer, failed_rows integer)
 LANGUAGE plpgsql
AS $function$
-- Scopo: scrivere lo snapshot della fattura — indirizzi E
--        intestazione fiscale — su tutte le fatture lavorabili di
--        un lotto, senza che una fattura definitiva o una fattura
--        difettosa fermino le altre.
-- Uso:   task snapshot_indirizzi_lotto dello step DRAFT.
DECLARE
    v_ids           BIGINT[];
    v_slice         BIGINT[];
    v_fattura_id    vendite.fatture.id%TYPE;
    v_start         INTEGER := 1;
    v_end           INTEGER := 0;
    v_max           INTEGER := 0;
    v_batch_size    INTEGER := 1000;
    v_fatture_count INTEGER := 0;
    v_inserted      INTEGER := 0;
    v_updated       INTEGER := 0;
    v_intestazioni  INTEGER := 0;
    v_skipped       INTEGER := 0;
    v_failed        INTEGER := 0;
    v_tmp_ins       INTEGER;
    v_tmp_upd       INTEGER;
    v_tmp_int       BOOLEAN;
    v_err_msg       TEXT;
    v_err_state     TEXT;
    -- ⭐ Il codice di dominio viaggia nel campo CONSTRAINT della
    --    diagnostica, ed E' un codice di config.codici_errore:
    --    ancorato li', che ne e' l'unica definizione di dominio.
    --    (I due vicini restano TEXT: il testo di un messaggio e
    --    uno sqlstate non sono valori di una colonna.)
    v_err_code      config.codici_errore.codice%TYPE;
BEGIN
    -- ===== Guard parametri =====
    IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_snapshot_fattura_lotto', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_lotto_id', 'valore', p_lotto_id),
            NULL::uuid, 'p_lotto_id obbligatorio e > 0');
    END IF;

    IF p_batch_size IS NULL OR p_batch_size <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_snapshot_fattura_lotto', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_batch_size', 'valore', p_batch_size),
            NULL::uuid, 'p_batch_size obbligatorio e > 0');
    END IF;

    v_batch_size := p_batch_size;

    -- ===== Chi si lavora e chi no, in una sola lettura =====
    -- ⭐ LA SOGLIA E' UN DATO, non una lista scritta qui (D33).
    --    Fino al 2026-08-30 questa funzione portava la propria copia di
    --    `NOT IN ('DRAFT','EMESSA')`. Erano OTTO copie della stessa frase,
    --    e `config.stati_doc_fiscale.congela_fiscale` era nata (I10) proprio
    --    per toglierle: era stata collegata a un solo lettore.
    -- ⚠️ Il comportamento NON cambia: verificato che sui sei stati esistenti
    --    colonna e lista dicono la stessa cosa. Cambia la SEDE, cioe' quante
    --    cose vanno toccate il giorno che il confine si sposta - da otto a una.
    -- ⚠️ E il trattamento dello STATO MANCANTE resta identico a prima: e' una
    --    decisione di questa funzione, non della soglia.
    -- Soglia identica al guard di congelamento, e ora: oltre EMESSA lo
    -- snapshot e' definitivo. Filtrare QUI e' diverso da provarci
    -- e riprendersi: non si tenta nemmeno la scrittura.
    SELECT array_agg(lf.fattura_id ORDER BY lf.fattura_id)
               FILTER (WHERE s.congela_fiscale IS FALSE),
           count(*)
               FILTER (WHERE COALESCE(s.congela_fiscale, true))
      INTO v_ids, v_skipped
      FROM vendite.fatturazione_lotti_fatture lf
      JOIN vendite.fatture f ON f.id = lf.fattura_id
      LEFT JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id
     WHERE lf.lotto_id = p_lotto_id;

    v_skipped := COALESCE(v_skipped, 0);

    IF v_ids IS NULL THEN
        IF v_skipped > 0 THEN
            PERFORM vendite.fn_log_pipeline_fase(
                p_lotto_id, NULL, 'Snapshot fattura', 'I',
                format('Nessuna fattura lavorabile: %s gia'' oltre EMESSA, snapshot definitivo.', v_skipped),
                jsonb_build_object('task', 'snapshot_indirizzi_lotto',
                                   'skipped', v_skipped));
        END IF;

        RETURN QUERY SELECT 0, 0, 0, 0, v_skipped, 0;
        RETURN;
    END IF;

    v_max := array_length(v_ids, 1);

    WHILE v_start <= v_max LOOP
        v_end   := LEAST(v_start + v_batch_size - 1, v_max);
        v_slice := v_ids[v_start:v_end];

        FOR i IN 1..array_length(v_slice, 1) LOOP
            v_fattura_id    := v_slice[i];
            v_fatture_count := v_fatture_count + 1;

            BEGIN
                -- Le due sorelle, nello stesso sotto-blocco: se
                -- una fallisce non resta niente di parziale.
                SELECT r.inserted_rows, r.updated_rows
                  INTO v_tmp_ins, v_tmp_upd
                  FROM vendite.fn_snapshot_indirizzi_fattura(v_fattura_id) r;

                SELECT r.scritta
                  INTO v_tmp_int
                  FROM vendite.fn_snapshot_intestazione_fattura(v_fattura_id) r;

                v_inserted := v_inserted + COALESCE(v_tmp_ins, 0);
                v_updated  := v_updated  + COALESCE(v_tmp_upd, 0);

                IF v_tmp_int IS TRUE THEN
                    v_intestazioni := v_intestazioni + 1;
                END IF;

                -- Ritiro della PROPRIA segnalazione precedente:
                -- il problema e' risolto, la bandiera si abbassa.
                -- ⚠️ Il filtro e' sul TASK e non sul nome della
                -- funzione: le funzioni si rinominano (e' appena
                -- successo), il task_code no. Mai le righe altrui.
                UPDATE vendite.fatture_log fl
                   SET disabilitato = TRUE
                 WHERE fl.fattura_id = v_fattura_id
                   AND fl.disabilitato IS FALSE
                   AND fl.status = 'C'
                   AND fl.meta->>'task' = 'snapshot_indirizzi_lotto';

            EXCEPTION WHEN raise_exception THEN
                -- Solo gli errori di dominio (P0001) finiscono
                -- qui: un guasto di sistema ha altro SQLSTATE e
                -- deve continuare a salire.
                GET STACKED DIAGNOSTICS
                    v_err_msg   = MESSAGE_TEXT,
                    v_err_state = RETURNED_SQLSTATE,
                    -- ⭐ Il codice registrato a catalogo: e'
                    --    l'unica cosa che dice QUALE errore e'
                    --    stato, visto che lo sqlstate di un
                    --    errore di dominio e' sempre P0001.
                    v_err_code  = CONSTRAINT_NAME;

                v_failed := v_failed + 1;

                INSERT INTO vendite.fatture_log (
                            fattura_id, data_ora, messaggio,
                            status, disabilitato, meta)
                VALUES (v_fattura_id, now(),
                        format('Snapshot fattura non riuscito: %s', v_err_msg),
                        'C', FALSE,
                        jsonb_strip_nulls(jsonb_build_object(
                            'task',       'snapshot_indirizzi_lotto',
                            'lotto_id',   p_lotto_id,
                            'sqlstate',   v_err_state,
                            -- ⚠️ strip_nulls: una chiave presente e
                            --    vuota si legge peggio di una assente
                            --    (in lista, «non lo so» e «non c'e'»
                            --    diventano la stessa cella bianca).
                            'error_code', v_err_code,
                            'source',     'fn_snapshot_fattura_lotto')));
            END;
        END LOOP;

        v_start := v_end + 1;
    END LOOP;

    -- ===== Il cliente ha una fattura da risolvere? =====
    -- La bozza nasce lo stesso, e si segnala: la numerazione si fermera'
    -- (E_FATTURA_CLIENTE_DA_RISOLVERE). Prima si ritirano le segnalazioni di
    -- un giro precedente, che possono non valere piu'.
    UPDATE vendite.fatture_log fl
       SET disabilitato = TRUE
     WHERE fl.fattura_id = ANY (v_ids)
       AND fl.disabilitato IS FALSE
       AND fl.meta ->> 'error_code' = 'W_FATTURA_CLIENTE_DA_RISOLVERE';

    INSERT INTO vendite.fatture_log (fattura_id, data_ora, messaggio, status, disabilitato, meta)
    SELECT f.id, now(),
           format('Il cliente ha fatture da risolvere: %s. Questa fattura non si potra'' numerare finche'' non sono a posto.',
                  string_agg(d.numero || ' (' || d.motivo || ')', ', ' ORDER BY d.numero, d.fattura_id)),
           'W', FALSE,
           jsonb_build_object(
               'task',       'snapshot_indirizzi_lotto',
               'lotto_id',   p_lotto_id,
               'error_code', 'W_FATTURA_CLIENTE_DA_RISOLVERE',
               'bersagli',   jsonb_agg(jsonb_build_object('id', d.fattura_id::text, 'type', 'FATTURA')
                                       ORDER BY d.numero, d.fattura_id),
               'source',     'fn_snapshot_fattura_lotto')
      FROM vendite.fatture f
     CROSS JOIN LATERAL vendite.fn_fatture_cliente_da_risolvere(f.id) AS d
     WHERE f.id = ANY (v_ids)
       AND f.numero IS NULL
     GROUP BY f.id;

    -- ===== Una nota sola, a fine giro, per i documenti chiusi =====
    IF v_skipped > 0 THEN
        PERFORM vendite.fn_log_pipeline_fase(
            p_lotto_id, NULL, 'Snapshot fattura', 'I',
            format('%s fatture non toccate perche'' oltre EMESSA: snapshot gia'' definitivo.', v_skipped),
            jsonb_build_object('task', 'snapshot_indirizzi_lotto',
                               'skipped', v_skipped,
                               'lavorate', v_fatture_count));
    END IF;

    RETURN QUERY SELECT v_fatture_count, v_inserted, v_updated,
                        v_intestazioni, v_skipped, v_failed;
END;
$function$

COMMENT ON FUNCTION vendite.fn_snapshot_fattura_lotto(p_lotto_id bigint, p_batch_size integer)
IS 'Snapshot delle fatture di un lotto, task snapshot_indirizzi_lotto dello step DRAFT: indirizzi (vendite.fn_snapshot_indirizzi_fattura) e intestazione (vendite.fn_snapshot_intestazione_fattura), nello stesso giro. Le fatture oltre la soglia config.stati_doc_fiscale.congela_fiscale si saltano, con una nota di lotto. Il fallimento di una fattura non ferma le altre: le sue due scritture si annullano insieme, l''errore di dominio va in vendite.fatture_log come critico, col codice di catalogo in meta.error_code, e al giro riuscito la segnalazione si ritira (per task, mai quelle altrui). Un guasto di sistema invece sale. Alla fine, sulle fatture senza numero, l''avviso W_FATTURA_CLIENTE_DA_RISOLVERE se il cliente ha una fattura scartata dallo SDI o in correzione (vendite.fn_fatture_cliente_da_risolvere): la bozza nasce, ma non si potra'' numerare; l''avviso si riscrive a ogni giro, e vendite.fn_assign_numero_fattura lo ritira quando da'' il numero. Ritorna sei conteggi: fatture lavorate, righe di indirizzo inserite e aggiornate, intestazioni scritte, fatture saltate, fatture fallite. Lotto o misura del giro assenti o non positivi: E_PARAMETRO_INVALIDO.';
```

</div>

---
{% include-markdown "signature-core.md" %}
