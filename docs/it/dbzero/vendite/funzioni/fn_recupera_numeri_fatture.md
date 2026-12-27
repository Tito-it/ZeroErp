{% include-markdown "it/dbzero/vendite/manual/fn_recupera_numeri_fatture.md" %}
# ⚙️ Funzione `fn_recupera_numeri_fatture`

```sql
CREATE FUNCTION fn_recupera_numeri_fatture(p_registro_id bigint, p_anno smallint, p_serie character varying, p_numero_da bigint, p_motivo text, p_fatture_attese bigint[], p_dichiarata_nessuna_copia boolean)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_recupera_numeri_fatture(p_registro_id bigint, p_anno smallint, p_serie character varying, p_numero_da bigint, p_motivo text, p_fatture_attese bigint[], p_dichiarata_nessuna_copia boolean DEFAULT false)
 RETURNS TABLE(recupero_id bigint, numero_da bigint, lotti_ids bigint[], fatture_ids bigint[], contatori jsonb, avvisi jsonb)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente         config.user_override_azioni.auth_user_id%TYPE;
    v_emittente      vendite.registri_fatturazione.emittente_soggetto_ruolo_id%TYPE;
    -- le due letture della domanda: la riga di vendite.fn_recupero_fatture_insieme
    v_prima          record;
    v_ins            record;
    -- conteggio: nessuna colonna dietro (il contatore di giro lo dichiara il FOR)
    v_fuori          integer;
    v_attese         bigint[];
    v_recupero_id    vendite.recuperi_numeri.id%TYPE;
    v_plafond        vendite.recuperi_numeri.plafond_movimenti%TYPE;
    v_lock_batch_ids uuid[];
    v_id             bigint;
    v_contatore      record;
    v_serie          vendite.registri_fatturazione_progressivi.serie%TYPE;
    -- L'avviso PDF_USCITO dell'insieme: un elemento di `avvisi`, o NULL.
    v_pdf_uscito     jsonb;
BEGIN
    -- =========================================================
    -- Scopo: la procedura di recupero dei numeri di fattura.
    -- Ordine: utente, GUC spente, parametri, permesso, registro
    --   nel perimetro, domanda, lucchetti, domanda di nuovo,
    --   lavoro.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione('vendite.fn_recupera_numeri_fatture');

    -- Le GUC che dentro un verbo DEFINER aprirebbero una porta si
    -- spengono all'ingresso: l'app puo' averle accese prima della
    -- chiamata. Le riaccende solo questo verbo, e i suoi nuclei.
    PERFORM set_config('zeroerp.recupero_numeri_fatture', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);

    -- Registro, anno, serie e numero li giudica la domanda. Qui i
    -- due argomenti che sono solo del verbo.
    IF p_motivo IS NULL OR btrim(p_motivo) = '' THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_recupera_numeri_fatture',
            'E_RECUPERO_MOTIVO_OBBLIGATORIO',
            jsonb_build_object('campo', 'motivo'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT COALESCE(array_agg(x.id ORDER BY x.id), ARRAY[]::bigint[])
      INTO v_attese
      FROM (SELECT DISTINCT u.id
              FROM unnest(p_fatture_attese) AS u(id)
             WHERE u.id IS NOT NULL) x;

    IF cardinality(v_attese) = 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_recupera_numeri_fatture',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'elenco delle fatture attese vuoto'),
            NULL::uuid,
            'vendite.fn_recupera_numeri_fatture',
            'l''elenco delle fatture che la domanda ha mostrato, obbligatorio e non vuoto');
    END IF;

    -- Il permesso: un'azione sua, chiesta dal verbo (S-8). La riga
    -- della matrice non basta: il lotto fermo a meta' passa da una
    -- riga che porta un'altra azione.
    PERFORM script.fn_guard_azione(v_utente, 'recupera_numeri_fatture');

    -- Il registro nel perimetro, prima di dire qualunque cosa sui
    -- suoi numeri: fuori perimetro il contatore «non c'e'».
    SELECT r.emittente_soggetto_ruolo_id
      INTO v_emittente
      FROM vendite.registri_fatturazione r
     WHERE r.id = p_registro_id
       AND script.fn_scope_ef_via(v_utente, 'soggetto_ruolo', r.emittente_soggetto_ruolo_id);

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_recupera_numeri_fatture',
            'E_RECUPERO_CONTATORE_NON_TROVATO',
            jsonb_build_object(
                'registro_id', p_registro_id,
                'anno',        p_anno,
                'serie',       p_serie),
            NULL::uuid,
            COALESCE(p_registro_id::text, '-'),
            COALESCE(p_anno::text, '-'),
            COALESCE(p_serie::text, '-'));
    END IF;

    -- ══ La domanda, due volte ════════════════════════════════════
    -- Il primo giro dice che cosa bloccare. Il secondo, sotto i
    -- lucchetti, e' quello che vale.
    -- ⚠️ Il verbo legge da proprietario, senza RLS: l'insieme lo
    --   vede intero, e il perimetro di chi chiama lo controlla qui.
    FOR v_giro IN 1 .. 2 LOOP
        SELECT i.*
          INTO v_ins
          FROM vendite.fn_recupero_fatture_insieme(
                   p_registro_id, p_anno, p_serie, p_numero_da) AS i;

        -- Il perimetro prima dei motivi: di cio' che sta fuori non
        -- si dice niente. La risposta e' quella che la domanda da'
        -- a chi non vede una fattura.
        SELECT count(*)
          INTO v_fuori
          FROM (SELECT 1
                  FROM unnest(v_ins.lotti_ids) AS l(id)
                 WHERE NOT script.fn_scope_ef_via(v_utente, 'lotto', l.id)
                UNION ALL
                SELECT 1
                  FROM unnest(v_ins.fatture_ids) AS f(id)
                 WHERE NOT script.fn_scope_ef_via(v_utente, 'fattura', f.id)) x;

        IF v_fuori > 0 THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite', 'fn_recupera_numeri_fatture',
                'E_RECUPERO_SEQUENZA_NON_INTERA',
                jsonb_build_object(
                    'detail',      'lotti o fatture dell''insieme fuori perimetro',
                    'registro_id', p_registro_id,
                    'anno',        p_anno,
                    'serie',       p_serie,
                    'numero_da',   p_numero_da),
                NULL::uuid,
                v_fuori::text);
        END IF;

        -- I motivi della domanda: l'helper solleva il primo, coi
        -- suoi `valori`; il contesto porta l'elenco completo.
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'vendite', 'fn_recupera_numeri_fatture', v_ins.motivi,
            p_context_extra => jsonb_build_object(
                'registro_id', p_registro_id,
                'anno',        p_anno,
                'serie',       p_serie,
                'numero_da',   p_numero_da));

        IF v_giro = 1 THEN
            v_prima := v_ins;

            -- ── I lucchetti, nell'ordine della numerazione ────────
            -- Righe prima, contatori poi: vendite.fn_assign_numero_fattura
            -- blocca la fattura e poi chiede il numero al motore.
            -- ⚠️ FOR UPDATE, non FOR NO KEY UPDATE, sulle fatture
            --   (D-13): ferma anche l'INSERT di un tentativo SDI
            --   nuovo, che dalla sua chiave esterna chiede un
            --   FOR KEY SHARE sulla fattura.
            PERFORM 1
               FROM vendite.fatturazione_lotti l
              WHERE l.id = ANY (v_ins.lotti_ids)
              ORDER BY l.id
                FOR UPDATE;

            PERFORM 1
               FROM vendite.fatture f
              WHERE f.id = ANY (v_ins.fatture_ids)
              ORDER BY f.id
                FOR UPDATE;

            PERFORM 1
               FROM vendite.fatture_sdi t
              WHERE t.fattura_id = ANY (v_ins.fatture_ids)
              ORDER BY t.id
                FOR UPDATE;

            -- Un lucchetto per sequenza (registro, serie), in
            -- ordine fisso: l'insieme puo' toccare piu' contatori.
            FOR v_contatore IN
                SELECT DISTINCT (c.c ->> 'registro_id')::bigint AS registro_id,
                                (c.c ->> 'serie')               AS serie
                  FROM jsonb_array_elements(v_ins.contatori) AS c(c)
                 ORDER BY 1, 2
            LOOP
                v_serie := v_contatore.serie;
                PERFORM vendite.fn_blocca_sequenza_progressivo(
                            v_contatore.registro_id, v_serie);
            END LOOP;
        END IF;
    END LOOP;

    -- ══ L'insieme e' quello bloccato, ed e' quello atteso (R-2) ══
    -- Fra il primo giro e i lucchetti, o fra la domanda mostrata
    -- all'operatore e questa chiamata, un altro lotto puo' aver
    -- numerato: la coda si allunga. Non si liberano fatture che
    -- nessuno ha visto, ne' righe che non sono bloccate.
    IF v_ins.fatture_ids IS DISTINCT FROM v_prima.fatture_ids
       OR v_ins.lotti_ids IS DISTINCT FROM v_prima.lotti_ids
       OR ARRAY(SELECT (c.c ->> 'progressivo_id')::bigint
                  FROM jsonb_array_elements(v_ins.contatori) AS c(c) ORDER BY 1)
          IS DISTINCT FROM
          ARRAY(SELECT (c.c ->> 'progressivo_id')::bigint
                  FROM jsonb_array_elements(v_prima.contatori) AS c(c) ORDER BY 1)
       OR v_ins.fatture_ids IS DISTINCT FROM v_attese THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_recupera_numeri_fatture',
            'E_RECUPERO_INSIEME_CAMBIATO',
            jsonb_build_object(
                'registro_id',     p_registro_id,
                'anno',            p_anno,
                'serie',           p_serie,
                'numero_da',       p_numero_da,
                'fatture_attese',  to_jsonb(v_attese),
                'fatture_trovate', to_jsonb(v_ins.fatture_ids)),
            NULL::uuid,
            cardinality(v_attese)::text,
            cardinality(v_ins.fatture_ids)::text);
    END IF;

    -- ══ La copia dal cliente (D-RF-6) ════════════════════════════
    -- Un numero la cui fattura e' in mano al cliente non si rida'. Il
    -- programma sa che il PDF e' uscito, non se il cliente lo ha: lo
    -- dichiara l'operatore. Qui, sugli avvisi letti sotto i lucchetti:
    -- il PDF puo' essere uscito dopo la domanda mostrata a video.
    SELECT a.a
      INTO v_pdf_uscito
      FROM jsonb_array_elements(v_ins.avvisi) AS a(a)
     WHERE a.a ->> 'avviso' = 'PDF_USCITO'
     LIMIT 1;

    IF v_pdf_uscito IS NOT NULL AND p_dichiarata_nessuna_copia IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_recupera_numeri_fatture',
            'E_RECUPERO_COPIA_NON_DICHIARATA',
            jsonb_build_object(
                'campo',   'dichiarata_nessuna_copia',
                'fatture', v_pdf_uscito -> 'fatture'),
            NULL::uuid,
            v_pdf_uscito ->> 'dettaglio');
    END IF;

    -- ══ 1. La traccia, a dati intatti (C-3) ══════════════════════
    -- I movimenti di plafond si copiano interi: dopo, il registro
    -- non li ha piu'.
    SELECT COALESCE(jsonb_agg(to_jsonb(m) ORDER BY m.id), '[]'::jsonb)
      INTO v_plafond
      FROM anagrafiche.soggetti_titoli_iva_movimenti m
     WHERE m.fattura_id = ANY (v_ins.fatture_ids);

    INSERT INTO vendite.recuperi_numeri AS rn
           (emittente_soggetto_ruolo_id, registro_id, contatore_anno, serie,
            numero_da, motivo, auth_user_id, contatori, avvisi, plafond_movimenti,
            dichiarata_nessuna_copia)
    VALUES (v_emittente, p_registro_id, p_anno, p_serie,
            v_ins.numero_da, btrim(p_motivo), v_utente,
            v_ins.contatori, v_ins.avvisi, v_plafond,
            -- vera solo se era richiesta
            v_pdf_uscito IS NOT NULL)
    RETURNING rn.id INTO v_recupero_id;

    -- Una riga per fattura NUMERATA, col contatore nella cui fascia
    -- cade il suo numero. Le fatture del lotto rimaste senza
    -- numero seguono il lotto in bozza e non hanno un numero da
    -- raccontare.
    INSERT INTO vendite.recuperi_numeri_fatture
           (recupero_id, fattura_id, lotto_id, registro_id, contatore_anno,
            anno, serie, numero, data, billing_account_id)
    SELECT v_recupero_id, f.id, lf.lotto_id, f.registro_id,
           (c.c ->> 'anno')::smallint,
           f.anno, COALESCE(f.serie, ''), f.numero, f.data, f.billing_account_id
      FROM vendite.fatture f
      JOIN vendite.fatturazione_lotti_fatture lf ON lf.fattura_id = f.id
      JOIN jsonb_array_elements(v_ins.contatori) AS c(c)
        ON (c.c ->> 'registro_id')::bigint = f.registro_id
       AND (c.c ->> 'serie') = COALESCE(f.serie, '')
       AND ((c.c ->> 'anno')::integer = 0 OR (c.c ->> 'anno')::integer = f.anno)
       AND f.numero >  (c.c ->> 'last_numero_nuovo')::bigint
       AND f.numero <= (c.c ->> 'last_numero')::bigint
     WHERE f.id = ANY (v_ins.fatture_ids)
       AND f.numero IS NOT NULL;

    -- ══ 2. Il PDF resta, e si segna superato (S-4) ═══════════════
    -- Un documento generato non si cancella e non cambia: prende
    -- un evento. Il numero che portava sta nel detail.
    -- ⚠️ Una volta sola: la stampa gia' superata da un recupero
    --   precedente portava un altro numero, non quello che la
    --   fattura ha adesso.
    INSERT INTO documenti.documenti_generati_eventi
           (documento_generato_id, evento_tipo, user_id, esito, detail)
    SELECT d.id, 'SUPERATO', v_utente, 'OK',
           jsonb_build_object(
               'recupero_id', v_recupero_id,
               'fattura_id',  f.id,
               'registro_id', f.registro_id,
               'anno',        f.anno,
               'serie',       f.serie,
               'numero',      f.numero)
      FROM documenti.documenti_generati d
      JOIN config.sorgenti s
        ON s.id = d.sorgente_tipo_id
       AND s.codice_interno = 'FATTURA'
      JOIN vendite.fatture f ON f.id = d.sorgente_id
     WHERE d.sorgente_id = ANY (v_ins.fatture_ids)
       -- La regola «e' superata» ha una sede sola: il predicato che
       -- legge anche il motivo che ferma la mail.
       AND NOT documenti.fn_documento_generato_superato(d.id);

    -- ══ 3. I tentativi SDI ancora da inviare (D-2) ═══════════════
    -- La domanda, sotto i lucchetti, ha gia' escluso ogni tentativo
    -- partito: quelli che restano portano nel tracciato il numero
    -- vecchio. Prima gli eventi: la chiave non ha ON DELETE.
    DELETE FROM vendite.fatture_sdi_eventi e
     USING vendite.fatture_sdi t
     WHERE e.fattura_sdi_id = t.id
       AND t.fattura_id = ANY (v_ins.fatture_ids);

    DELETE FROM vendite.fatture_sdi t
     WHERE t.fattura_id = ANY (v_ins.fatture_ids);

    -- ══ 4. Plafond, numero, contatore: dalla porta ═══════════════
    -- La porta resta accesa per queste tre scritture soltanto.
    PERFORM set_config('zeroerp.recupero_numeri_fatture', 'on', true);

    -- I movimenti di plafond, uno per volta e dal piu' negativo:
    -- l'accumulatore del titolo gira riga per riga e rifiuta una
    -- somma negativa. Togliendo prima le restituzioni la somma
    -- sale, e poi scende coi consumi (S-3).
    FOR v_id IN
        SELECT m.id
          FROM anagrafiche.soggetti_titoli_iva_movimenti m
         WHERE m.fattura_id = ANY (v_ins.fatture_ids)
         ORDER BY m.imponibile, m.id
    LOOP
        DELETE FROM anagrafiche.soggetti_titoli_iva_movimenti m
         WHERE m.id = v_id;
    END LOOP;

    -- Il numero: il solo cambio che il guard lascia passare.
    -- ⚠️ `anno` resta: lo riscrive la numerazione. Nella stessa
    --   istruzione niente data e niente stato: i due guard
    --   fratelli non hanno porte.
    UPDATE vendite.fatture f
       SET numero = NULL
     WHERE f.id = ANY (v_ins.fatture_ids)
       AND f.numero IS NOT NULL;

    -- I contatori scendono al numero prima della soglia, con la
    -- data piu' alta fra le fatture che restano numerate (D-4).
    -- I due valori sono quelli della domanda, letta sotto i
    -- lucchetti e da proprietario.
    UPDATE vendite.registri_fatturazione_progressivi rp
       SET last_numero = (c.c ->> 'last_numero_nuovo')::bigint,
           ultima_data = (c.c ->> 'ultima_data_nuova')::date
      FROM jsonb_array_elements(v_ins.contatori) AS c(c)
     WHERE rp.id = (c.c ->> 'progressivo_id')::bigint;

    PERFORM set_config('zeroerp.recupero_numeri_fatture', '', true);

    -- ══ 5-6. Le fatture tornano bozze vuote, nel loro lotto (C-1, C-2) ══
    -- Il gruppo intero in una chiamata: la nota di credito e la sua
    -- fattura possono stare in due lotti dell'insieme. Coi marchi
    -- dei giri si liberano anche le attivita' agganciate ai lotti
    -- che non sono mai diventate riga.
    SELECT COALESCE(array_agg(l.lock_batch_id), ARRAY[]::uuid[])
      INTO v_lock_batch_ids
      FROM vendite.fatturazione_lotti l
     WHERE l.id = ANY (v_ins.lotti_ids);

    PERFORM 1
       FROM vendite.fn_riporta_fatture_in_bozza(v_ins.fatture_ids, v_lock_batch_ids);

    -- ══ 7. I lotti si riaprono in bozza (D-8) ════════════════════
    FOR v_id IN
        SELECT u.id
          FROM unnest(v_ins.lotti_ids) AS u(id)
         ORDER BY u.id
    LOOP
        PERFORM 1
           FROM vendite.fn_lotto_riapri_in_bozza(
                    v_id,
                    'recupero_numeri',
                    'LOTTO_NUMERI_RECUPERATI',
                    jsonb_build_object(
                        'recupero_id', v_recupero_id,
                        'fatture',     (SELECT count(*)
                                          FROM vendite.fatturazione_lotti_fatture lf
                                         WHERE lf.lotto_id = v_id)));
    END LOOP;

    RETURN QUERY
    SELECT v_recupero_id,
           v_ins.numero_da::bigint,
           v_ins.lotti_ids::bigint[],
           v_ins.fatture_ids::bigint[],
           v_ins.contatori::jsonb,
           v_ins.avvisi::jsonb;
END;
$function$

COMMENT ON FUNCTION vendite.fn_recupera_numeri_fatture(p_registro_id bigint, p_anno smallint, p_serie character varying, p_numero_da bigint, p_motivo text, p_fatture_attese bigint[], p_dichiarata_nessuna_copia boolean)
IS 'Verbo SECURITY DEFINER della procedura di recupero dei numeri di fattura: libera i numeri di una coda di fatture mai partite verso lo SDI, dal numero di partenza all''ultimo consegnato, su lotti interi. Argomenti: registro, anno del contatore (0 per il continuo), serie, numero di partenza, motivo (obbligatorio, E_RECUPERO_MOTIVO_OBBLIGATORIO) e l''elenco delle fatture che la domanda ha mostrato all''operatore; in coda la dichiarazione che nessun cliente ha piu'' una copia delle fatture (non consegnata, oppure eliminata), falsa se non si passa. Chiede l''azione recupera_numeri_fatture (script.fn_guard_azione). Che cosa si puo'' liberare lo dice la domanda vendite.fn_recupero_fatture_insieme, letta due volte: la prima per sapere che cosa bloccare, la seconda sotto i lucchetti, ed e'' quella che vale; se non e'' liberabile solleva il primo motivo. Lucchetti nell''ordine della numerazione: lotti, fatture (FOR UPDATE, che ferma anche un tentativo SDI nuovo) e tentativi SDI, poi vendite.fn_blocca_sequenza_progressivo su ogni sequenza dell''insieme. Legge da proprietario: il perimetro di chi chiama lo controlla su registro, lotti e fatture (fuori: E_RECUPERO_CONTATORE_NON_TROVATO o E_RECUPERO_SEQUENZA_NON_INTERA, le risposte della domanda). Se l''insieme sotto i lucchetti non e'' quello atteso: E_RECUPERO_INSIEME_CAMBIATO. Se il PDF di una fattura e'' uscito dal sistema (avviso PDF_USCITO, letto sotto i lucchetti) e la dichiarazione manca: E_RECUPERO_COPIA_NON_DICHIARATA. Poi, in una transazione: scrive la traccia in vendite.recuperi_numeri e vendite.recuperi_numeri_fatture (contatori, avvisi, dichiarazione, movimenti di plafond copiati); segna SUPERATO i documenti generati delle fatture che non lo sono gia'' secondo documenti.fn_documento_generato_superato (una stampa superata da un recupero precedente non prende un secondo evento); cancella i tentativi SDI da inviare coi loro eventi; dalla porta vendite.fn_porta_recupero_numeri_aperta cancella i movimenti di plafond (dal piu'' negativo), toglie il numero e fa scendere contatori e ultima data; riporta le fatture a bozze vuote con vendite.fn_riporta_fatture_in_bozza (le testate restano nel lotto); riapre i lotti in bozza con vendite.fn_lotto_riapri_in_bozza, evento LOTTO_NUMERI_RECUPERATI. Spegne all''ingresso le GUC delle porte. Ritorna l''id del recupero, il numero di partenza effettivo, lotti, fatture, contatori (prima e dopo) e avvisi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
