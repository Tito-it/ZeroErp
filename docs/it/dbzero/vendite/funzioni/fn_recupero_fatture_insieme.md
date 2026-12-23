{% include-markdown "it/dbzero/vendite/manual/fn_recupero_fatture_insieme.md" %}
# ⚙️ Funzione `fn_recupero_fatture_insieme`

```sql
CREATE FUNCTION fn_recupero_fatture_insieme(p_registro_id bigint, p_anno smallint, p_serie character varying, p_numero_da bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_recupero_fatture_insieme(p_registro_id bigint, p_anno smallint, p_serie character varying, p_numero_da bigint)
 RETURNS TABLE(numero_da bigint, liberabile boolean, lotti_ids bigint[], fatture_ids bigint[], contatori jsonb, motivi jsonb, avvisi jsonb)
 LANGUAGE plpgsql
 STABLE ROWS 1
AS $function$
-- Scopo: per il contatore (registro, anno del secchio, serie) e il
--   numero chiesto, l'insieme COMPLETO che il recupero libererebbe,
--   a lotti interi su tutti i loro contatori, e se si puo'.
--   Non scrive niente e non prende lock.
DECLARE
    v_progressivo_id vendite.registri_fatturazione_progressivi.id%TYPE;
    v_last           vendite.registri_fatturazione_progressivi.last_numero%TYPE;
    v_seme           vendite.registri_fatturazione_progressivi.last_numero%TYPE;
    -- ⭐ Le soglie: per ogni contatore coinvolto, il numero da cui si
    --   libera. Due array paralleli, ordinati per contatore.
    v_soglia_ids     vendite.registri_fatturazione_progressivi.id%TYPE[];
    v_soglia_da      vendite.registri_fatturazione_progressivi.last_numero%TYPE[];
    v_nuove_ids      vendite.registri_fatturazione_progressivi.id%TYPE[];
    v_nuove_da       vendite.registri_fatturazione_progressivi.last_numero%TYPE[];
    -- Le fatture in coda ai contatori, i loro lotti, e tutte le
    -- fatture di quei lotti (numerate o no).
    v_coda           vendite.fatture.id%TYPE[];
    v_lotti          vendite.fatturazione_lotti.id%TYPE[];
    v_tutte          vendite.fatture.id%TYPE[];
    v_numero_da      vendite.registri_fatturazione_progressivi.last_numero%TYPE;
    v_motivi         jsonb := '[]'::jsonb;
    v_contatori      jsonb;
    -- ⚠️ `bigint` esplicito: sono conteggi, e uno e' la differenza fra
    --   due numeri di sequenza.
    v_quante         bigint;
    v_mancanti       bigint;
BEGIN
    IF p_numero_da IS NULL OR p_numero_da <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_recupero_fatture_insieme',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'detail',      'numero di partenza obbligatorio e maggiore di zero',
                'p_numero_da', p_numero_da),
            NULL::uuid,
            'vendite.fn_recupero_fatture_insieme',
            'il numero da cui partire, obbligatorio e maggiore di zero');
    END IF;

    -- Il contatore e la sua fascia: i rifiuti sul contatore sono suoi.
    SELECT c.progressivo_id, c.last_numero, c.seme
      INTO v_progressivo_id, v_last, v_seme
      FROM vendite.fn_recupero_fatture_contatore(p_registro_id, p_anno, p_serie) c;

    -- ── Il numero chiesto fuori dalla fascia: non c'e' un insieme ──
    IF p_numero_da <= v_seme OR p_numero_da > v_last THEN
        RETURN QUERY
        SELECT p_numero_da,
               false,
               ARRAY[]::bigint[],
               ARRAY[]::bigint[],
               '[]'::jsonb,
               jsonb_build_array(jsonb_build_object(
                   'codice',     'E_RECUPERO_NUMERO_FUORI_FASCIA',
                   'reason',     'NUMERO_FUORI_FASCIA',
                   'reason_key', 'vendite.fatture.recupero_reason.numero_fuori_fascia',
                   'dettaglio',  p_numero_da,
                   'valori',     jsonb_build_array(
                                     p_numero_da::text, v_seme::text, v_last::text))),
               '[]'::jsonb;
        RETURN;
    END IF;

    -- ── L'insieme: si allarga finche' non cambia piu' ─────────────
    v_soglia_ids := ARRAY[v_progressivo_id];
    v_soglia_da  := ARRAY[p_numero_da];

    LOOP
        -- La coda di ogni contatore coinvolto: dal suo numero di
        -- soglia all'ultimo consegnato.
        -- ⚠️ Per il contatore continuo (anno 0) l'anno della fattura
        --   non conta: sopra il seme i numeri sono solo suoi.
        SELECT COALESCE(array_agg(f.id), ARRAY[]::bigint[])
          INTO v_coda
          FROM unnest(v_soglia_ids, v_soglia_da) AS t(progressivo_id, numero_da)
          JOIN vendite.registri_fatturazione_progressivi rp ON rp.id = t.progressivo_id
          JOIN vendite.fatture f
            ON f.registro_id = rp.registro_id
           AND COALESCE(f.serie, '') = rp.serie
           AND f.numero >= t.numero_da
           AND f.numero <= rp.last_numero
           AND (rp.anno = 0 OR f.anno = rp.anno);

        SELECT COALESCE(array_agg(DISTINCT lf.lotto_id), ARRAY[]::bigint[])
          INTO v_lotti
          FROM vendite.fatturazione_lotti_fatture lf
         WHERE lf.fattura_id = ANY (v_coda);

        -- ⭐ Lotti interi: entrano TUTTE le fatture dei lotti toccati,
        --   anche quelle rimaste senza numero.
        SELECT COALESCE(array_agg(x.id), ARRAY[]::bigint[])
          INTO v_tutte
          FROM (SELECT unnest(v_coda) AS id
                UNION
                SELECT lf.fattura_id
                  FROM vendite.fatturazione_lotti_fatture lf
                 WHERE lf.lotto_id = ANY (v_lotti)) x;

        -- Le soglie nuove: quelle di prima, abbassate dal numero di
        -- ogni fattura numerata entrata nell'insieme, nel SUO contatore.
        -- ⭐ Il contatore di una fattura si trova dal numero: e' quello,
        --   d'anno o continuo, nella cui fascia il numero cade.
        SELECT array_agg(y.progressivo_id ORDER BY y.progressivo_id),
               array_agg(y.numero_da      ORDER BY y.progressivo_id)
          INTO v_nuove_ids, v_nuove_da
          FROM (SELECT z.progressivo_id, min(z.numero_da) AS numero_da
                  FROM (SELECT t.progressivo_id, t.numero_da
                          FROM unnest(v_soglia_ids, v_soglia_da) AS t(progressivo_id, numero_da)
                        UNION ALL
                        SELECT rp.id, f.numero
                          FROM vendite.fatture f
                          JOIN vendite.registri_fatturazione_progressivi rp
                            ON rp.registro_id = f.registro_id
                           AND rp.serie       = COALESCE(f.serie, '')
                           AND rp.anno IN (0, f.anno)
                           AND f.numero <= rp.last_numero
                           AND f.numero >  vendite.fn_seme_secchio_progressivo(
                                               rp.registro_id, rp.anno, rp.serie)
                         WHERE f.id = ANY (v_tutte)
                           AND f.numero IS NOT NULL) z
                 GROUP BY z.progressivo_id) y;

        EXIT WHEN v_nuove_ids = v_soglia_ids AND v_nuove_da = v_soglia_da;

        v_soglia_ids := v_nuove_ids;
        v_soglia_da  := v_nuove_da;
    END LOOP;

    -- Il numero da cui si parte davvero nel contatore chiesto.
    SELECT t.numero_da
      INTO v_numero_da
      FROM unnest(v_soglia_ids, v_soglia_da) AS t(progressivo_id, numero_da)
     WHERE t.progressivo_id = v_progressivo_id;

    -- ── MOTIVO — una fattura trascinata sta SOTTO IL SEME ─────────
    -- Numerata, dentro un lotto che si libera, ma il suo numero non
    -- cade nella fascia di nessun contatore: liberarla lascerebbe
    -- un buco, o ridarebbe un numero gia' dato da un altro contatore.
    SELECT count(*)
      INTO v_quante
      FROM vendite.fatture f
     WHERE f.id = ANY (v_tutte)
       AND f.numero IS NOT NULL
       AND f.id <> ALL (v_coda);

    IF v_quante > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_RECUPERO_FATTURA_SOTTO_IL_SEME',
            'reason',     'FATTURA_SOTTO_IL_SEME',
            'reason_key', 'vendite.fatture.recupero_reason.fattura_sotto_il_seme',
            'dettaglio',  v_quante,
            'valori',     jsonb_build_array(v_quante::text));
    END IF;

    -- ── MOTIVO — la sequenza non si legge PER INTERO ──────────────
    -- ⛔ Fra la soglia e l'ultimo numero consegnato ogni numero deve
    --   avere la sua fattura, e chi chiede deve vederla. Un numero
    --   che manca e' un buco, oppure una fattura fuori dal perimetro
    --   di chi chiede: in tutti e due i casi non si decide su cio'
    --   che non si vede.
    SELECT COALESCE(sum(rp.last_numero - t.numero_da + 1), 0)
           - cardinality(v_coda)
      INTO v_mancanti
      FROM unnest(v_soglia_ids, v_soglia_da) AS t(progressivo_id, numero_da)
      JOIN vendite.registri_fatturazione_progressivi rp ON rp.id = t.progressivo_id;

    IF v_mancanti <> 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_RECUPERO_SEQUENZA_NON_INTERA',
            'reason',     'SEQUENZA_NON_INTERA',
            'reason_key', 'vendite.fatture.recupero_reason.sequenza_non_intera',
            'dettaglio',  v_mancanti,
            'valori',     jsonb_build_array(v_mancanti::text));
    END IF;

    -- ── MOTIVO — una fattura numerata FUORI DA OGNI LOTTO ─────────
    -- Si liberano lotti: una fattura in coda che non ne ha uno non
    -- ha un lotto che la riporti in bozza.
    SELECT count(*)
      INTO v_quante
      FROM unnest(v_coda) AS c(id)
     WHERE NOT EXISTS (SELECT 1
                         FROM vendite.fatturazione_lotti_fatture lf
                        WHERE lf.fattura_id = c.id);

    IF v_quante > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_RECUPERO_FATTURA_SENZA_LOTTO',
            'reason',     'FATTURA_SENZA_LOTTO',
            'reason_key', 'vendite.fatture.recupero_reason.fattura_senza_lotto',
            'dettaglio',  v_quante,
            'valori',     jsonb_build_array(v_quante::text));
    END IF;

    -- ── I motivi del GRUPPO: sede unica ───────────────────────────
    v_motivi := v_motivi || script.fn_check_fatture_recuperabili(v_tutte);

    -- ── I contatori: dove sono, e dove scenderebbero ──────────────
    -- ⭐ La data nuova e' la piu' alta fra le fatture che RESTANO
    --   numerate nel contatore; nessuna, torna vuota.
    -- ⚠️ Letta sotto la RLS di chi chiede: il verbo la ricalcola da
    --   proprietario, sotto il lock.
    SELECT jsonb_agg(jsonb_build_object(
                         'progressivo_id',    rp.id,
                         'registro_id',       rp.registro_id,
                         'registro_codice',   r.codice,
                         'anno',              rp.anno,
                         'serie',             rp.serie,
                         'last_numero',       rp.last_numero,
                         'last_numero_nuovo', t.numero_da - 1,
                         'ultima_data',       rp.ultima_data,
                         'ultima_data_nuova', (
                             SELECT max(f.data)
                               FROM vendite.fatture f
                              WHERE f.registro_id = rp.registro_id
                                AND COALESCE(f.serie, '') = rp.serie
                                AND f.numero < t.numero_da
                                AND f.numero > vendite.fn_seme_secchio_progressivo(
                                                   rp.registro_id, rp.anno, rp.serie)
                                AND (rp.anno = 0 OR f.anno = rp.anno)))
                     ORDER BY r.codice, rp.anno, rp.serie, rp.id)
      INTO v_contatori
      FROM unnest(v_soglia_ids, v_soglia_da) AS t(progressivo_id, numero_da)
      JOIN vendite.registri_fatturazione_progressivi rp ON rp.id = t.progressivo_id
      JOIN vendite.registri_fatturazione r ON r.id = rp.registro_id;

    RETURN QUERY
    SELECT v_numero_da,
           v_motivi = '[]'::jsonb,
           -- ordinati: due chiamate sullo stesso insieme danno la stessa risposta
           ARRAY(SELECT u.id FROM unnest(v_lotti) AS u(id) ORDER BY u.id)::bigint[],
           ARRAY(SELECT u.id FROM unnest(v_tutte) AS u(id) ORDER BY u.id)::bigint[],
           COALESCE(v_contatori, '[]'::jsonb),
           v_motivi,
           script.fn_check_fatture_recupero_avvisi(v_tutte);
END;
$function$

COMMENT ON FUNCTION vendite.fn_recupero_fatture_insieme(p_registro_id bigint, p_anno smallint, p_serie character varying, p_numero_da bigint)
IS 'La domanda della procedura di recupero per un punto di partenza: dato un contatore (registro, anno del secchio, serie) e un numero, l''insieme completo delle fatture che si libererebbero e se si puo''. Si libera una coda della sequenza e solo a lotti interi; un lotto numera su piu'' registri e serie, quindi l''insieme si allarga finche'' non cambia piu'': i lotti delle fatture in coda, tutte le fatture di quei lotti, e per ogni fattura numerata il suo contatore con tutto cio'' che li'' le sta sopra. Il contatore di una fattura numerata e'' quello, d''anno o continuo, nella cui fascia (sopra il seme, fino all''ultimo numero) il suo numero cade. Una riga: numero_da, il numero da cui si parte davvero nel contatore chiesto, che puo'' essere piu'' basso di quello chiesto perche'' e'' il primo del suo lotto; liberabile; lotti_ids; fatture_ids, tutte quelle dei lotti, numerate o no; contatori, un elemento per contatore coinvolto con {progressivo_id, registro_id, registro_codice, anno, serie, last_numero, last_numero_nuovo, ultima_data, ultima_data_nuova}; motivi, nella forma delle fn_check_*; avvisi, da script.fn_check_fatture_recupero_avvisi. Motivi suoi: E_RECUPERO_NUMERO_FUORI_FASCIA, il numero chiesto non e'' sopra il seme o supera l''ultimo consegnato (insieme vuoto); E_RECUPERO_FATTURA_SOTTO_IL_SEME, una fattura numerata di un lotto trascinato non cade nella fascia di nessun contatore; E_RECUPERO_SEQUENZA_NON_INTERA, fra un numero di soglia e l''ultimo consegnato manca una fattura o chi chiede non la vede; E_RECUPERO_FATTURA_SENZA_LOTTO, una fattura in coda non appartiene a nessun lotto. Seguono i motivi del gruppo, da script.fn_check_fatture_recuperabili. I rifiuti sul contatore sono di vendite.fn_recupero_fatture_contatore; un numero nullo o non positivo: E_VENDITE_CHIAMATA_NON_VALIDA. Non scrive e non prende lock: chi decide e scrive la richiama sotto il lock delle sequenze. STABLE, SECURITY INVOKER: legge sotto la RLS di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
