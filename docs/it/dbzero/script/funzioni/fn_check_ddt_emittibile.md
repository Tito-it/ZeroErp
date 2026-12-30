{% include-markdown "it/dbzero/script/manual/fn_check_ddt_emittibile.md" %}
# ⚙️ Funzione `fn_check_ddt_emittibile`

```sql
CREATE FUNCTION fn_check_ddt_emittibile(p_ddt vendite.ddt)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_ddt_emittibile(p_ddt vendite.ddt)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- rev 2026-11-03 (20261103-41, brief-db-addebito-trasporto-ordine §8.3, K-2/K-7/K-8):
--   due motivi nuovi sugli oneri di bolla — 1-bis E_DDT_EMISSIONE_SOLO_ONERI
--   (righe attive ma nessuna di merce) e 3-ter E_DDT_ONERE_NON_FATTURABILE
--   (un onere che non verrebbe mai fatturato).
-- rev 2026-10-20 (20261020-54, brief-db-grammatica-unica-documenti, 2d G-6):
--   l'ambito degli indirizzi DDT diventa DDT_VENDITA, il codice della
--   sorgente.


-- Scopo: elencare i motivi che impediscono l'emissione (EMESSO) di
--   un DDT. Funzione PURA (fn_check_*): non solleva, non scrive.
--   Consumatori: i 4 guard trigger di emissione (sollevano il
--   proprio codice) e script.fn_available_actions_ddt (espone
--   l'azione disabled + reason). Brief:
--   brief-db-guard-righe-avanzamento-stato §1a-bis (Rev 2).
--   rev 2026-09-24: il punto 5 (prezzo in attesa) passa al building
--   block script.fn_check_prezzi_autorizzati — PENDING E REJECTED, solo
--   componenti attivi (brief-db-preventivi-congelamento-pricing, D-6).
-- Ritorna: [] se emittibile; altrimenti array ordinato di
--   {codice, reason, reason_key, dettaglio}.
DECLARE
    v_motivi      jsonb := '[]'::jsonb;
    v_fatturabile boolean;
    v_richiede_cliente config.causali_trasporto.richiede_cliente%TYPE;
    v_causale_codice   config.causali_trasporto.codice%TYPE;
    v_riga_senza  vendite.ddt_righe.id%TYPE;
    v_riga_no_iva vendite.ddt_righe.id%TYPE;
    v_riga_no_iva_nr vendite.ddt_righe.riga_nr%TYPE;
    -- rev 2026-11-03: la riga-onere che non verrebbe fatturata, e il
    --   trigger di fatturazione dell'ordine sorgente di TESTATA.
    v_riga_onere     vendite.ddt_righe.id%TYPE;
    v_riga_onere_nr  vendite.ddt_righe.riga_nr%TYPE;
    v_trigger_testata vendite.ordini.fatturazione_trigger%TYPE;
    -- rev 2026-11-03 (T-3 bis): la riga di trasporto non dovuto e la
    --   modalita' di addebito che la rende tale.
    v_riga_trasporto     vendite.ddt_righe.id%TYPE;
    v_riga_trasporto_nr  vendite.ddt_righe.riga_nr%TYPE;
    v_modalita           config.modalita_addebito_trasporto.codice_interno%TYPE;
    v_modalita_descr     config.modalita_addebito_trasporto.descrizione%TYPE;
    v_presenti    integer[];
    v_mancanti    text[];
    v_soggetto_da_verificare anagrafiche.soggetti.id%TYPE;
BEGIN
    -- 1. STRUTTURA — zero righe attive = niente da trasportare (543).
    --    Il "DDT di solo trasporto" resta legittimo: quello e' righe
    --    SENZA PREZZO, non zero righe.
    IF NOT EXISTS (
        SELECT 1 FROM vendite.ddt_righe dr
         WHERE dr.ddt_id = p_ddt.id
           AND dr.attivo IS TRUE
    ) THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_DDT_EMISSIONE_SENZA_RIGHE',
            'reason',     'DOCUMENTO_SENZA_RIGHE',
            'reason_key', 'common.azione_reason.senza_righe',
            'dettaglio',  NULL);
    END IF;

    -- 1-bis. STRUTTURA — rev 2026-11-03 (K-2, decisione di Tid): righe
    --   attive, ma nessuna di MERCE. Una bolla di soli oneri non porta niente:
    --   un addebito senza merce si fa in commessa. «Merce» e' il BB
    --   script.fn_natura_e_merce sulla natura CONGELATA della riga; IS NOT
    --   FALSE: una natura sconosciuta conta come merce (il motivo non scatta).
    -- ⚠️ Codice suo e non una variante di 543: la frase e il rimedio sono
    --   diversi («aggiungi una riga» non dice nulla a chi ha gia' righe).
    IF EXISTS (
        SELECT 1 FROM vendite.ddt_righe dr
         WHERE dr.ddt_id = p_ddt.id
           AND dr.attivo IS TRUE
    ) AND NOT EXISTS (
        SELECT 1 FROM vendite.ddt_righe dr
         WHERE dr.ddt_id = p_ddt.id
           AND dr.attivo IS TRUE
           AND script.fn_natura_e_merce(dr.natura_vendita_id) IS NOT FALSE
    ) THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_DDT_EMISSIONE_SOLO_ONERI',
            'reason',     'DOCUMENTO_SOLO_ONERI',
            'reason_key', 'vendite.ddt.azione_reason.solo_oneri',
            'dettaglio',  NULL);
    END IF;

    -- 2. INTENTO — la causale dichiara se la merce che viaggia e'
    --    una vendita da fatturare o solo un trasporto (544, DL-28).
    --    In bozza il NULL resta legittimo: il vincolo e' qui, non
    --    sul salvataggio.
    IF p_ddt.causale_trasporto_id IS NULL THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_DDT_CAUSALE_OBBLIGATORIA',
            'reason',     'CAUSALE_MANCANTE',
            'reason_key', 'vendite.ddt.azione_reason.causale_mancante',
            'dettaglio',  NULL);
    ELSE
        -- 2-bis. CONTROPARTE — rev 2026-10-09 (brief-db-esecutivi-ba-coppia,
        --    D-2 e D-2-bis di Tid): una bolla che manda merce A UN CLIENTE
        --    porta il suo billing account, cioe' il cliente a grana fine
        --    (la fornitura). Lo dice la causale, per colonna di vocabolario
        --    (config.causali_trasporto.richiede_cliente), non per codice:
        --    si' vendita, omaggio, campionatura, conto visione; no
        --    trasferimento, conto lavoro, riparazione, reso a fornitore.
        -- ⚠️ Non e' un NOT NULL ne' un guard su INSERT: la causale, che
        --    decide, in bozza puo' non esserci ancora. Come per la causale
        --    (punto 2), il vincolo sta all'emissione.
        -- ⚠️ Prima del punto 3: la capability legge il PRIMO motivo, e
        --    una bolla senza cliente deve dire quello prima dei prezzi.
        -- La causale si legge UNA volta: serve al 2-bis e al 3.
        SELECT ct.fatturabile, ct.richiede_cliente, ct.codice
          INTO v_fatturabile, v_richiede_cliente, v_causale_codice
          FROM config.causali_trasporto ct
         WHERE ct.id = p_ddt.causale_trasporto_id;

        IF v_richiede_cliente AND p_ddt.billing_account_id IS NULL THEN
            v_motivi := v_motivi || jsonb_build_object(
                'codice',     'E_DDT_CLIENTE_OBBLIGATORIO',
                'reason',     'CLIENTE_MANCANTE',
                'reason_key', 'vendite.ddt.azione_reason.cliente_mancante',
                'dettaglio',  jsonb_build_object('causale', v_causale_codice));
        END IF;

        -- 3. DATI RIGA — causale fatturabile => ogni riga attiva deve
        --    avere prezzo RISOLVIBILE: proprio o ereditato dalla riga
        --    d'ordine via fulfillment (545). Stessa COALESCE del
        --    lister. NB: vw_ddt_righe_iva_base NON e' riusabile qui
        --    (filtra prezzo_unitario IS NOT NULL, perderebbe proprio
        --    le righe da esaminare).
        IF COALESCE(v_fatturabile, false) THEN
            SELECT dr.id INTO v_riga_senza
              FROM vendite.ddt_righe dr
              LEFT JOIN LATERAL (
                  SELECT or_r.prezzo_unitario
                    FROM vendite.ordini_righe_fulfillment ful
                    JOIN vendite.ordini_righe or_r ON or_r.id = ful.ordine_riga_id
                   WHERE ful.ddt_riga_id = dr.id
                   ORDER BY ful.id LIMIT 1
              ) src ON TRUE
             WHERE dr.ddt_id = p_ddt.id
               AND dr.attivo IS TRUE
               AND COALESCE(dr.prezzo_unitario, src.prezzo_unitario) IS NULL
             ORDER BY dr.id
             LIMIT 1;

            IF v_riga_senza IS NOT NULL THEN
                v_motivi := v_motivi || jsonb_build_object(
                    'codice',     'E_DDT_PREZZO_NON_RISOLVIBILE',
                    'reason',     'PREZZO_NON_RISOLVIBILE',
                    'reason_key', 'vendite.ddt.azione_reason.prezzo_non_risolvibile',
                    'dettaglio',  jsonb_build_object('riga_id', v_riga_senza));
            END IF;
        END IF;
    END IF;

    -- 3-bis. VALORE DELLA RIGA — una riga che porta un PREZZO porta
    --   anche l'ALIQUOTA. Decisione di Tid del 2026-08-28 (R4-ter del
    --   brief-db-ddt-riconsegna-eredita-testata): una riga di DDT senza
    --   iva_id e' «impossibile», e «impossibile» si traduce in NON
    --   EMITTIBILE — in bozza il NULL resta legittimo, come gia' per la
    --   causale al punto 2.
    --
    -- ⭐ IL DISCRIMINE E' IL PREZZO, NON LA CAUSALE, e per questo il
    --   controllo sta FUORI dal ramo `v_fatturabile`. Il punto 3 si
    --   condiziona sulla causale perche' un documento che non vende non
    --   deve avere un prezzo risolvibile; ma se un prezzo C'E' — e su un
    --   conto visione puo' esserci — la riga entra comunque in
    --   vendite.vw_ddt_righe_iva_base, che la causale non la guarda
    --   affatto. Il vincolo deve avere lo STESSO PERIMETRO del
    --   consumatore che protegge.
    --
    -- ⛔ COSA SUCCEDEVA SENZA, ed era silenzioso: vw_ddt_righe_iva_base
    --   filtra `prezzo_unitario IS NOT NULL` e NON filtra `iva_id`;
    --   vw_ddt_riepilogo_iva_dettaglio aggrega per (iva_id,
    --   aliquota_effettiva) e calcola con COALESCE(aliquota, 0). La riga
    --   produceva quindi un imponibile pieno con codice IVA vuoto e
    --   imposta zero, su un documento emesso e stampato.
    --
    -- ⚠️ Si guarda `dr.prezzo_unitario`, NON il COALESCE col
    --   fulfillment del punto 3, e non e' una svista: una riga dal
    --   prezzo solo DERIVATO non entra nella vista del riepilogo,
    --   quindi non ha il difetto — pretendere li' l'aliquota
    --   bloccherebbe un documento sano.
    --
    -- ⛔ Non si riusa vendite.fn_check_ddt_riga_richiede_prezzo:
    --   risponde a un'altra domanda («la riga appartiene a un documento
    --   che VENDE?»), che qui non si pone.
    --
    -- ⚠️ Nel dettaglio va l'id (per chi diagnostica) E il numero di riga
    --   (per la frase che legge una persona): sono due destinatari
    --   diversi.
    SELECT dr.id, dr.riga_nr INTO v_riga_no_iva, v_riga_no_iva_nr
      FROM vendite.ddt_righe dr
     WHERE dr.ddt_id = p_ddt.id
       AND dr.attivo IS TRUE
       AND dr.prezzo_unitario IS NOT NULL
       AND dr.iva_id IS NULL
     ORDER BY dr.riga_nr, dr.id
     LIMIT 1;

    IF v_riga_no_iva IS NOT NULL THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_DDT_RIGA_IVA_MANCANTE',
            'reason',     'RIGA_SENZA_ALIQUOTA',
            'reason_key', 'vendite.ddt.azione_reason.iva_mancante',
            'dettaglio',  jsonb_build_object('riga_id', v_riga_no_iva,
                                             'riga_nr', v_riga_no_iva_nr));
    END IF;

    -- 3-ter. L'ONERE CHE NON VERREBBE MAI FATTURATO — rev 2026-11-03
    --   (brief-db-addebito-trasporto-ordine §8.3, K-7, K-8; decisione di Tid:
    --   errore, non avviso — un addebito perso non lo vede nessuno). Due casi,
    --   un codice:
    --   (a) una riga-onere qualunque, anche copiata dall'ordine, su una bolla
    --       con causale NON fatturabile (K-8): la bolla non va in commessa
    --       (rank 2 della diagnosi del push). Stessa colonna del punto 3,
    --       config.causali_trasporto.fatturabile, letta una volta sopra;
    --       causale assente = gia' E_DDT_CAUSALE_OBBLIGATORIA, qui non scatta;
    --   (b) una riga-onere SENZA legame (scritta a mano) su una bolla il cui
    --       ordine sorgente di TESTATA fattura alla conferma: l'ordine e' gia'
    --       in commessa per conto suo, e la bolla non spinge (rank 6 della
    --       diagnosi, che per l'onere senza legame legge lo stesso trigger di
    --       testata). La copia dall'ordine ha il legame ed e' lecita: la
    --       fattura l'ordine (§7.2).
    -- ⚠️ All'emissione e non all'inserimento (K-7): nella copia la riga nasce
    --   PRIMA del suo legame, e un guard all'INSERT non distinguerebbe la copia
    --   dall'onere scritto a mano.
    -- ⚠️ Nel dettaglio l'id (per chi diagnostica) e il numero di riga (per la
    --   frase che legge una persona).
    -- rev 2026-11-03 (20261103-45, P-1): il trigger dell'ordine di testata
    --   dal BB, sede unica con la diagnosi del push.
    -- rev 2026-11-06 (20261106-26, giro 0.3): anche sorgente_id (lotto T).
    v_trigger_testata := vendite.fn_ddt_trigger_ordine_testata(
        p_ddt.sorgente_tipo_id, p_ddt.sorgente_uid, p_ddt.sorgente_id);

    SELECT dr.id, dr.riga_nr INTO v_riga_onere, v_riga_onere_nr
      FROM vendite.ddt_righe dr
     WHERE dr.ddt_id = p_ddt.id
       AND dr.attivo IS TRUE
       AND script.fn_natura_e_merce(dr.natura_vendita_id) IS FALSE
       AND (v_fatturabile IS FALSE
            OR (v_trigger_testata = 'CONFERMATO'
                AND NOT EXISTS (
                    SELECT 1 FROM vendite.ordini_righe_fulfillment ful
                     WHERE ful.ddt_riga_id = dr.id)))
     ORDER BY dr.riga_nr, dr.id
     LIMIT 1;

    IF v_riga_onere IS NOT NULL THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_DDT_ONERE_NON_FATTURABILE',
            'reason',     'ONERE_NON_FATTURABILE',
            'reason_key', 'vendite.ddt.azione_reason.onere_non_fatturabile',
            'dettaglio',  jsonb_build_object('riga_id', v_riga_onere,
                                             'riga_nr', v_riga_onere_nr));
    END IF;

    -- 3-quater. IL TRASPORTO CHE IL CLIENTE NON CI DEVE — rev 2026-11-03
    --   (20261103-47, brief-db-addebito-trasporto-ordine §10.2, T-3 bis di
    --   Tid): in porto ASSEGNATO il trasporto lo paga il destinatario al
    --   vettore, con addebito a TERZI un terzo. Un onere di causale
    --   TRASPORTO sulla bolla, scritto o copiato, lo farebbe pagare al
    --   cliente. FRANCO: nessuna regola (il mittente puo' rifatturarlo o no).
    -- ⚠️ Causale e modalita' per codice_interno, mai per id. La causale
    --   dall'articolo: qui serve il suo valore, non «e' un onere».
    SELECT dr.id, dr.riga_nr, ma.codice_interno, ma.descrizione
      INTO v_riga_trasporto, v_riga_trasporto_nr, v_modalita, v_modalita_descr
      FROM vendite.ddt_righe dr
      JOIN catalogo.articoli a ON a.id = dr.articolo_id
      JOIN config.causali_onere co ON co.id = a.causale_onere_id
      JOIN config.modalita_addebito_trasporto ma ON ma.id = p_ddt.modalita_addebito_trasporto_id
     WHERE dr.ddt_id = p_ddt.id
       AND dr.attivo IS TRUE
       AND co.codice_interno = 'TRASPORTO'
       AND ma.codice_interno IN ('ASSEGNATO', 'TERZI')
     ORDER BY dr.riga_nr, dr.id
     LIMIT 1;

    IF v_riga_trasporto IS NOT NULL THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_DDT_TRASPORTO_NON_DOVUTO',
            'reason',     'TRASPORTO_NON_DOVUTO',
            'reason_key', 'vendite.ddt.azione_reason.trasporto_non_dovuto',
            'dettaglio',  jsonb_build_object('riga_id',  v_riga_trasporto,
                                             'riga_nr',  v_riga_trasporto_nr,
                                             'modalita', v_modalita,
                                             'modalita_descrizione', v_modalita_descr));
    END IF;

    -- 4. TESTATA — indirizzi marcati obbligatori per l'ambito DDT.
    SELECT array_agg(di.tipo_indirizzo_id) INTO v_presenti
      FROM vendite.ddt_indirizzi di
     WHERE di.ddt_id = p_ddt.id;

    v_mancanti := script.fn_indirizzi_obbligatori_mancanti('DDT_VENDITA', v_presenti);

    IF array_length(v_mancanti, 1) IS NOT NULL THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_INDIRIZZO_DOC_OBBLIGATORIO',
            'reason',     'INDIRIZZI_MANCANTI',
            'reason_key', 'common.azione_reason.indirizzi_mancanti',
            'dettaglio',  jsonb_build_object('mancanti', to_jsonb(v_mancanti)));
    END IF;

    -- 4-bis. TESTATA — gli indirizzi d'anagrafica sono del cliente della
    --   bolla (rev 2026-10-11, brief-db-indirizzi-documento-seguono-il-
    --   cliente, D-3 di Tid). Il cliente si cambia in bozza: il trigger
    --   del cambio toglie le righe del cliente di prima e il guard di
    --   scrittura rifiuta quelle d'altri, ma l'emissione lo ricontrolla
    --   per chi ha scritto prima del guard o a guard spento, e per
    --   l'indirizzo che in anagrafica e' passato a un'altra fornitura.
    -- ⭐ Il predicato non sta qui: script.fn_check_indirizzi_documento_cliente
    --   (lo stesso del guard). Dopo gli indirizzi mancanti: prima si
    --   chiede che ci siano, poi che siano giusti.
    v_motivi := v_motivi
             || script.fn_check_indirizzi_documento_cliente('DDT_VENDITA', p_ddt.id);

    -- 5. COMPONENTI BoM CASO A — ma solo se il documento VENDE.
    --
    -- ⛔ La condizione e' nuova (2026-08-19, slice C del brief righe DDT senza
    --   prezzo) e senza di essa il kit in conto visione resterebbe bloccato
    --   proprio adesso che il resto della slice lo ha reso possibile:
    --   vendite.ddt_righe_componenti.prezzo_unitario e' diventato facoltativo
    --   (20260819-13), quindi il secondo controllo qui sotto — che fino a ieri
    --   era IRRAGGIUNGIBILE, perche' la colonna era NOT NULL su tutte e quattro
    --   le tabelle gemelle — da oggi scatta davvero. Se non lo si condiziona,
    --   ferma all'emissione ogni DDT con un kit non valorizzato, compresi
    --   quelli che non si fatturano.
    --
    -- ⭐ E' la stessa regola del punto 3, applicata un livello piu' sotto:
    --   padre e figli obbediscono alla stessa dichiarazione, la causale. Un
    --   prezzo in attesa di approvazione o non ancora messo non ha nulla da
    --   dire su un documento che non produce valore.
    --
    -- ⚠️ v_fatturabile e' valorizzato dal punto 2 e resta NULL quando la
    --   causale manca: in quel caso l'emissione e' gia' bloccata da
    --   E_DDT_CAUSALE_OBBLIGATORIA e questi due controlli non aggiungono nulla.
    IF COALESCE(v_fatturabile, false) THEN
        -- 5. COMPONENTI BoM CASO A — prezzo non autorizzato: in attesa di
        --   approvazione (PENDING) o rifiutato (REJECTED).
        -- ⭐ rev 2026-09-24: il predicato e' il building block
        --   script.fn_check_prezzi_autorizzati, comune ai cinque documenti
        --   di vendita. Qui resta la POLITICA: lo si chiede solo se il
        --   documento vende. Fino a questa revisione il controllo era
        --   scritto qui, guardava il solo PENDING e anche i componenti
        --   spenti, e sollevava E_COMPONENTE_PREZZO_PENDENTE — il codice
        --   del guard PER RIGA dei componenti, che resta suo.
        v_motivi := v_motivi
                 || script.fn_check_prezzi_autorizzati('vendite.ddt'::regclass, p_ddt.id);

        -- ...oppure non ancora valorizzato.
        IF EXISTS (
            SELECT 1 FROM vendite.ddt_righe dr
              JOIN vendite.ddt_righe_componenti drc ON drc.riga_ddt_id = dr.id
             WHERE dr.ddt_id = p_ddt.id
               AND drc.attivo = TRUE
               AND drc.prezzo_unitario IS NULL
        ) THEN
            v_motivi := v_motivi || jsonb_build_object(
                'codice',     'E_DOC_COMPONENTI_PENDING_VALORIZZAZIONE',
                'reason',     'COMPONENTI_NON_VALORIZZATI',
                'reason_key', 'vendite.ddt.azione_reason.componenti_non_valorizzati',
                'dettaglio',  NULL);
        END IF;
    END IF;

    -- 5-bis. IL CLIENTE DA VERIFICARE. La merce non parte verso un cliente che si
    --   e' iscritto da se' e che nessun operatore ha ancora controllato. Il
    --   soggetto e' quello del conto della bolla, dalla stessa porta del freno
    --   della fattura; senza conto non c'e' un soggetto, e il freno non scatta.
    v_soggetto_da_verificare :=
        anagrafiche.fn_soggetto_da_verificare_del_billing_account(p_ddt.billing_account_id);
    IF v_soggetto_da_verificare IS NOT NULL THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_DDT_SOGGETTO_DA_VERIFICARE',
            'reason',     'SOGGETTO_DA_VERIFICARE',
            'reason_key', 'vendite.ddt.azione_reason.soggetto_da_verificare',
            'dettaglio',  jsonb_build_object(
                              'soggetto_id',        v_soggetto_da_verificare,
                              'billing_account_id', p_ddt.billing_account_id));
    END IF;

    -- 5-ter. IL CLIENTE SOSPESO. A un cliente sospeso la merce parte solo dopo
    --   che un operatore ha confermato la vendita: sull'ordine, per la bolla
    --   nata da un ordine; sulla bolla, per quella che non ne ha.
    IF anagrafiche.fn_cliente_sospeso_del_billing_account(p_ddt.billing_account_id)
       AND NOT vendite.fn_ddt_vendita_confermata(p_ddt.id) THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_DDT_VENDITA_DA_CONFERMARE',
            'reason',     'VENDITA_DA_CONFERMARE',
            'reason_key', 'vendite.ddt.azione_reason.vendita_da_confermare',
            'dettaglio',  jsonb_build_object(
                              'billing_account_id', p_ddt.billing_account_id));
    END IF;

    -- 6. LA MERCE — rev 2026-09-28 (brief-db-magazzino-lotto-3-scarico-da-ddt,
    --   P-6): se la bolla muove merce, i motivi FISICI — magazzino, prelievi,
    --   posizione, disponibilita' — da script.fn_check_ddt_merce, accodati.
    --   Stanno in una check a se' perche' portano i `valori` della frase (li
    --   solleva il verbo vendite.fn_cambia_stato_ddt col primo motivo), mentre
    --   quelli sopra la frase la lasciano comporre ai guard. Ultimi:
    --   fn_available_actions_ddt legge il PRIMO motivo, e un documento a cui
    --   manca la causale o il prezzo deve dire quello prima di parlare di scaffali.
    v_motivi := v_motivi || script.fn_check_ddt_merce(p_ddt);

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_ddt_emittibile(p_ddt vendite.ddt)
IS 'I motivi che impediscono l''emissione (EMESSO) di una bolla. Pura: non solleva; [] se emittibile, altrimenti un array ordinato di {codice, reason, reason_key, dettaglio}, e l''ordine e'' il contratto (la capability legge il primo). 1) righe attive (543); 1-bis) almeno una riga di merce, E_DDT_EMISSIONE_SOLO_ONERI (un addebito senza merce si fa in commessa); 2) causale (544); 2-bis) il cliente, se la causale lo chiede (config.causali_trasporto.richiede_cliente): E_DDT_CLIENTE_OBBLIGATORIO; 3) prezzo risolvibile, se la causale e'' fatturabile (545); 3-bis) l''aliquota su ogni riga attiva con prezzo, E_DDT_RIGA_IVA_MANCANTE (il discrimine e'' il prezzo della riga, come in vw_ddt_righe_iva_base); 3-ter) la riga-onere che non verrebbe mai fatturata, E_DDT_ONERE_NON_FATTURABILE: qualunque onere su una causale non fatturabile, o un onere senza legame su una bolla il cui ordine di testata fattura alla conferma (il trigger da vendite.fn_ddt_trigger_ordine_testata, con la sorgente intera della bolla); 3-quater) il trasporto non dovuto, E_DDT_TRASPORTO_NON_DOVUTO: un articolo con causale onere TRASPORTO su una bolla con addebito ASSEGNATO o TERZI; 4) indirizzi obbligatori; 4-bis) indirizzi del cliente della bolla (script.fn_check_indirizzi_documento_cliente), E_INDIRIZZO_DOC_NON_DEL_CLIENTE; 5) se la causale vende, i prezzi dei componenti attivi di righe attive: non autorizzati (script.fn_check_prezzi_autorizzati: E_DOC_PREZZO_PENDENTE, E_DOC_PREZZO_RIFIUTATO) o non ancora messi (E_DOC_COMPONENTI_PENDING_VALORIZZAZIONE); 5-bis) il cliente da verificare: il soggetto del conto della bolla porta il segno da_verificare (anagrafiche.fn_soggetto_da_verificare_del_billing_account, la porta del freno della fattura), E_DDT_SOGGETTO_DA_VERIFICARE; senza conto non scatta; 5-ter) il cliente sospeso: il cliente del conto della bolla e'' sospeso (anagrafiche.fn_cliente_sospeso_del_billing_account) e la vendita non e'' confermata (vendite.fn_ddt_vendita_confermata), E_DDT_VENDITA_DA_CONFERMARE; valgono per ogni bolla, con un ordine o senza; 6) in coda, i motivi fisici di una bolla che muove merce (script.fn_check_ddt_merce). Li sollevano i guard della bolla (vendite.trgfn_ddt_guard_cliente_emissione, vendite.trgfn_ddt_guard_causale_emissione, trgfn_ddt_guard_indirizzi_obbligatori, trgfn_ddt_guard_transizione_approvazione) e il verbo vendite.fn_cambia_stato_ddt.';
```

</div>

---
{% include-markdown "signature-core.md" %}
