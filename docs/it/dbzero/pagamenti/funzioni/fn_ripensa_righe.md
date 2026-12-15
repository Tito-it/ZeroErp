{% include-markdown "it/dbzero/pagamenti/manual/fn_ripensa_righe.md" %}
# ⚙️ Funzione `fn_ripensa_righe`

```sql
CREATE FUNCTION fn_ripensa_righe(p_contabile_id bigint, p_ripensamenti jsonb, p_motivo text, p_data_contabile date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_ripensa_righe(p_contabile_id bigint, p_ripensamenti jsonb, p_motivo text, p_data_contabile date DEFAULT NULL::date)
 RETURNS TABLE(distinta_id bigint, distinta_codice character varying, righe_ripensate integer, righe_create integer, movimenti_creati integer, esito text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il VERBO del ripensamento. p_ripensamenti e' un array di
--   { "contabile_riga_id": <id>,
--     "destinazioni": [ { "tipo": "FATTURA", "importo": <n>,
--                         "fattura_id": <id>, "scadenza_id": <id|null>,
--                         "forzata": <bool>, "motivo_forzatura": <testo> },
--                       { "tipo": "DA_ATTRIBUIRE", "importo": <n>, "motivo": <testo> },
--                       { "tipo": "NON_NOSTRA", "importo": <n> } ] }
--   Le righe sono tutte della distinta p_contabile_id, registrata.
-- ⭐ Prima si controlla TUTTO, poi si scrive: la distinta nuova nasce
--    solo se ogni riga e ogni destinazione e' ammessa.
-- ⭐ Lo stato dello storno lo dice il catalogo: lo stato che alla
--    registrazione va nello stato dell'originale
--    (codice_interno_alla_registrazione). Una riga senza movimento
--    (la SCARTATA) non ha niente da stornare.
-- ⚠️ Il cliente della destinazione FATTURA e' quello della fattura
--    (vendite.fatture.billing_account_id), non si riceve. La fattura
--    fuori perimetro «non c'e'» (E_FATTURA_NON_TROVATA).
DECLARE
    v_utente          config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_codice_origine  pagamenti.vendite_contabili.codice%TYPE;
    v_centro_id       pagamenti.vendite_contabili.centro_riscossione_id%TYPE;
    v_ente_id         pagamenti.vendite_contabili.ente_incasso_id%TYPE;
    v_emittente_sr    pagamenti.vendite_contabili.emittente_soggetto_ruolo_id%TYPE;
    v_data_contabile  pagamenti.vendite_contabili.data_contabile%TYPE;
    v_stato_validata  pagamenti.vendite_contabili_stati.id%TYPE;
    v_stato_abbinata  pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_stato_sospesa   pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_stato_scartata  pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_stato_storno    pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_nuova_id        pagamenti.vendite_contabili.id%TYPE;
    v_nuova_codice    pagamenti.vendite_contabili.codice%TYPE;
    v_riga            pagamenti.vendite_contabili_righe%ROWTYPE;
    v_ha_movimento    pagamenti.vendite_contabili_righe_stati.ha_movimento%TYPE;
    v_stato_riga      pagamenti.vendite_contabili_righe_stati.codice_interno%TYPE;
    v_fattura_id      pagamenti.vendite_contabili_righe.fattura_id%TYPE;
    v_ba_id           pagamenti.vendite_contabili_righe.billing_account_id%TYPE;
    v_importo         pagamenti.vendite_contabili_righe.importo%TYPE;
    v_somma           pagamenti.vendite_contabili_righe.importo%TYPE;
    v_viste           pagamenti.vendite_contabili_righe.id%TYPE[] := '{}';
    -- NUDI di proposito: elementi del jsonb, conteggi e motivi.
    v_elem            jsonb;
    v_dest            jsonb;
    v_tipo            text;
    v_motivo_rifiuto  text;
    v_motivi          jsonb;
    v_quanti          integer;
    v_ripensate       integer := 0;
    v_create          integer := 0;
    v_movimenti       integer;
    v_esito           text;
BEGIN
    -- =========================================================
    -- 0) IL PERMESSO, e le GUC delle porte «GUC + proprietario»
    --    Ripensare scrive movimenti: la stessa azione di chi
    --    registra una distinta.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_ripensa_righe');
    PERFORM script.fn_guard_azione(v_utente, 'registra_distinta');

    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    -- =========================================================
    -- 1) GUARD DI PARAMETRO (TECNICO: li produce solo un
    --    chiamante rotto). Il motivo e' obbligatorio: e' la
    --    spiegazione del gesto, e resta sulla distinta nuova.
    -- =========================================================
    IF p_contabile_id IS NULL OR p_contabile_id <= 0
       OR p_ripensamenti IS NULL
       OR jsonb_typeof(p_ripensamenti) IS DISTINCT FROM 'array'
       OR jsonb_array_length(p_ripensamenti) = 0
       OR NULLIF(btrim(p_motivo), '') IS NULL
    THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_ripensa_righe',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'p_contabile_id', p_contabile_id,
                'p_ripensamenti', p_ripensamenti,
                'p_motivo',       p_motivo),
            NULL::uuid,
            'pagamenti.fn_ripensa_righe',
            'servono la distinta, un elenco non vuoto di righe da ripensare e il motivo');
    END IF;

    v_data_contabile := COALESCE(p_data_contabile, script.fn_data_operativa());

    -- =========================================================
    -- 2) LA DISTINTA DI PARTENZA: lucchetto e perimetro. Che sia
    --    registrata lo dice la check di ogni riga.
    -- =========================================================
    SELECT c.codice, c.centro_riscossione_id,
           c.ente_incasso_id, c.emittente_soggetto_ruolo_id
      INTO v_codice_origine, v_centro_id,
           v_ente_id, v_emittente_sr
      FROM pagamenti.vendite_contabili c
     WHERE c.id = p_contabile_id
       FOR UPDATE OF c;

    IF NOT FOUND
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              v_utente,
              script.fn_resolve_emittente_fiscale_id('contabile', p_contabile_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_ripensa_righe',
            'E_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_id', p_contabile_id),
            NULL::uuid,
            p_contabile_id::text);
    END IF;

    -- =========================================================
    -- 3) GLI STATI, letti per codice_interno. Mancante =
    --    configurazione rotta, e si dice.
    -- =========================================================
    SELECT s.id INTO v_stato_validata
      FROM pagamenti.vendite_contabili_stati s
     WHERE s.codice_interno = 'VALIDATA' AND s.attivo IS TRUE;
    SELECT s.id INTO v_stato_abbinata
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.codice_interno = 'ABBINATA' AND s.attivo IS TRUE;
    SELECT s.id INTO v_stato_sospesa
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.codice_interno = 'SOSPESA' AND s.attivo IS TRUE;
    SELECT s.id INTO v_stato_scartata
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.codice_interno = 'SCARTATA' AND s.attivo IS TRUE;

    IF num_nulls(v_stato_validata, v_stato_abbinata,
                 v_stato_sospesa, v_stato_scartata) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_ripensa_righe',
            'E_CONTABILE_STATO_NON_CONFIGURATO',
            jsonb_build_object('detail', 'VALIDATA, ABBINATA, SOSPESA o SCARTATA assente'),
            NULL::uuid,
            'VALIDATA / ABBINATA / SOSPESA / SCARTATA');
    END IF;

    -- =========================================================
    -- 4) PRIMA PASSATA: ogni riga e ogni destinazione si
    --    controllano, senza scrivere niente.
    -- =========================================================
    FOR v_elem IN SELECT e FROM jsonb_array_elements(p_ripensamenti) e
    LOOP
        IF jsonb_typeof(v_elem) IS DISTINCT FROM 'object'
           OR jsonb_typeof(v_elem -> 'contabile_riga_id') IS DISTINCT FROM 'number'
           OR jsonb_typeof(v_elem -> 'destinazioni') IS DISTINCT FROM 'array'
        THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_ripensa_righe',
                'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
                jsonb_build_object('elemento', v_elem),
                NULL::uuid,
                'pagamenti.fn_ripensa_righe',
                'ogni ripensamento porta contabile_riga_id e l''elenco delle destinazioni');
        END IF;

        v_motivo_rifiuto := NULL;
        v_riga := NULL;

        SELECT cr.* INTO v_riga
          FROM pagamenti.vendite_contabili_righe cr
         WHERE cr.id = (v_elem ->> 'contabile_riga_id')::bigint
           AND cr.contabile_id = p_contabile_id
           FOR UPDATE;

        -- I due motivi dell'ELENCO stanno qui: parlano della chiamata,
        -- non della riga. L'ordine e' il contratto: il primo vero vince.
        v_motivo_rifiuto := CASE
            WHEN v_riga.id IS NULL         THEN 'NON_DELLA_DISTINTA'
            WHEN v_riga.id = ANY (v_viste) THEN 'RIPETUTA'
        END;

        IF v_motivo_rifiuto IS NOT NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_ripensa_righe',
                'E_RIGA_CONTABILE_NON_RIPENSABILE',
                jsonb_build_object(
                    'contabile_id',      p_contabile_id,
                    'contabile_riga_id', (v_elem ->> 'contabile_riga_id')::bigint,
                    'reason',            v_motivo_rifiuto),
                NULL::uuid,
                v_elem ->> 'contabile_riga_id',
                CASE v_motivo_rifiuto
                    WHEN 'NON_DELLA_DISTINTA' THEN 'non e'' una riga di questa distinta'
                    ELSE 'compare due volte nell''elenco'
                END);
        END IF;

        -- I motivi della RIGA li dice la check, dopo il lucchetto: e'
        -- la stessa regola che la superficie mostra spenta
        -- (vw_vendite_contabili_righe_azioni, vw_incassi_da_risolvere).
        v_motivi := script.fn_check_riga_ripensabile(v_riga.id);
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'database', 'pagamenti.fn_ripensa_righe',
            v_motivi,
            NULL,
            NULL::uuid,
            jsonb_build_object(
                'contabile_id', p_contabile_id,
                'reason',       v_motivi -> 0 ->> 'reason'));

        v_viste := v_viste || v_riga.id;

        -- Le destinazioni: almeno una, ognuna col segno della riga,
        -- la somma uguale all'importo della riga.
        v_somma := 0;
        v_quanti := 0;
        FOR v_dest IN SELECT d FROM jsonb_array_elements(v_elem -> 'destinazioni') d
        LOOP
            v_tipo := v_dest ->> 'tipo';
            IF v_tipo IS NULL
               OR v_tipo NOT IN ('FATTURA', 'DA_ATTRIBUIRE', 'NON_NOSTRA')
               OR jsonb_typeof(v_dest -> 'importo') IS DISTINCT FROM 'number'
               OR (v_tipo = 'FATTURA'
                   AND (jsonb_typeof(v_dest -> 'fattura_id') IS DISTINCT FROM 'number'
                        -- Un motivo senza la forzatura spiega un gesto mai fatto.
                        OR (NULLIF(btrim(v_dest ->> 'motivo_forzatura'), '') IS NOT NULL
                            AND (v_dest ->> 'forzata')::boolean IS NOT TRUE)))
            THEN
                PERFORM script.fn_log_and_raise_error(
                    'database', 'pagamenti.fn_ripensa_righe',
                    'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
                    jsonb_build_object('destinazione', v_dest),
                    NULL::uuid,
                    'pagamenti.fn_ripensa_righe',
                    'una destinazione porta tipo (FATTURA, DA_ATTRIBUIRE, NON_NOSTRA) e importo, FATTURA anche fattura_id, e il motivo vuole la forzatura');
            END IF;

            v_importo := (v_dest ->> 'importo')::numeric;
            IF v_importo = 0 OR sign(v_importo) <> sign(v_riga.importo) THEN
                PERFORM script.fn_log_and_raise_error(
                    'database', 'pagamenti.fn_ripensa_righe',
                    'E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA',
                    jsonb_build_object(
                        'contabile_riga_id', v_riga.id,
                        'importo_riga',      v_riga.importo,
                        'importo_destinazione', v_importo,
                        'reason',            'SEGNO'),
                    NULL::uuid,
                    v_riga.id::text,
                    'ogni destinazione ha il segno della riga, e non vale zero');
            END IF;

            IF v_tipo = 'FATTURA' THEN
                v_fattura_id := (v_dest ->> 'fattura_id')::bigint;
                PERFORM pagamenti.fn_get_cliente_fattura_da_abbinare(
                    v_utente, v_fattura_id, 'pagamenti.fn_ripensa_righe');
            END IF;

            v_somma := v_somma + v_importo;
            v_quanti := v_quanti + 1;
        END LOOP;

        IF v_quanti = 0 OR v_somma <> v_riga.importo THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_ripensa_righe',
                'E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA',
                jsonb_build_object(
                    'contabile_riga_id',  v_riga.id,
                    'importo_riga',       v_riga.importo,
                    'somma_destinazioni', v_somma,
                    'destinazioni',       v_quanti,
                    'reason',             'SOMMA'),
                NULL::uuid,
                v_riga.id::text,
                format('la riga vale %s, le destinazioni %s',
                       to_char(v_riga.importo, 'FM999999990.00'),
                       to_char(v_somma, 'FM999999990.00')));
        END IF;
    END LOOP;

    -- =========================================================
    -- 4-bis) IN FILA sulle fatture delle destinazioni, tutte insieme e
    --    in ordine: il guard le riprende riga per riga, e due
    --    ripensamenti incrociati non si aspettano a vicenda.
    -- =========================================================
    PERFORM pagamenti.fn_prendi_lucchetti_fatture(ARRAY(
        SELECT (d.v ->> 'fattura_id')::bigint
          FROM jsonb_array_elements(p_ripensamenti) AS e(v)
         CROSS JOIN LATERAL jsonb_array_elements(e.v -> 'destinazioni') AS d(v)
         WHERE d.v ->> 'tipo' = 'FATTURA'));

    -- =========================================================
    -- 5) LA DISTINTA NUOVA: generata, validata, con centro,
    --    canale e azienda della partenza. Il codice lo da' il
    --    registro (trigger di nascita).
    -- =========================================================
    INSERT INTO pagamenti.vendite_contabili (
        centro_riscossione_id, ente_incasso_id, emittente_soggetto_ruolo_id,
        data_contabile, data_registrazione, stato_id, origine, meta)
    VALUES (
        v_centro_id, v_ente_id, v_emittente_sr,
        v_data_contabile, script.fn_data_operativa(), v_stato_validata, 'GENERATA',
        jsonb_build_object(
            'origine',          'RIPENSAMENTO',
            'ripensamento_di',  v_codice_origine,
            'motivo',           btrim(p_motivo)))
    RETURNING id, codice INTO v_nuova_id, v_nuova_codice;

    -- =========================================================
    -- 6) SECONDA PASSATA: prima gli storni di TUTTE le righe, poi le
    --    destinazioni. ⚠️ Riga per riga, lo scambio di due incassi
    --    si fermerebbe sulla capienza: la prima destinazione
    --    troverebbe la rata dell'altra ancora piena.
    -- =========================================================
    FOR v_elem IN SELECT e FROM jsonb_array_elements(p_ripensamenti) e
    LOOP
        SELECT cr.* INTO v_riga
          FROM pagamenti.vendite_contabili_righe cr
         WHERE cr.id = (v_elem ->> 'contabile_riga_id')::bigint;

        SELECT s.ha_movimento, s.codice_interno
          INTO v_ha_movimento, v_stato_riga
          FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.id = v_riga.stato_id;

        -- Lo STORNO, solo se la riga ha un movimento. Nasce nello
        -- stato che alla registrazione torna a quello dell'originale.
        IF v_ha_movimento IS TRUE THEN
            SELECT min(s.id), count(*)
              INTO v_stato_storno, v_quanti
              FROM pagamenti.vendite_contabili_righe_stati s
             WHERE s.codice_interno_alla_registrazione = v_stato_riga
               AND s.attivo IS TRUE;

            IF v_quanti <> 1 THEN
                PERFORM script.fn_log_and_raise_error(
                    'database', 'pagamenti.fn_ripensa_righe',
                    'E_CONTABILE_STATO_NON_CONFIGURATO',
                    jsonb_build_object('detail', 'stato dello storno non univoco',
                                       'stato_riga', v_stato_riga,
                                       'trovati', v_quanti),
                    NULL::uuid,
                    v_stato_riga);
            END IF;

            INSERT INTO pagamenti.vendite_contabili_righe (
                contabile_id, riferimento_ente, data_pagamento, data_valuta,
                data_operazione, importo, fattura_id, billing_account_id,
                scadenza_id, stato_id, motivo_sospeso, meta,
                ripensa_riga_id, ruolo_ripensamento)
            VALUES (
                v_nuova_id, v_riga.riferimento_ente, v_riga.data_pagamento,
                v_riga.data_valuta, v_riga.data_operazione, -v_riga.importo,
                v_riga.fattura_id, v_riga.billing_account_id, v_riga.scadenza_id,
                v_stato_storno,
                CASE WHEN v_riga.fattura_id IS NULL THEN btrim(p_motivo) END,
                jsonb_build_object('origine', 'RIPENSAMENTO'),
                v_riga.id, 'STORNO');
            v_create := v_create + 1;
        END IF;
    END LOOP;

    -- Le DESTINAZIONI, a spazio liberato.
    FOR v_elem IN SELECT e FROM jsonb_array_elements(p_ripensamenti) e
    LOOP
        SELECT cr.* INTO v_riga
          FROM pagamenti.vendite_contabili_righe cr
         WHERE cr.id = (v_elem ->> 'contabile_riga_id')::bigint;

        FOR v_dest IN SELECT d FROM jsonb_array_elements(v_elem -> 'destinazioni') d
        LOOP
            v_tipo := v_dest ->> 'tipo';
            v_fattura_id := NULL;
            v_ba_id := NULL;
            IF v_tipo = 'FATTURA' THEN
                v_fattura_id := (v_dest ->> 'fattura_id')::bigint;
                SELECT f.billing_account_id INTO v_ba_id
                  FROM vendite.fatture f
                 WHERE f.id = v_fattura_id;
            END IF;

            INSERT INTO pagamenti.vendite_contabili_righe (
                contabile_id, riferimento_ente, data_pagamento, data_valuta,
                data_operazione, importo, fattura_id, billing_account_id,
                scadenza_id, forzata, motivo_forzatura, stato_id,
                motivo_sospeso, meta, ripensa_riga_id, ruolo_ripensamento)
            VALUES (
                v_nuova_id, v_riga.riferimento_ente, v_riga.data_pagamento,
                v_riga.data_valuta, v_riga.data_operazione,
                (v_dest ->> 'importo')::numeric,
                v_fattura_id, v_ba_id,
                CASE WHEN v_tipo = 'FATTURA' THEN (v_dest ->> 'scadenza_id')::bigint END,
                CASE WHEN v_tipo = 'FATTURA'
                     THEN COALESCE((v_dest ->> 'forzata')::boolean, false)
                     ELSE false END,
                CASE WHEN v_tipo = 'FATTURA'
                     THEN NULLIF(btrim(v_dest ->> 'motivo_forzatura'), '') END,
                CASE v_tipo WHEN 'FATTURA'       THEN v_stato_abbinata
                            WHEN 'DA_ATTRIBUIRE' THEN v_stato_sospesa
                            ELSE v_stato_scartata END,
                CASE WHEN v_tipo = 'DA_ATTRIBUIRE'
                     THEN COALESCE(NULLIF(btrim(v_dest ->> 'motivo'), ''), btrim(p_motivo)) END,
                jsonb_build_object('origine', 'RIPENSAMENTO'),
                v_riga.id, 'DESTINAZIONE');
            v_create := v_create + 1;
        END LOOP;

        v_ripensate := v_ripensate + 1;
    END LOOP;

    -- =========================================================
    -- 7) LA REGISTRAZIONE della distinta nuova, col nucleo: la
    --    distinta esce CHIUSA. Nessuna dichiarazione: le righe le
    --    ha appena scritte questo verbo.
    -- =========================================================
    SELECT r.movimenti_creati, r.esito
      INTO v_movimenti, v_esito
      FROM pagamenti.fn_registra_distinta_interna(v_nuova_id) r;

    RETURN QUERY SELECT v_nuova_id, v_nuova_codice, v_ripensate, v_create,
                        v_movimenti, v_esito;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_ripensa_righe(p_contabile_id bigint, p_ripensamenti jsonb, p_motivo text, p_data_contabile date)
IS 'VERBO del ripensamento delle righe di una distinta contabile registrata: una riga registrata non si modifica, si ripensa. Prima riga script.fn_guard_azione(utente, registra_distinta), poi le GUC delle porte «GUC + proprietario» spente e il perimetro sulla distinta di partenza (fuori perimetro: E_CONTABILE_NON_TROVATA). p_ripensamenti e'' un array di {contabile_riga_id, destinazioni}; ogni destinazione e'' {tipo FATTURA, importo, fattura_id, scadenza_id, forzata, motivo_forzatura}, {tipo DA_ATTRIBUIRE, importo, motivo} o {tipo NON_NOSTRA, importo}. p_motivo e'' obbligatorio; p_data_contabile vale il giorno operativo se manca. Ogni riga dell''elenco e'' della distinta e compare una volta (altrimenti E_RIGA_CONTABILE_NON_RIPENSABILE, reason NON_DELLA_DISTINTA o RIPETUTA nel contesto); se la riga si ripensa lo dice script.fn_check_riga_ripensabile, chiamata dopo il lucchetto della riga, di cui il verbo solleva il primo motivo con script.fn_raise_primo_motivo_se_presente (E_RIGA_CONTABILE_NON_RIPENSABILE, reason nel contesto): e'' la stessa regola che mostrano spenta pagamenti.vw_vendite_contabili_righe_azioni e pagamenti.vw_incassi_da_risolvere. Le destinazioni sono una o piu'', ognuna col segno della riga e diversa da zero, e la somma e'' l''importo della riga (E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA); una destinazione malformata, o un motivo_forzatura senza forzata, e'' E_PAGAMENTI_CHIAMATA_NON_VALIDA; la fattura di una destinazione deve esserci ed essere nel perimetro (pagamenti.fn_get_cliente_fattura_da_abbinare, E_FATTURA_NON_TROVATA), il cliente e'' quello della fattura. Tutto si controlla prima di scrivere, e prima di scrivere si prendono i lucchetti delle fatture di destinazione (pagamenti.fn_prendi_lucchetti_fatture). Poi, in una transazione: una distinta GENERATA in VALIDATA, con centro, canale e azienda della partenza; per ogni riga con un movimento lo STORNO (stessi fatti, importo opposto, nello stato che alla registrazione torna allo stato dell''originale: ABBINATA o SOSPESA); per ogni destinazione una riga nuova (ABBINATA sulla fattura, SOSPESA col motivo, SCARTATA); le righe nuove portano ripensa_riga_id e ruolo_ripensamento (STORNO, DESTINAZIONE). Infine la registrazione col nucleo pagamenti.fn_registra_distinta_interna: la distinta nuova esce CHIUSA. Ritorna distinta_id e distinta_codice della distinta nuova, righe_ripensate, righe_create, movimenti_creati, esito. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
