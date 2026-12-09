{% include-markdown "it/dbzero/vendite/manual/fn_genera_ddt_riconsegna.md" %}
# ⚙️ Funzione `fn_genera_ddt_riconsegna`

```sql
CREATE FUNCTION fn_genera_ddt_riconsegna(p_reso_id bigint, p_righe jsonb, p_data date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_genera_ddt_riconsegna(p_reso_id bigint, p_righe jsonb DEFAULT NULL::jsonb, p_data date DEFAULT script.fn_data_operativa())
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- rev 2026-11-27 (brief-db-revisione-anagrafiche §25.8.2, D-T8c-14 b): il vettore si
--   eredita solo se e' acceso, come causale, aspetto e modalita' di addebito.
-- rev 2026-11-25 (brief-db-porte-aperte-dalla-sola-guc §12, giro 11): SECURITY DEFINER,
--   il livello TUTTO sull'oggetto vendite.reso in prima riga (lo stesso dell'endpoint),
--   il perimetro del reso all'ingresso (prima lo dava la row security), la porta della
--   riconsegna spenta all'ingresso e aperta solo al proprietario.
-- rev 2026-11-14 (brief-db-stati-documento-dal-vocabolario, giro 6e): il reso si ri-spedisce dallo
--   stato di emissione (la colonna emissione), non dal codice CONFERMATO.
-- rev 2026-10-24 (20261024-16, brief-modello-documento-vendita N-1/P-2):
--   lo stato iniziale non si scrive piu' qui: lo mette il trigger della
--   nascita (script.trgfn_doc_stato_iniziale), letto dal vocabolario.
-- rev 2026-10-20 (20261020-56, brief-db-grammatica-unica-documenti, 2d G-6):
--   l'ambito degli indirizzi DDT diventa DDT_VENDITA, il codice della
--   sorgente; firma e RETURNS ancorati.
DECLARE
    v_stato          config.stati_doc_reso.codice_interno%TYPE;
    v_reso_uid       vendite.resi.uid%TYPE;
    v_new_ddt_id     vendite.ddt.id%TYPE;
    v_new_riga_id    vendite.ddt_righe.id%TYPE;
    v_qta_base       vendite.ddt_righe.quantita%TYPE;
    v_orig           RECORD;
    v_riga           RECORD;
    v_ord            RECORD;
    v_residuo_ric    vendite.resi_righe.quantita%TYPE;     -- residuo in base della riga di reso
    v_qta_ric        vendite.resi_righe.quantita%TYPE;     -- la parte che si rispedisce, in base
    v_qta_op         vendite.ddt_righe.qta_operativa%TYPE; -- la quantita' operativa della riga di bolla
    -- Le righe del reso e le righe di bolla nate da loro, nello stesso
    -- ordine: le coppie della copia delle note di riga.
    v_righe_reso     vendite.resi_righe.id%TYPE[] := '{}';
    v_righe_bolla    vendite.ddt_righe.id%TYPE[]  := '{}';
    -- integer nudo: un conteggio delle righe copiate, nessuna colonna dietro.
    v_n              integer := 0;
    v_prov_tipo_id   vendite.ddt_righe.sorgente_tipo_id%TYPE;
    v_prov_id        vendite.ddt_righe.sorgente_id%TYPE;
    v_prov_uid       vendite.ddt_righe.sorgente_uid%TYPE;
    v_utente         config.user_emittenti_fiscali.auth_user_id%TYPE;
BEGIN
    -- 0) Il permesso, prima di ogni altra cosa; e la porta spenta.
    --    SECURITY DEFINER: il verbo gira come proprietario, fuori dalla row
    --    security. Chiede il livello che l'endpoint controlla gia': TUTTO
    --    sull'oggetto vendite.reso, con la ricaduta sull'area se l'oggetto non
    --    ha un livello suo (script.fn_guard_livello, la stessa risoluzione del
    --    backend), cosi' chi arriva dal backend non riceve un rifiuto nuovo.
    --    La GUC della porta la scrive solo il verbo: quella che il chiamante
    --    avesse acceso si spegne qui.
    v_utente := script.fn_utente_di_sessione('vendite.fn_genera_ddt_riconsegna');
    PERFORM script.fn_guard_livello(v_utente, 'vendite', 'reso', 'TUTTO');

    PERFORM set_config('zeroerp.ddt_riconsegna', '', true);

    -- 1) Guard input.
    IF p_reso_id IS NULL OR p_reso_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_genera_ddt_riconsegna','E_VALIDAZIONE',
            jsonb_build_object('p_reso_id', p_reso_id),
            NULL::uuid, 'p_reso_id deve essere > 0');
    END IF;

    -- 2) Reso emesso (la colonna emissione del suo stato: la conferma) +
    --    testata origine (DDT sorgente).
    --    rev 2026-08-28 (Fase A): si legge anche il blocco
    --    «relazione» — le colonne che dicono CON CHI e PERCHE'
    --    la merce si muove. Sono le stesse per il viaggio di
    --    andata e per la ri-consegna, perche' e' la stessa
    --    relazione commerciale eseguita una seconda volta.
    --
    -- ⚠️ I quattro LEFT JOIN filtrati su attivo NON sono decorativi:
    --    le colonne corrispondenti su vendite.ddt hanno un trigger
    --    dbops.trgfn_child_requires_active_parent (causale, aspetto,
    --    modalita' di addebito) o il guard del vettore acceso
    --    (vendite.trgfn_ddt_guard_vettore_attivo). Ereditare un
    --    elemento RITIRATO DOPO farebbe FALLIRE la generazione
    --    della ri-consegna. Filtrando su `attivo` la colonna
    --    resta NULL — cioe' lo stato di prima di questa rev — e
    --    il documento si genera lo stesso. Un'eredita' che puo'
    --    impedire di generare e' un guasto nuovo, non una
    --    comodita'.
    --
    -- ⚠️ La bolla d'origine sta in resi.sorgente_id (la bolla
    --    ha chiave id; il tipo DDT_VENDITA lo fa valere
    --    vendite.trgfn_resi_guard_cliente_ddt). Il LEFT JOIN
    --    resta: una bolla che manca lascia v_orig.* tutto NULL
    --    e NON si solleva, i guard dell'emissione fanno gia' il
    --    loro mestiere.
    SELECT sdr.codice_interno AS stato,
           sdr.emissione      AS emissione,
           r.uid AS reso_uid,
           r.emittente_fiscale_id AS reso_emittente_fiscale_id,
           d.id  AS ddt_origine_id,
           d.destinatario_soggetto_ruolo_id, d.billing_account_id,
           d.utility_id, d.valuta_id, d.emittente_fiscale_id,
           ct.id AS causale_trasporto_id,
           ab.id AS aspetto_bene_id,
           ma.id AS modalita_addebito_trasporto_id,
           d.mittente_soggetto_ruolo_id,
           vt.soggetto_ruolo_id AS vettore_soggetto_ruolo_id,
           d.fatturazione_immediata
      INTO v_orig
      FROM vendite.resi r
      JOIN config.stati_doc_reso sdr ON sdr.id = r.stato_doc_reso_id
      LEFT JOIN vendite.ddt d ON d.id = r.sorgente_id
      LEFT JOIN config.causali_trasporto ct
             ON ct.id = d.causale_trasporto_id AND ct.attivo IS TRUE
      LEFT JOIN config.aspetti_beni ab
             ON ab.id = d.aspetto_bene_id AND ab.attivo IS TRUE
      LEFT JOIN config.modalita_addebito_trasporto ma
             ON ma.id = d.modalita_addebito_trasporto_id AND ma.attivo IS TRUE
      -- Il vettore spento non si eredita: la riconsegna nasce in bozza
      -- col vettore vuoto, e l'operatore lo sceglie li'.
      LEFT JOIN anagrafiche.vettori vt
             ON vt.soggetto_ruolo_id = d.vettore_soggetto_ruolo_id AND vt.attivo IS TRUE
     WHERE r.id = p_reso_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_genera_ddt_riconsegna','E_RESO_NOT_FOUND',
            jsonb_build_object('reso_id', p_reso_id),
            NULL::uuid, p_reso_id::text);
    END IF;

    -- 2-bis) Il perimetro, una volta, sull'oggetto padre.
    --    Il reso dev'essere di un emittente di chi agisce: e' la regola che la
    --    row security di vendite.resi faceva valere quando il verbo girava come
    --    l'app, con la stessa risposta (fuori perimetro il reso «non c'e'»,
    --    prima di dire il suo stato). Tutto il resto discende dal reso: le sue
    --    righe, le righe della bolla d'origine, gli ordini. La bolla nuova prende
    --    l'emittente dalla bolla d'origine, e la rete sotto resta:
    --    script.trgfn_guard_emittente_scope su vendite.ddt la giudica
    --    sull'utente di sessione, anche dentro una DEFINER.
    IF NOT COALESCE(script.fn_check_user_emittente_scope(
                        v_utente, v_orig.reso_emittente_fiscale_id), false) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_genera_ddt_riconsegna','E_RESO_NOT_FOUND',
            jsonb_build_object('reso_id', p_reso_id, 'fuori_perimetro', true),
            NULL::uuid, p_reso_id::text);
    END IF;

    IF v_orig.emissione IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_genera_ddt_riconsegna','E_RESO_NON_CONFERMATO',
            jsonb_build_object('reso_id', p_reso_id, 'stato', v_orig.stato),
            NULL::uuid, p_reso_id::text, v_orig.stato);
    END IF;

    -- 3) La provenienza della bolla e delle sue righe: il reso (D-4), con la chiave
    --    per il key_selector del tipo (script.fn_sorgente_provenienza). Una volta sola;
    --    la riga ci aggiunge sorgente_riga. L'ordine da cui la merce era partita resta
    --    nel fulfillment, e la sua corsia di fatturazione la trova
    --    vendite.fn_ddt_trigger_ordine_testata.
    SELECT p.sorgente_tipo_id, p.sorgente_id, p.sorgente_uid
      INTO v_prov_tipo_id, v_prov_id, v_prov_uid
      FROM script.fn_sorgente_provenienza('RESO_VENDITA', p_reso_id::text) p;

    -- 4) Nuovo DDT DRAFT (lo stato lo mette trg_ddt_a05_stato_iniziale_ins).
    --    Denormalizzati dal DDT origine (normalize
    --    COALESCE li preserva). La sorgente e' il reso.
    --
    -- ⭐ rev 2026-08-28 (Fase A, R1+R5): si eredita il blocco
    --    «relazione». Il gemello fn_genera_ddt_da_ordine parte
    --    da un ORDINE — che un blocco trasporto non ce l'ha
    --    proprio — e ciononostante fa cascadere gli indirizzi;
    --    qui si parte da un DDT, cioe' dall'unico documento che
    --    quel blocco ce l'ha TUTTO. Non era un caso di nicchia:
    --    era la stessa regola scritta in un posto e non
    --    nell'altro.
    --
    -- ⛔ COSA NON SI COPIA, ED E' DELIBERATO. Qui sotto NON
    --    compaiono, e nessuno le rimetta senza aver letto il
    --    perche':
    --      num_colli, peso_lordo, peso_netto, volume
    --        -> sbagliati PER COSTRUZIONE, non «stantii»: la
    --           ri-consegna porta un SOTTOINSIEME delle righe e
    --           su quelle una FRAZIONE della quantita' (il
    --           residuo di fn_resi_riga_residuo_riconsegna). Un
    --           peso copiato e' il peso di un collo che non e'
    --           quello che parte.
    --      targa, autista
    --        -> il mezzo e la persona di un viaggio GIA'
    --           AVVENUTO. Sono una misura, non una scelta.
    --      data_ora_partenza, data_ora_consegna_prev
    --        -> date di un viaggio concluso, su un documento
    --           che nasce in DRAFT.
    --      tracking_code
    --        -> il peggiore: punterebbe il cliente al COLLO
    --           PRECEDENTE. Un codice di tracciamento copiato
    --           non e' un campo vuoto, e' un'informazione
    --           sbagliata data a un terzo.
    --    Il criterio, in una riga: EREDITA CIO' CHE E' UNA
    --    SCELTA, NON CIO' CHE E' UNA MISURA.
    --
    -- ⚠️ fatturazione_immediata e' NOT NULL DEFAULT false: il
    --    COALESCE serve per il caso in cui la testata d'origine
    --    non sia stata trovata. Non e' un cancello sulla doppia
    --    fatturazione — quella e' gia' impedita a monte da
    --    vw_partite_merce/fn_list_ddt_da_pushare — e' una
    --    corsia di instradamento, cioe' un patto commerciale
    --    come le altre colonne di questo blocco.
    INSERT INTO vendite.ddt (
        data, destinatario_soggetto_ruolo_id,
        sorgente_tipo_id, sorgente_id, sorgente_uid, billing_account_id,
        utility_id, valuta_id, emittente_fiscale_id,
        causale_trasporto_id, aspetto_bene_id,
        modalita_addebito_trasporto_id,
        mittente_soggetto_ruolo_id, vettore_soggetto_ruolo_id,
        fatturazione_immediata)
    VALUES (
        COALESCE(p_data, (SELECT script.fn_data_operativa())),
        v_orig.destinatario_soggetto_ruolo_id,
        v_prov_tipo_id, v_prov_id, v_prov_uid, v_orig.billing_account_id,
        v_orig.utility_id, v_orig.valuta_id, v_orig.emittente_fiscale_id,
        v_orig.causale_trasporto_id, v_orig.aspetto_bene_id,
        v_orig.modalita_addebito_trasporto_id,
        v_orig.mittente_soggetto_ruolo_id, v_orig.vettore_soggetto_ruolo_id,
        COALESCE(v_orig.fatturazione_immediata, false))
    RETURNING id INTO v_new_ddt_id;

    -- 4-bis) Cascata indirizzi (R2): copia 1:1 gli snapshot del
    --   DDT d'origine, filtrati sui tipi ammessi in ambito DDT.
    --   origine_* propagati; idempotente (uno-per-tipo).
    --   Modellata sul passo 4-bis di fn_genera_ddt_da_ordine.
    --
    -- ⭐ E' il pezzo che oggi BLOCCA l'emissione: senza
    --   indirizzi, trgfn_ddt_guard_indirizzi_obbligatori alza
    --   E_INDIRIZZO_DOC_OBBLIGATORIO su un documento che il
    --   database ha generato da se'.
    --
    -- ⚠️ Il filtro su config.tipi_indirizzi_allowed SEMBRA
    --   ridondante — le righe di ddt_indirizzi sono gia'
    --   passate da trgfn_tipi_indirizzi_only_allowed('DDT_VENDITA') — e
    --   non lo e': un tipo RITIRATO DOPO resterebbe sulle righe
    --   vecchie e farebbe fallire questo INSERT contro lo
    --   stesso trigger. E' cio' che rende la copia tollerante
    --   al ritiro di un tipo.
    --
    -- ⚠️ Se la testata d'origine non e' stata trovata,
    --   v_orig.ddt_origine_id e' NULL e questa INSERT non
    --   inserisce niente: nessun ramo condizionale da
    --   mantenere.
    INSERT INTO vendite.ddt_indirizzi (
        ddt_id, tipo_indirizzo_id, snapshot,
        origine_indirizzo_id, origine_soggetto_ruolo_id)
    SELECT v_new_ddt_id, di.tipo_indirizzo_id, di.snapshot,
           di.origine_indirizzo_id, di.origine_soggetto_ruolo_id
      FROM vendite.ddt_indirizzi di
      JOIN config.tipi_indirizzi_allowed a
        ON a.tipo_indirizzo_id = di.tipo_indirizzo_id
       AND a.ambito = 'DDT_VENDITA'
       AND a.attivo IS TRUE
     WHERE di.ddt_id = v_orig.ddt_origine_id
    ON CONFLICT (ddt_id, tipo_indirizzo_id) DO NOTHING;

    -- 5) Righe ri-consegna con copertura residua.
    --    rev 2026-07-26: il residuo viene dall'helper UNICO
    --    fn_resi_riga_residuo_riconsegna, che sottrae anche le
    --    RINUNCE. Cosi' la quota dichiarata definitiva non e' piu'
    --    ri-spedibile: la richiesta viene troncata dal LEAST, e se
    --    tutto e' rinunciato la riga si salta (CONTINUE) fino a
    --    E_RESO_NESSUNA_RICONSEGNA_PENDENTE.
    --
    -- ⭐ rev 2026-08-28 (Fase A, R4+R4-quater): si legge anche
    --    il VALORE dalla riga di DDT d'origine.
    --    vendite.resi_righe.ddt_riga_id e' NOT NULL, quindi la
    --    sorgente c'e' sempre — a un salto solo, ed e' la
    --    stessa relazione da cui gia' arrivano articolo,
    --    descrizione e UoM.
    -- ⚠️ NON e' resi_righe la sorgente del valore: quella
    --    tabella il prezzo NON ce l'ha (articolo, descrizione,
    --    quantita', UoM, tipo, motivo — nessuna colonna di
    --    valore). Il reso e' uno snapshot di QUANTITA', non di
    --    VALORE. Chi cercasse il prezzo li' concluderebbe che
    --    «non c'e'», mentre sta sulla riga a monte.
    -- ⚠️ src_iva_id passa da un LEFT JOIN su config.iva
    --    filtrato su `attivo`, per la stessa ragione del passo
    --    2: vendite.ddt_righe ha un require_active_parent su
    --    iva_id, e un'aliquota ritirata farebbe fallire
    --    l'INSERT invece di lasciare il campo da scegliere.
    -- ⭐ rev 2026-10-13 (20261013-43, A-6): la porta della riconsegna. Il
    --    guard delle regole sull'articolo (script.trgfn_righe_guard_articolo_ammesso)
    --    esenta le righe di questo reso: si restituisce cio' che e' uscito,
    --    anche se l'articolo nel frattempo e' diventato solo componente. Si
    --    chiude subito dopo il ciclo.
    -- ⛔ rev 2026-11-25 (giro 11): la porta apre solo al proprietario della
    --    tabella, cioe' qui dentro. In errore la riporta indietro l'annullamento
    --    della (sotto)transazione: una GUC locale segue il rollback, e non
    --    serve un blocco EXCEPTION che la svuoti.
    PERFORM set_config('zeroerp.ddt_riconsegna', p_reso_id::text, true);
    FOR v_riga IN
        SELECT rr.id AS resi_riga_id, rr.articolo_id, rr.descrizione,
               rr.uom_operativa_id, COALESCE(rr.factor_to_base, 1) AS factor,
               rr.quantita AS qta_resa, rr.ordine_riga_id,
               dr_src.natura_vendita_id   AS src_natura_vendita_id,
               dr_src.prezzo_unitario     AS src_prezzo_unitario,
               dr_src.sconto_percentuale  AS src_sconto_percentuale,
               -- La provenienza del prezzo della bolla d'origine (R-4).
               dr_src.origine_prezzo          AS src_origine_prezzo,
               dr_src.listino_versione_id     AS src_listino_versione_id,
               dr_src.listino_riga_id         AS src_listino_riga_id,
               dr_src.prezzo_resolver_context AS src_prezzo_resolver_context,
               iva_src.id                 AS src_iva_id,
               vendite.fn_resi_riga_residuo_riconsegna(rr.id) AS residuo_ric,
               (SELECT (e->>'qta')::numeric
                  FROM jsonb_array_elements(COALESCE(p_righe,'[]'::jsonb)) e
                 WHERE (e->>'resi_riga_id')::bigint = rr.id
                 LIMIT 1) AS qta_richiesta
          FROM vendite.resi_righe rr
          JOIN config.tipi_reso tr ON tr.id = rr.tipo_reso_id
          JOIN vendite.ddt_righe dr_src ON dr_src.id = rr.ddt_riga_id
          LEFT JOIN config.iva iva_src
                 ON iva_src.id = dr_src.iva_id AND iva_src.attivo IS TRUE
         WHERE rr.reso_id = p_reso_id
           AND rr.attivo IS TRUE
           AND tr.riapre_residuo IS TRUE
           AND (p_righe IS NULL OR rr.id IN (
                 SELECT (e->>'resi_riga_id')::bigint
                   FROM jsonb_array_elements(p_righe) e))
         ORDER BY rr.riga_nr, rr.id
    LOOP
        v_residuo_ric := v_riga.residuo_ric;   -- base, al netto di ric+rin
        IF v_residuo_ric <= 0 THEN
            CONTINUE;  -- gia' ri-consegnata o interamente rinunciata
        END IF;

        IF p_righe IS NOT NULL THEN
            v_qta_ric := LEAST(COALESCE(v_riga.qta_richiesta, 0), v_residuo_ric);
        ELSE
            v_qta_ric := v_residuo_ric;
        END IF;
        IF v_qta_ric IS NULL OR v_qta_ric <= 0 THEN
            CONTINUE;
        END IF;

        v_qta_op := v_qta_ric / v_riga.factor;

        -- Riga DDT (qta_operativa -> quantita via qta_from_operativa).
        --
        -- ⛔ IL VALORE SI SCRIVE SOLO NELLO STANDALONE, e la
        --    lettura sopra invece si fa sempre. Nell'ORDER-BACKED
        --    il prezzo si risale a ordini_righe_fulfillment al
        --    momento della lettura — e' il COALESCE di
        --    fn_list_ddt_da_pushare, lo stesso che fa il punto 3
        --    di script.fn_check_ddt_emittibile. Copiarlo qui
        --    creerebbe una SECONDA copia di un numero che ha gia'
        --    una sorgente, e le due divergono al primo cambio di
        --    prezzo sull'ordine.
        --    ⚠️ Nello STANDALONE quel secondo termine non esiste
        --    (il passo 5 non scrive nessun fulfillment), quindi
        --    senza questa copia la riga non ha NIENTE da cui
        --    ereditare e il documento non si emette.
        --
        -- ⚠️ iva_id: la copia e' una MISURA DI ATTESA, non la
        --    sede. Con il risolutore IVA la riga prendera'
        --    l'aliquota DA LI', come ogni altra riga — il
        --    documento a monte proietta, la fattura decide —
        --    e QUESTA COPIA VA TOLTA, o saranno due meccanismi
        --    per lo stesso campo. Finche' il risolutore non
        --    c'e', copiarla e' meglio del NULL: una riga con
        --    prezzo e senza aliquota entra in
        --    vw_ddt_righe_iva_base (che filtra il prezzo e NON
        --    l'aliquota) e produce una riga di riepilogo con
        --    imponibile pieno, codice IVA vuoto e imposta zero.
        INSERT INTO vendite.ddt_righe (
            ddt_id, articolo_id, descrizione,
            prezzo_unitario, sconto_percentuale, iva_id,
            qta_operativa, uom_operativa_id, factor_to_base,
            natura_vendita_id,
            origine_prezzo, listino_versione_id, listino_riga_id, prezzo_resolver_context,
            sorgente_tipo_id, sorgente_id, sorgente_uid, sorgente_riga)
        VALUES (
            v_new_ddt_id, v_riga.articolo_id, v_riga.descrizione,
            CASE WHEN v_riga.ordine_riga_id IS NULL
                 THEN v_riga.src_prezzo_unitario END,
            CASE WHEN v_riga.ordine_riga_id IS NULL
                 THEN v_riga.src_sconto_percentuale END,
            CASE WHEN v_riga.ordine_riga_id IS NULL
                 THEN v_riga.src_iva_id END,
            v_qta_op, v_riga.uom_operativa_id, v_riga.factor,
            -- La natura della riga di bolla d'origine (A-4, A-6): si
            -- restituisce cio' che e' uscito.
            v_riga.src_natura_vendita_id,
            -- La provenienza, come il prezzo: solo senza ordine (R-4).
            CASE WHEN v_riga.ordine_riga_id IS NULL THEN v_riga.src_origine_prezzo END,
            CASE WHEN v_riga.ordine_riga_id IS NULL THEN v_riga.src_listino_versione_id END,
            CASE WHEN v_riga.ordine_riga_id IS NULL THEN v_riga.src_listino_riga_id END,
            CASE WHEN v_riga.ordine_riga_id IS NULL THEN v_riga.src_prezzo_resolver_context END,
            -- La provenienza (D-4): il reso e la riga del reso. Il legame con
            -- l'ordine, se c'e', resta nel fulfillment.
            v_prov_tipo_id, v_prov_id, v_prov_uid, v_riga.resi_riga_id)
        RETURNING id, quantita INTO v_new_riga_id, v_qta_base;

        v_righe_reso  := v_righe_reso  || v_riga.resi_riga_id;
        v_righe_bolla := v_righe_bolla || v_new_riga_id;

        -- Aggancio duro: ponte reso -> riga DDT (chiude la coda).
        INSERT INTO vendite.resi_righe_riconsegne (
            resi_riga_id, ddt_riga_id, qta)
        VALUES (v_riga.resi_riga_id, v_new_riga_id, v_qta_base);

        -- Order-backed: fulfillment -> chiude il residuo ordine
        --   (guard reso-aware). Standalone -> nessun fulfillment.
        IF v_riga.ordine_riga_id IS NOT NULL THEN
            INSERT INTO vendite.ordini_righe_fulfillment (
                ordine_riga_id, ddt_riga_id, qta_evasa)
            VALUES (v_riga.ordine_riga_id, v_new_riga_id, v_qta_base);
        END IF;

        v_n := v_n + 1;
    END LOOP;
    PERFORM set_config('zeroerp.ddt_riconsegna', '', true);

    -- 5-bis) Le note di riga del reso sulle righe della bolla, col loro flag
    --    di stampa (D-RD-14): il building block delle note di riga. Da
    --    proprietario, come il resto: il perimetro l'ha giudicato l'ingresso.
    PERFORM script.fn_note_righe_copia(
        p_note                 => 'vendite.note'::regclass,
        p_tipo_origine         => 'RESO_VENDITA',
        p_righe_origine        => v_righe_reso,
        p_tipo_destinazione    => 'DDT_VENDITA',
        p_testata_destinazione => v_new_ddt_id,
        p_righe_destinazione   => v_righe_bolla,
        p_una_volta            => false);

    -- 6) Nessuna ri-consegna pendente -> errore (rollback testata orfana).
    IF v_n = 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_genera_ddt_riconsegna','E_RESO_NESSUNA_RICONSEGNA_PENDENTE',
            jsonb_build_object('reso_id', p_reso_id, 'righe', p_righe),
            NULL::uuid, p_reso_id::text);
    END IF;

    -- 7) Ri-proiezione stato ordine per gli ordini coinvolti: il
    --    fulfillment appena creato ha chiuso (in tutto o in parte)
    --    il residuo riaperto dal reso -> allinea lo stato ordine.
    FOR v_ord IN
        SELECT DISTINCT orr.ordine_id
          FROM vendite.resi_righe rr
          JOIN vendite.ordini_righe orr ON orr.id = rr.ordine_riga_id
         WHERE rr.reso_id = p_reso_id
           AND rr.ordine_riga_id IS NOT NULL
    LOOP
        -- ⭐ rev 2026-10-11: la proiezione e' il building block
        --    vendite.fn_ordine_proietta_stato_evasione (brief-db-ddt-righe-evase-dall-ordine).
        PERFORM vendite.fn_ordine_proietta_stato_evasione(v_ord.ordine_id);
    END LOOP;

    RETURN v_new_ddt_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_genera_ddt_riconsegna(p_reso_id bigint, p_righe jsonb, p_data date)
IS 'Madre della ri-spedizione di un reso emesso (lo stato del reso ha la colonna emissione di config.stati_doc_reso; altrimenti E_RESO_NON_CONFERMATO, la porta di vendite.fn_chiudi_riconsegna_reso, vendite.fn_riapri_riconsegna_reso e di can_riconsegna nella capability): una bolla nuova, nello stato iniziale del suo vocabolario, legata all''ordine (order-backed) o senza ordine (standalone). La provenienza e'' il reso, per la testata e per ogni riga: RESO_VENDITA con la chiave del reso da script.fn_sorgente_provenienza, e sulla riga in sorgente_riga la riga del reso. Il legame con l''ordine resta nel fulfillment, e la corsia di fatturazione dell''ordine la trova vendite.fn_ddt_trigger_ordine_testata. Per ogni riga del reso con un residuo da riconsegnare (vendite.fn_resi_riga_residuo_riconsegna, al netto di riconsegne e rinunce; p_righe [{resi_riga_id, qta}], NULL = tutto il residuo) scrive la riga di bolla, il ponte vendite.resi_righe_riconsegne e, se order-backed, il fulfillment che richiude il residuo dell''ordine. La bolla d''origine del reso si legge da resi.sorgente_id (la bolla ha chiave id). Eredita dalla bolla d''origine le scelte (causale, aspetto, modalita'' di addebito, mittente, vettore, fatturazione_immediata) e gli indirizzi di ambito DDT_VENDITA, non le misure del viaggio (colli, pesi, volume, targa, autista, date, tracking). Ogni eredita'' di catalogo, e il vettore, passa da un LEFT JOIN filtrato su attivo: un elemento ritirato o un vettore spento lascia il campo vuoto invece di far fallire la generazione, e il vettore lo si sceglie sulla bozza. Nel solo ramo standalone copia prezzo, sconto e aliquota dalla riga della bolla d''origine; nell''order-backed il valore lo risale vendite.fn_list_ddt_da_pushare dal fulfillment. La riga porta la natura della riga resa. Le note di riga del reso passano sulle righe della bolla, col loro flag di stampa (script.fn_note_righe_copia); la posizione sulla bolla la assegna il database in coda, nell''ordine delle righe del reso. Mentre scrive le righe accende la porta zeroerp.ddt_riconsegna (l''id del reso), con cui il guard delle regole sull''articolo esenta gli articoli del reso, e che apre solo al proprietario della tabella; la spegne all''ingresso e la richiude subito dopo le righe. Lo stato dell''ordine lo proietta vendite.fn_ordine_proietta_stato_evasione. SECURITY DEFINER: in prima riga chiede all''utente di sessione il livello TUTTO sull''oggetto vendite.reso, con la ricaduta sull''area vendite se l''oggetto non ha un livello suo (script.fn_guard_livello: E_PERMESSO_NEGATO), lo stesso che l''endpoint controlla. Gira fuori dalla row security e rimette il perimetro all''ingresso, sul reso: un reso di un emittente fuori dal perimetro di chi agisce non c''e'' (E_RESO_NOT_FOUND, la stessa risposta di un reso inesistente), prima di dire il suo stato. Il resto discende dal reso; la bolla nuova la giudica anche il guard di scope di vendite.ddt.';
```

</div>

---
{% include-markdown "signature-core.md" %}
