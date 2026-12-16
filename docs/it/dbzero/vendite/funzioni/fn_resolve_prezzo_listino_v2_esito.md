{% include-markdown "it/dbzero/vendite/manual/fn_resolve_prezzo_listino_v2_esito.md" %}
# ⚙️ Funzione `fn_resolve_prezzo_listino_v2_esito`

```sql
CREATE FUNCTION fn_resolve_prezzo_listino_v2_esito(p_articolo_id uuid, p_uom_id bigint, p_data_riferimento date, p_ba_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_classe_utenza_id integer, p_articolo_padre_contesto uuid, p_listino_versione_id_preferito bigint, p_contratto_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_resolve_prezzo_listino_v2_esito(p_articolo_id uuid, p_uom_id bigint, p_data_riferimento date, p_ba_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_classe_utenza_id integer DEFAULT NULL::integer, p_articolo_padre_contesto uuid DEFAULT NULL::uuid, p_listino_versione_id_preferito bigint DEFAULT NULL::bigint, p_contratto_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(prezzo_finale numeric, prezzo_base_snapshot numeric, tipo_variazione_applicata character varying, valore_variazione_applicata numeric, origine character varying, listino_id bigint, listino_versione_id bigint, listino_riga_id bigint, contratto_id bigint, promo_id bigint, categoria_cliente_listino_id bigint, categoria_cliente_id_snapshot smallint, classe_utenza_id_snapshot integer, tipo_eccezione vendite.tipo_eccezione_contratto, esito_codice text, esito_context jsonb, esito_valori text[])
 LANGUAGE plpgsql
 STABLE
AS $function$

DECLARE
    -- Accumulatori del risultato.
    v_prezzo_finale            vendite.listini_righe.prezzo%TYPE;
    v_prezzo_base              vendite.listini_righe.prezzo%TYPE;
    v_prezzo_convertito        vendite.listini_righe.prezzo%TYPE;
    v_tipo_var                 anagrafiche.categorie_clienti_listini.tipo_variazione%TYPE;
    v_valore_var               anagrafiche.categorie_clienti_listini.valore_variazione%TYPE;
    v_origine                  vendite.commesse_attivita.origine_prezzo%TYPE;
    v_listino_id               vendite.listini.id%TYPE;
    v_listino_versione_id      vendite.listini_versioni.id%TYPE;
    v_listino_riga_id          vendite.listini_righe.id%TYPE;
    v_contratto_id             vendite.contratti.id%TYPE;
    v_promo_id                 vendite.promo_articoli.id%TYPE;
    v_categoria_cli_listino_id anagrafiche.categorie_clienti_listini.id%TYPE;

    -- Snapshot output.
    v_snapshot_categoria       anagrafiche.billing_account.categoria_cliente_id%TYPE;
    v_snapshot_classe          config.classi_utenze.id%TYPE;

    -- Dimensioni derivate dal BA.
    v_categoria_cliente_id     anagrafiche.billing_account.categoria_cliente_id%TYPE;
    v_partecipa_promo          anagrafiche.categorie_clienti.partecipa_promo%TYPE;
    v_ba_found                 boolean;  -- nudo: interruttore locale

    -- Buffer CONTRATTO.
    v_contr_listino_id            vendite.contratti.listino_id%TYPE;
    v_contr_listino_versione_id   vendite.contratti.listino_versione_id%TYPE;
    v_contr_tipo_var              vendite.contratti.tipo_variazione_globale%TYPE;
    v_contr_valore_var            vendite.contratti.valore_variazione_globale%TYPE;
    v_contr_riga_prezzo           vendite.contratti_righe.prezzo_unitario%TYPE;
    v_contr_tipo_eccezione        vendite.tipo_eccezione_contratto;
    v_contr_cat_snapshot          vendite.contratti.categoria_cliente_id_snapshot%TYPE;
    v_contr_classe_utenza         config.classi_utenze.id%TYPE;

    -- Buffer PROMO.
    v_promo_tipo_var           vendite.promo_articoli.tipo_variazione%TYPE;
    v_promo_valore_var         vendite.promo_articoli.valore_variazione%TYPE;

    -- Buffer CATEGORIA.
    v_matrice_listino_id       anagrafiche.categorie_clienti_listini.listino_id%TYPE;
    v_matrice_tipo_var         anagrafiche.categorie_clienti_listini.tipo_variazione%TYPE;
    v_matrice_valore_var       anagrafiche.categorie_clienti_listini.valore_variazione%TYPE;

    -- Buffer BUNDLE.
    v_bundle_prezzo            vendite.listini_righe.prezzo%TYPE;
    v_bundle_riga_id           vendite.listini_righe_componenti.id%TYPE;
    v_bundle_used              boolean := FALSE;

    -- Versione PREFERITA (percorso rapido): stato e codici per l'esito D-4.
    v_pref_stato               config.stati_doc_listino_versioni.codice_interno%TYPE;
    v_pref_iniziale            config.stati_doc_listino_versioni.iniziale%TYPE;
    v_pref_codice_versione     vendite.listini_versioni.codice_versione%TYPE;
    v_pref_codice_listino      vendite.listini.codice%TYPE;

    -- P-6 (richiesta BE, 2026-08-19): il contesto di OGNI esito porta gli
    -- input della chiamata. Prima ogni codice portava solo cio' che serviva a
    -- lui, e la riga scritta dal backend — che aveva articolo_id/ba_id/uom_id —
    -- copriva il buco. Tolta quella (una riga per fallimento, non due), il
    -- diario perderebbe proprio i campi da cui si parte per ricostruire un
    -- caso: e' successo davvero, ed e' da li' che e' partita l'indagine del
    -- 2026-08-18. ⭐ Ci sono anche classe_utenza_id e
    -- listino_versione_id_preferito: senza, due chiamate con parametri diversi
    -- lasciano righe indistinguibili nel log.
    v_ctx_base                 jsonb;  -- nudo: costruito qui
BEGIN
    -- Contesto di base: gli input, sempre gli stessi, per ogni esito (P-6).
    v_ctx_base := jsonb_build_object(
        'articolo_id',                   p_articolo_id,
        'ba_id',                         p_ba_id,
        'uom_id',                        p_uom_id,
        'utility_id',                    p_utility_id,
        'data_riferimento',              p_data_riferimento,
        'emittente_soggetto_ruolo_id',   p_emittente_soggetto_ruolo_id,
        'classe_utenza_id',              p_classe_utenza_id,
        'articolo_padre_contesto',       p_articolo_padre_contesto,
        'listino_versione_id_preferito', p_listino_versione_id_preferito,
        'contratto_id_esplicito',        p_contratto_id
    );

    -- Guard input: ID > 0 obbligatori, data NOT NULL.
    -- p_listino_versione_id_preferito: se fornito deve essere > 0.
    IF p_articolo_id IS NULL
       OR p_uom_id IS NULL OR p_uom_id <= 0
       OR p_data_riferimento IS NULL
       OR p_ba_id IS NULL OR p_ba_id <= 0
       OR p_utility_id IS NULL OR p_utility_id <= 0
       OR p_emittente_soggetto_ruolo_id IS NULL
       OR p_emittente_soggetto_ruolo_id <= 0
       OR (p_listino_versione_id_preferito IS NOT NULL
           AND p_listino_versione_id_preferito <= 0)
       -- Il contratto esplicito porta la sua versione: le due scelte sono alternative.
       OR (p_contratto_id IS NOT NULL
           AND (p_contratto_id <= 0 OR p_listino_versione_id_preferito IS NOT NULL)) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite',
            'fn_resolve_prezzo_listino_v2_esito',
            'E_PARAMETRO_INVALIDO',
            jsonb_build_object(
                'articolo_id', p_articolo_id,
                'uom_id', p_uom_id,
                'data_riferimento', p_data_riferimento,
                'ba_id', p_ba_id,
                'utility_id', p_utility_id,
                'emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id,
                'classe_utenza_id', p_classe_utenza_id,
                'listino_versione_id_preferito', p_listino_versione_id_preferito,
                'contratto_id_esplicito', p_contratto_id
            ),
            NULL::uuid,
            'parametri resolver pricing v2 non validi'
        );
    END IF;

    -- Dimensioni BA: sempre necessarie (snapshot, promo).
    SELECT ba.categoria_cliente_id,
           cc.partecipa_promo,
           TRUE
      INTO v_categoria_cliente_id,
           v_partecipa_promo,
           v_ba_found
      FROM anagrafiche.billing_account ba
      LEFT JOIN anagrafiche.categorie_clienti cc
        ON cc.id = ba.categoria_cliente_id
     WHERE ba.id = p_ba_id;

    IF NOT COALESCE(v_ba_found, FALSE) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite',
            'fn_resolve_prezzo_listino_v2_esito',
            'E_PARAMETRO_INVALIDO',
            jsonb_build_object('ba_id', p_ba_id),
            NULL::uuid,
            format('billing_account inesistente: %s', p_ba_id)
        );
    END IF;

    -- Default snapshot classe: input del caller.
    v_snapshot_classe := p_classe_utenza_id;

    -- ============================================================
    -- FAST PATH: versione listino fornita direttamente dal caller.
    -- Salta il lookup contratto-via-BA (STADIO 1 non eseguito).
    -- v_contratto_id resta NULL; tipo_eccezione e override ignorati.
    -- Se articolo non trovato nella versione preferita:
    --   reset + fallback silenzioso a STADIO 2 (v_origine resta NULL).
    -- ============================================================
    IF p_listino_versione_id_preferito IS NOT NULL THEN

        v_snapshot_categoria  := v_categoria_cliente_id;
        v_listino_versione_id := p_listino_versione_id_preferito;

        -- Recupera listino_id dalla versione fornita, col suo stato.
        SELECT lv.listino_id, s.codice_interno, s.iniziale, lv.codice_versione, l.codice
          INTO v_listino_id, v_pref_stato, v_pref_iniziale, v_pref_codice_versione, v_pref_codice_listino
          FROM vendite.listini_versioni lv
          JOIN vendite.listini l ON l.id = lv.listino_id
          JOIN config.stati_doc_listino_versioni s ON s.id = lv.stato_doc_listino_versione_id
         WHERE lv.id = p_listino_versione_id_preferito;

        -- D-4 (Tid, 2026-10-16, brief-db-coerenza-listino-della-riga-di-
        -- commessa §6): mai un prezzo da una versione in BOZZA. Gli altri
        -- rami la escludono gia' (fn_listino_versione_in_vigore); qui la
        -- versione la sceglie il chiamante, e si leggeva senza guardarne lo
        -- stato. Un esito, non un ripiego allo stadio 2: il ripiego
        -- nasconderebbe il chiamante che passa una bozza.
        IF v_pref_iniziale THEN
            esito_codice  := 'E_PREZZO_LISTINO_VERSIONE_BOZZA';
            esito_context := v_ctx_base || jsonb_build_object(
                    'origine_stadio',      'VERSIONE_PREFERITA',
                    'listino_id',          v_listino_id,
                    'listino_versione_id', p_listino_versione_id_preferito,
                    'stato',               v_pref_stato
                );
            esito_valori  := ARRAY[
                v_pref_codice_versione::text,
                v_pref_codice_listino::text
            ]::text[];
            RETURN NEXT;
            RETURN;
        END IF;

        -- Bundle PRIORITARIO (se padre_contesto fornito).
        IF p_articolo_padre_contesto IS NOT NULL THEN
            SELECT lrc.id, lrc.prezzo
              INTO v_bundle_riga_id, v_bundle_prezzo
              FROM vendite.listini_righe_componenti lrc
             WHERE lrc.listino_versione_id = v_listino_versione_id
               AND lrc.articolo_padre_id   = p_articolo_padre_contesto
               AND lrc.articolo_figlio_id  = p_articolo_id
               AND lrc.validita           @> p_data_riferimento
               AND lrc.attivo              = TRUE
             LIMIT 1;
            IF FOUND THEN
                v_prezzo_base   := v_bundle_prezzo;
                v_prezzo_finale := v_bundle_prezzo;
                v_tipo_var      := 'NESSUNA';
                v_valore_var    := NULL;
                v_origine       := 'LISTINO_BUNDLE';
                v_bundle_used   := TRUE;
            END IF;
        END IF;

        -- Standalone (se bundle non usato).
        IF NOT v_bundle_used THEN
            SELECT lr.id, lr.prezzo
              INTO v_listino_riga_id, v_prezzo_base
              FROM vendite.listini_righe lr
             WHERE lr.listino_versione_id = v_listino_versione_id
               AND lr.articolo_id         = p_articolo_id
               AND lr.uom_id              = p_uom_id
               AND lr.attivo              = TRUE
             LIMIT 1;

            IF v_listino_riga_id IS NOT NULL THEN
                -- Articolo trovato: prezzo senza variazione contratto
                -- (nessun contratto lookuppato nel fast path).
                v_prezzo_finale := v_prezzo_base;
                v_tipo_var      := 'NESSUNA';
                v_valore_var    := NULL;
                v_origine       := 'CONTRATTO_LISTINO';
            ELSE
                -- Articolo non in questa versione: reset e fallback
                -- silenzioso a STADIO 2 (v_origine resta NULL).
                v_listino_id          := NULL;
                v_listino_versione_id := NULL;
                v_listino_riga_id     := NULL;
            END IF;
        END IF;

    ELSE
        -- ============================================================
        -- STADIO 1: contratto attivo per (ba, utility, data).
        -- ORDER BY c.id DESC: deterministico su overlap multi-istanza.
        -- Legge anche listino_versione_id (snapshot fissato all'attivazione).
        -- ============================================================
        -- ⭐ IL PREDICATO «contratto attivo» NON STA PIU' QUI: la sede unica
        --    e' vendite.fn_get_contratto_attivo. Serve IDENTICO al risolutore
        --    IVA, che da quel contratto arriva al tipo d'uso della fornitura —
        --    se le due funzioni scegliessero contratti diversi sullo stesso
        --    overlap, prezzo e aliquota della STESSA riga verrebbero da
        --    forniture diverse, e nessuno se ne accorgerebbe.
        -- ⭐ Col contratto esplicito (p_contratto_id) non si cerca: chi addebita un
        --    contratto sa quale. Vale anche CESSATO, e con due contratti sulla
        --    stessa utility. Deve essere del billing account della chiamata.
        IF p_contratto_id IS NULL THEN
            v_contratto_id := vendite.fn_get_contratto_attivo(
                                  p_ba_id, p_utility_id, p_data_riferimento);
        ELSE
            SELECT c.id
              INTO v_contratto_id
              FROM vendite.contratti c
             WHERE c.id = p_contratto_id
               AND c.billing_account_id = p_ba_id;

            IF v_contratto_id IS NULL THEN
                PERFORM script.fn_log_and_raise_error(
                    'vendite',
                    'fn_resolve_prezzo_listino_v2_esito',
                    'E_PARAMETRO_INVALIDO',
                    v_ctx_base,
                    NULL::uuid,
                    format('contratto %s inesistente o di un altro billing account', p_contratto_id)
                );
            END IF;
        END IF;

        -- Le colonne che al pricing servono DOPO restano affar suo: sono
        -- snapshot del contratto, non il predicato che lo sceglie.
        -- ⚠️ Senza contratto le cinque variabili restano NULL, esattamente
        --    come faceva il SELECT INTO senza righe di prima.
        IF v_contratto_id IS NOT NULL THEN
            SELECT c.listino_id,
                   c.listino_versione_id,
                   c.tipo_variazione_globale,
                   c.valore_variazione_globale,
                   c.categoria_cliente_id_snapshot
              INTO v_contr_listino_id,
                   v_contr_listino_versione_id,
                   v_contr_tipo_var,
                   v_contr_valore_var,
                   v_contr_cat_snapshot
              FROM vendite.contratti c
             WHERE c.id = v_contratto_id;
        END IF;

        IF v_contratto_id IS NOT NULL THEN
            v_snapshot_categoria := COALESCE(v_contr_cat_snapshot, v_categoria_cliente_id);

            SELECT cu.classe_utenza_id
              INTO v_contr_classe_utenza
              FROM vendite.contratti_utilities cu
             WHERE cu.contratto_id = v_contratto_id
             LIMIT 1;

            v_snapshot_classe := COALESCE(v_contr_classe_utenza, p_classe_utenza_id);

            -- Stadio 1a: eccezione (OVERRIDE/ESCLUSIONE/AGGIUNTA).
            -- ⛔ rev 2026-10-29 (20261029-38, G-0-ter): l'ADESIONE no — prende il
            --   prezzo del listino con la variazione globale, cioe' lo stadio 1b.
            SELECT cr.tipo_eccezione, cr.prezzo_unitario
              INTO v_contr_tipo_eccezione, v_contr_riga_prezzo
              FROM vendite.contratti_righe cr
             WHERE cr.contratto_id          = v_contratto_id
               AND cr.articolo_id           = p_articolo_id
               AND cr.attivo
               AND cr.tipo_eccezione <> 'ADESIONE'::vendite.tipo_eccezione_contratto
             LIMIT 1;

            IF v_contr_tipo_eccezione IS NOT NULL THEN
                CASE v_contr_tipo_eccezione
                    WHEN 'ESCLUSIONE' THEN
                        esito_codice  := 'E_ARTICOLO_ESCLUSO_DA_CONTRATTO';
                        esito_context := v_ctx_base || jsonb_build_object(
                                'contratto_id', v_contratto_id,
                                'articolo_id',  p_articolo_id
                            );
                        esito_valori  := ARRAY[
                            p_articolo_id::text,
                            v_contratto_id::text
                        ]::text[];
                        RETURN NEXT;
                        RETURN;
                    ELSE
                        -- OVERRIDE o AGGIUNTA: prezzo diretto dall'eccezione.
                        v_prezzo_base   := v_contr_riga_prezzo;
                        v_prezzo_finale := v_contr_riga_prezzo;
                        v_tipo_var      := 'NESSUNA';
                        v_valore_var    := NULL;
                        v_origine       := CASE v_contr_tipo_eccezione
                                               WHEN 'OVERRIDE' THEN 'CONTRATTO_OVERRIDE'
                                               WHEN 'AGGIUNTA' THEN 'CONTRATTO_AGGIUNTA'
                                           END;
                END CASE;

            ELSE
                -- Stadio 1b: nessuna eccezione -> listino del contratto.
                IF v_contr_listino_id IS NULL THEN
                    esito_codice  := 'E_ARTICOLO_NON_NEGOZIATO_SU_CONTRATTO_C';
                    esito_context := v_ctx_base || jsonb_build_object(
                            'contratto_id', v_contratto_id,
                            'articolo_id',  p_articolo_id,
                            'uom_id',       p_uom_id
                        );
                    esito_valori  := ARRAY[
                        v_contratto_id::text,
                        p_articolo_id::text,
                        p_uom_id::text
                    ]::text[];
                    RETURN NEXT;
                    RETURN;
                END IF;

                -- Step 1b-1: versione listino operativa.
                -- Snapshot fissato all'attivazione o lookup operativo.
                -- Bug A fix: stato IN ('ATTIVA','CHIUSA') esclude BOZZA.
                IF v_contr_listino_versione_id IS NOT NULL THEN
                    v_listino_versione_id := v_contr_listino_versione_id;
                ELSE
                    -- rev 2026-09-28: la sede unica (brief-db-liste-righe-documento §8.15).
v_listino_versione_id := vendite.fn_listino_versione_in_vigore(v_contr_listino_id, p_data_riferimento);

                    IF v_listino_versione_id IS NULL THEN
                        esito_codice  := 'E_LISTINO_VERSIONE_NON_ATTIVA';
                        esito_context := v_ctx_base || jsonb_build_object(
                                'origine_stadio', 'CONTRATTO_LISTINO',
                                'listino_id',     v_contr_listino_id,
                                'data_riferimento', p_data_riferimento
                            );
                        esito_valori  := ARRAY[
                            v_contr_listino_id::text,
                            p_data_riferimento::text
                        ]::text[];
                        RETURN NEXT;
                        RETURN;
                    END IF;
                END IF;

                v_listino_id := v_contr_listino_id;

                -- Step 1b-2: bundle PRIORITARIO (se padre_contesto fornito).
                IF p_articolo_padre_contesto IS NOT NULL THEN
                    SELECT lrc.id, lrc.prezzo
                      INTO v_bundle_riga_id, v_bundle_prezzo
                      FROM vendite.listini_righe_componenti lrc
                     WHERE lrc.listino_versione_id = v_listino_versione_id
                       AND lrc.articolo_padre_id   = p_articolo_padre_contesto
                       AND lrc.articolo_figlio_id  = p_articolo_id
                       AND lrc.validita           @> p_data_riferimento
                       AND lrc.attivo              = TRUE
                     LIMIT 1;
                    IF FOUND THEN
                        v_prezzo_base   := v_bundle_prezzo;
                        v_prezzo_finale := v_bundle_prezzo;
                        v_tipo_var      := 'NESSUNA';
                        v_valore_var    := NULL;
                        v_origine       := 'LISTINO_BUNDLE';
                        v_bundle_used   := TRUE;
                    END IF;
                END IF;

                -- Step 1b-3: fallback standalone (se bundle non usato).
                IF NOT v_bundle_used THEN
                    SELECT lr.id, lr.prezzo
                      INTO v_listino_riga_id, v_prezzo_base
                      FROM vendite.listini_righe lr
                     WHERE lr.listino_versione_id = v_listino_versione_id
                       AND lr.articolo_id         = p_articolo_id
                       AND lr.uom_id              = p_uom_id
                       AND lr.attivo              = TRUE
                     LIMIT 1;

                    IF v_listino_riga_id IS NULL THEN
                        esito_codice  := 'E_PREZZO_LISTINO_RIGA_NON_TROVATA';
                        esito_context := v_ctx_base || jsonb_build_object(
                                'origine_stadio',         'CONTRATTO_LISTINO',
                                'bundle_tentato',         p_articolo_padre_contesto IS NOT NULL,
                                'articolo_padre_contesto', p_articolo_padre_contesto,
                                'contratto_id',           v_contratto_id,
                                'listino_id',             v_contr_listino_id,
                                'listino_versione_id',    v_listino_versione_id,
                                'articolo_id',            p_articolo_id,
                                'uom_id',                 p_uom_id,
                                'data_riferimento',       p_data_riferimento
                            );
                        esito_valori  := ARRAY[
                            p_articolo_id::text,
                            p_uom_id::text,
                            v_contr_listino_id::text,
                            p_data_riferimento::text
                        ]::text[];
                        RETURN NEXT;
                        RETURN;
                    END IF;

                    IF v_contr_tipo_var IS NOT NULL THEN
                        v_prezzo_finale := CASE v_contr_tipo_var
                            WHEN 'PERCENTUALE'  THEN v_prezzo_base * (1 + v_contr_valore_var / 100.0)
                            WHEN 'VALORE_FISSO' THEN v_prezzo_base + v_contr_valore_var
                        END;
                        v_tipo_var   := v_contr_tipo_var;
                        v_valore_var := v_contr_valore_var;
                    ELSE
                        v_prezzo_finale := v_prezzo_base;
                        v_tipo_var      := 'NESSUNA';
                        v_valore_var    := NULL;
                    END IF;

                    v_origine := 'CONTRATTO_LISTINO';
                END IF;
            END IF;
        END IF;
    END IF;

    -- ============================================================
    -- STADIO 2: CATEGORIA.
    -- Esegue quando v_origine IS NULL, ossia:
    --   a) nessun contratto attivo per (ba, utility, data) — percorso normale
    --   b) fast path: articolo non trovato nella versione preferita — fallback
    -- ============================================================
    IF v_origine IS NULL THEN
        v_snapshot_categoria := v_categoria_cliente_id;

        -- ⛔ QUI C'ERA UN RAMO, tolto il 2026-08-19 insieme al ritiro del
        --   codice 141 — quello che il messaggio chiama E_PREZZO_LISTINO_NON_TROVATO.
        --
        --   ⚠️ Il nome qui sopra e' scritto SENZA APICI apposta: il controllo (D)
        --   di scripts/sql/guardrail_codice_errore_strutturato.sql cerca
        --   `quote_literal(codice)`, cioe' la forma FRA APICI, dentro i corpi
        --   plpgsql. Un commento che lo nominasse fra apici farebbe fallire la
        --   CI esattamente come farebbe un ramo vivo. Chi riscrive questo
        --   commento lo tenga presente.
        --
        --   Il ramo sorvegliava «billing account senza categoria»: non puo' piu'
        --   accadere, perche' anagrafiche.billing_account.categoria_cliente_id
        --   e' NOT NULL dal 2026-04-14 (00_schema/anagrafiche/20260414-03).
        --   Se il BA esiste la categoria c'e'; se non esiste siamo gia' usciti
        --   sopra con E_PARAMETRO_INVALIDO.
        --
        --   Si toglie invece di restare commentato perche' il cancello impone
        --   quest'ordine — prima si tolgono i call site, poi si valorizza
        --   obsoleto_dal — ed e' giusto: tenere il ramo E ritirarne il codice
        --   dichiara due cose incompatibili.
        --
        --   E non si scopre niente. Con la categoria a NULL la lookup sulla
        --   matrice qui sotto non trova nulla e si esce con l'esito
        --   E_CATEGORIA_LISTINO_NON_MAPPATA: un codice vivo, il cui messaggio
        --   nomina la tabella giusta. Meglio cadere in un esito vero che in uno
        --   riservato a un caso impossibile.

        SELECT ccl.id, ccl.listino_id, ccl.tipo_variazione, ccl.valore_variazione
          INTO v_categoria_cli_listino_id,
               v_matrice_listino_id,
               v_matrice_tipo_var,
               v_matrice_valore_var
          FROM anagrafiche.categorie_clienti_listini ccl
         WHERE ccl.categoria_cliente_id        = v_categoria_cliente_id
           AND ccl.utility_id                  = p_utility_id
           AND ccl.emittente_soggetto_ruolo_id = p_emittente_soggetto_ruolo_id
           AND (ccl.classe_utenza_id = p_classe_utenza_id
                OR ccl.classe_utenza_id IS NULL)
           AND ccl.validita                   @> p_data_riferimento
           AND ccl.attivo                      = TRUE
         ORDER BY ccl.classe_utenza_id IS NULL
         LIMIT 1;

        IF v_categoria_cli_listino_id IS NULL THEN
            esito_codice  := 'E_CATEGORIA_LISTINO_NON_MAPPATA';
            esito_context := v_ctx_base || jsonb_build_object(
                    'categoria_cliente_id',        v_categoria_cliente_id,
                    'utility_id',                  p_utility_id,
                    'emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id,
                    'classe_utenza_id',            p_classe_utenza_id,
                    'data_riferimento',            p_data_riferimento
                );
            esito_valori  := ARRAY[
                v_categoria_cliente_id::text,
                p_utility_id::text,
                p_emittente_soggetto_ruolo_id::text,
                COALESCE(p_classe_utenza_id::text, 'NULL'),
                p_data_riferimento::text
            ]::text[];
            RETURN NEXT;
            RETURN;
        END IF;

        -- Step 2-1: versione listino operativa.
        -- Bug A fix: stato IN ('ATTIVA','CHIUSA') esclude BOZZA.
        -- rev 2026-09-28: la sede unica (brief-db-liste-righe-documento §8.15).
v_listino_versione_id := vendite.fn_listino_versione_in_vigore(v_matrice_listino_id, p_data_riferimento);

        IF v_listino_versione_id IS NULL THEN
            esito_codice  := 'E_LISTINO_VERSIONE_NON_ATTIVA';
            esito_context := v_ctx_base || jsonb_build_object(
                    'origine_stadio',       'CATEGORIA',
                    'listino_id',           v_matrice_listino_id,
                    'data_riferimento',     p_data_riferimento,
                    'categoria_cliente_id', v_categoria_cliente_id
                );
            esito_valori  := ARRAY[
                v_matrice_listino_id::text,
                p_data_riferimento::text
            ]::text[];
            RETURN NEXT;
            RETURN;
        END IF;

        v_listino_id := v_matrice_listino_id;

        -- Step 2-2: bundle PRIORITARIO (se padre_contesto fornito).
        IF p_articolo_padre_contesto IS NOT NULL THEN
            SELECT lrc.id, lrc.prezzo
              INTO v_bundle_riga_id, v_bundle_prezzo
              FROM vendite.listini_righe_componenti lrc
             WHERE lrc.listino_versione_id = v_listino_versione_id
               AND lrc.articolo_padre_id   = p_articolo_padre_contesto
               AND lrc.articolo_figlio_id  = p_articolo_id
               AND lrc.validita           @> p_data_riferimento
               AND lrc.attivo              = TRUE
             LIMIT 1;
            IF FOUND THEN
                v_prezzo_base   := v_bundle_prezzo;
                v_prezzo_finale := v_bundle_prezzo;
                v_tipo_var      := 'NESSUNA';
                v_valore_var    := NULL;
                v_origine       := 'LISTINO_BUNDLE';
                v_bundle_used   := TRUE;
            END IF;
        END IF;

        -- Step 2-3: fallback standalone (se bundle non usato).
        IF NOT v_bundle_used THEN
            SELECT lr.id, lr.prezzo
              INTO v_listino_riga_id, v_prezzo_base
              FROM vendite.listini_righe lr
             WHERE lr.listino_versione_id = v_listino_versione_id
               AND lr.articolo_id         = p_articolo_id
               AND lr.uom_id              = p_uom_id
               AND lr.attivo              = TRUE
             LIMIT 1;

            IF v_listino_riga_id IS NULL THEN
                esito_codice  := 'E_PREZZO_LISTINO_RIGA_NON_TROVATA';
                esito_context := v_ctx_base || jsonb_build_object(
                        'origine_stadio',          'CATEGORIA',
                        'bundle_tentato',          p_articolo_padre_contesto IS NOT NULL,
                        'articolo_padre_contesto', p_articolo_padre_contesto,
                        'categoria_cliente_id',    v_categoria_cliente_id,
                        'listino_id',              v_matrice_listino_id,
                        'articolo_id',             p_articolo_id,
                        'uom_id',                  p_uom_id,
                        'data_riferimento',        p_data_riferimento
                    );
                esito_valori  := ARRAY[
                    p_articolo_id::text,
                    p_uom_id::text,
                    v_matrice_listino_id::text,
                    p_data_riferimento::text
                ]::text[];
                RETURN NEXT;
                RETURN;
            END IF;

            IF v_matrice_tipo_var IS NOT NULL THEN
                v_prezzo_finale := CASE v_matrice_tipo_var
                    WHEN 'PERCENTUALE'  THEN v_prezzo_base * (1 + v_matrice_valore_var / 100.0)
                    WHEN 'VALORE_FISSO' THEN v_prezzo_base + v_matrice_valore_var
                END;
                v_tipo_var   := v_matrice_tipo_var;
                v_valore_var := v_matrice_valore_var;
            ELSE
                v_prezzo_finale := v_prezzo_base;
                v_tipo_var      := 'NESSUNA';
                v_valore_var    := NULL;
            END IF;

            v_origine := 'CATEGORIA';
        END IF;
    END IF;

    -- STADIO PROMO OVERLAY (non applicato in contesto bundle).
    IF v_partecipa_promo IS TRUE AND NOT v_bundle_used THEN
        SELECT pa.id, pa.tipo_variazione, pa.valore_variazione
          INTO v_promo_id, v_promo_tipo_var, v_promo_valore_var
          FROM vendite.promo_articoli pa
         WHERE pa.articolo_id = p_articolo_id
           AND pa.uom_id      = p_uom_id
           AND pa.validita   @> p_data_riferimento
           AND pa.attivo      = TRUE
         LIMIT 1;

        IF v_promo_id IS NOT NULL THEN
            v_prezzo_finale := CASE v_promo_tipo_var
                WHEN 'PERCENTUALE'  THEN v_prezzo_base * (1 + v_promo_valore_var / 100.0)
                WHEN 'VALORE_FISSO' THEN v_prezzo_base + v_promo_valore_var
                WHEN 'PREZZO_FISSO' THEN v_promo_valore_var
            END;
            v_tipo_var   := v_promo_tipo_var;
            v_valore_var := v_promo_valore_var;
            v_origine    := 'PROMO';
        END IF;
    END IF;

    -- Col contratto esplicito il prezzo del listino si porta alla periodicita'
    -- dell'ADESIONE del contratto (per il componente, quella del suo kit).
    -- Solo li': chi compra lo stesso articolo con un altro documento lo paga
    -- al prezzo del listino. prezzo_base_snapshot resta il prezzo del listino.
    IF p_contratto_id IS NOT NULL AND v_contr_tipo_eccezione IS NULL THEN
        SELECT vendite.fn_prezzo_listino_a_periodicita(
                   v_prezzo_finale, v_listino_versione_id, cr.articolo_id,
                   cr.periodicita, cr.tipo_erogazione, cr.fonte_quantita_attesa)
          INTO v_prezzo_convertito
          FROM vendite.contratti_righe cr
         WHERE cr.contratto_id   = p_contratto_id
           AND cr.articolo_id    = COALESCE(p_articolo_padre_contesto, p_articolo_id)
           AND cr.tipo_eccezione = 'ADESIONE'::vendite.tipo_eccezione_contratto
           AND cr.attivo;

        IF FOUND THEN
            v_prezzo_finale := v_prezzo_convertito;
        END IF;
    END IF;

    -- Proiezione finale.
    prezzo_finale                 := v_prezzo_finale;
    prezzo_base_snapshot          := v_prezzo_base;
    tipo_variazione_applicata     := v_tipo_var;
    valore_variazione_applicata   := v_valore_var;
    origine                       := v_origine;
    listino_id                    := v_listino_id;
    listino_versione_id           := v_listino_versione_id;
    listino_riga_id               := v_listino_riga_id;
    contratto_id                  := v_contratto_id;
    promo_id                      := v_promo_id;
    categoria_cliente_listino_id  := v_categoria_cli_listino_id;
    categoria_cliente_id_snapshot := v_snapshot_categoria;
    classe_utenza_id_snapshot     := v_snapshot_classe;
    tipo_eccezione                := v_contr_tipo_eccezione;

    -- Esito: risolto. I tre canali restano NULL — e' il valore che il
    -- guscio fn_resolve_prezzo_listino_v2 legge per decidere se sollevare.
    esito_codice                  := NULL;
    esito_context                 := NULL;
    esito_valori                  := NULL;

    RETURN NEXT;
END
$function$

COMMENT ON FUNCTION vendite.fn_resolve_prezzo_listino_v2_esito(p_articolo_id uuid, p_uom_id bigint, p_data_riferimento date, p_ba_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_classe_utenza_id integer, p_articolo_padre_contesto uuid, p_listino_versione_id_preferito bigint, p_contratto_id bigint)
IS 'Nucleo del resolver prezzi: lo stesso corpo di vendite.fn_resolve_prezzo_listino_v2, ma non solleva e non logga gli esiti «prezzo che non c''e''»: li ritorna in esito_codice, esito_context, esito_valori (NULL = risolto). Restano errori i due E_PARAMETRO_INVALIDO: un parametro sbagliato e'' un difetto del chiamante, un prezzo che non c''e'' e'' un esito. Esiste perche'' script.fn_log_error_only scrive via dblink fuori transazione: catturare l''eccezione nasconderebbe l''errore ma non la riga di log, una per tentativo. Chi vuole che il prezzo mancante sollevi chiama il guscio vendite.fn_resolve_prezzo_listino_v2, con la stessa firma e lo stesso RETURNS. Il contratto attivo per (ba, utility, data) lo sceglie vendite.fn_get_contratto_attivo, la stessa sede del risolutore IVA: prezzo e aliquota della stessa riga vengono dallo stesso contratto. Il percorso rapido (p_listino_versione_id_preferito) non da'' prezzi da una versione in bozza, lo stato iniziale del vocabolario config.stati_doc_listino_versioni: esito E_PREZZO_LISTINO_VERSIONE_BOZZA (valori: codice della versione, codice del listino), non un ripiego allo stadio successivo; gli altri rami prendono la versione da vendite.fn_listino_versione_in_vigore, che la bozza la esclude. Col contratto esplicito (p_contratto_id, in coda; alternativo alla versione preferita) il contratto non si cerca: si usa quello, in qualunque stato, purche'' del billing account chiesto; il prezzo del listino porta la sua variazione globale ed e'' convertito alla periodicita'' della sua ADESIONE a canone (vendite.fn_prezzo_listino_a_periodicita), mentre prezzo_base_snapshot resta quello del listino; un articolo che il listino del contratto non ha e'' un esito, non un ripiego sul listino di categoria. E'' la strada del lister dei canoni.';
```

</div>

---
{% include-markdown "signature-core.md" %}
