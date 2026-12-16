{% include-markdown "it/dbzero/vendite/manual/fn_sync_contabili_fondo_fattura.md" %}
# ⚙️ Funzione `fn_sync_contabili_fondo_fattura`

```sql
CREATE FUNCTION fn_sync_contabili_fondo_fattura(p_fattura_figlia_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_sync_contabili_fondo_fattura(p_fattura_figlia_id bigint)
 RETURNS TABLE(inserted_righe integer, updated_righe integer, annullati_source integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_centro_fondo_id  pagamenti.centri_riscossione.id%TYPE;
    v_stato_contabile_codice pagamenti.vendite_contabili_stati.codice_interno%TYPE := 'VALIDATA';
    v_stato_riga_id    pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_inserted INTEGER := 0;
    v_updated  INTEGER := 0;
    v_annullati INTEGER := 0;
    v_riga_id      pagamenti.vendite_contabili_righe.id%TYPE;
    v_riga_stato_id   pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_riga_stato      pagamenti.vendite_contabili_righe_stati.codice_interno%TYPE;
    v_contabile_id pagamenti.vendite_contabili.id%TYPE;
    v_lotto_id     vendite.fatturazione_lotti.id%TYPE;
    v_data_valuta  pagamenti.vendite_contabili_righe.data_valuta%TYPE;
    v_saldo_effettivo vendite.fatture.totale_a_pagare%TYPE;
    v_figlia_congelata config.stati_doc_fiscale.congela_fiscale%TYPE;
    r RECORD;
    v_utente          config.user_override_aree.auth_user_id%TYPE;
    v_emittente_fiscale_id anagrafiche.emittenti_fiscali.id%TYPE;
    -- Le GUC di porta del chiamante, da rimettere all'uscita: testo,
    -- non il riflesso di una colonna.
    v_guc_delete_riga text := current_setting('zeroerp.allow_contabile_riga_delete_override', true);
    v_guc_reset_lotto text := current_setting('zeroerp.maintenance_reset_lotto_draft', true);
BEGIN
    -- =========================================================
    -- La conseguenza del ricalcolo della fattura figlia: scrive la
    -- distinta del fondo, le sue righe e il legame col lotto, che
    -- l'app non scrive. Gira come proprietario e non chiede un
    -- permesso: il gesto e' il ricalcolo, che ha la sua porta.
    -- Fuori dalla row security, il perimetro lo rimette qui, una
    -- volta, sulla fattura figlia (passo 0-bis).
    -- =========================================================
    v_utente := script.fn_utente_di_sessione('vendite.fn_sync_contabili_fondo_fattura');

    -- Le GUC che dentro una funzione del proprietario aprirebbero una
    -- porta «GUC + proprietario» (il DELETE delle righe contabili, il
    -- reset del lotto) si spengono per
    -- la durata della chiamata: i valori del chiamante sono salvati nel
    -- DECLARE e tornano prima del RETURN, l'unica uscita.
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    IF p_fattura_figlia_id IS NULL OR p_fattura_figlia_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_sync_contabili_fondo_fattura', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_fattura_figlia_id', 'valore', p_fattura_figlia_id), NULL::uuid, 'p_fattura_figlia_id obbligatorio e > 0');
    END IF;

    -- 0-bis) La fattura figlia, nel perimetro di chi ricalcola: la stessa
    --    regola che la row security applicava, la stessa risposta
    --    («non esiste» e «non e' tua» uguali). La sua azienda e' quella
    --    della distinta del fondo, non quella della sessione.
    v_emittente_fiscale_id := script.fn_resolve_emittente_fiscale_id('fattura', p_fattura_figlia_id);

    IF v_emittente_fiscale_id IS NULL
       OR NOT COALESCE(script.fn_check_user_emittente_scope(v_utente, v_emittente_fiscale_id), false) THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_sync_contabili_fondo_fattura', 'E_FATTURA_NON_TROVATA',
            jsonb_build_object('detail', 'fattura inesistente o fuori perimetro',
                               'campo', 'fattura_figlia_id',
                               'fattura_id', p_fattura_figlia_id),
            NULL::uuid, p_fattura_figlia_id::text);
    END IF;

    -- 0-ter) In fila su tutte le sorgenti della figlia, con una chiamata
    --    sola: il loop legge il residuo di ognuna e poi ci scrive. Presi
    --    uno alla volta, nell'ordine degli atti, due giri su figlie
    --    diverse potrebbero fermarsi a vicenda.
    PERFORM pagamenti.fn_prendi_lucchetti_fatture(ARRAY(
        SELECT DISTINCT s.fattura_sorgente_id
          FROM vendite.fatture_fondi_fattura_source s
         WHERE s.fattura_figlia_id = p_fattura_figlia_id
           AND s.attivo IS TRUE
           AND s.stato = 'ASSEGNATO'));

    -- La figlia e' gia' uno snapshot fiscale? Allora il credito che porta
    -- non si tocca piu' (la soglia di vendite.fn_check_fondo_cancellabile).
    SELECT COALESCE(sd.congela_fiscale, false)
      INTO v_figlia_congelata
      FROM vendite.fatture f
      LEFT JOIN config.stati_doc_fiscale sd ON sd.id = f.stato_doc_fiscale_id
     WHERE f.id = p_fattura_figlia_id;

    -- Centro riscossione fondo fattura
    SELECT c.id INTO v_centro_fondo_id FROM pagamenti.centri_riscossione c WHERE c.attivo IS TRUE AND c.is_fondo_fattura IS TRUE ORDER BY c.id LIMIT 1;

    IF v_centro_fondo_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_sync_contabili_fondo_fattura', 'E_CONFIG_MANCANTE',
            jsonb_build_object('config', 'centri_riscossione.is_fondo_fattura'), NULL::uuid, 'il centro di riscossione dei fondi fattura');
    END IF;

    -- =========================================================
    -- Stato riga contabile target: ABBINATA, e SOLO quello.
    --
    -- 🔴 C-6: fino al 2026-08-21 qui c'era un ripiego su «uno
    --    stato qualunque» (ORDER BY s.id LIMIT 1). Era gia'
    --    sbagliato, ed e' PEGGIORATO col lotto 2: una riga
    --    ripiegata su IMPORTATA ha richiede_abbinamento = false,
    --    quindi sfuggirebbe anche al guard nuovo e resterebbe
    --    non registrabile per sempre, in silenzio.
    --    Uno stato mancante e' una configurazione rotta: si dice.
    -- =========================================================
    SELECT s.id INTO v_stato_riga_id FROM pagamenti.vendite_contabili_righe_stati s WHERE s.attivo IS TRUE AND s.codice_interno = 'ABBINATA' LIMIT 1;
    IF v_stato_riga_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_sync_contabili_fondo_fattura', 'E_CONFIG_MANCANTE',
            jsonb_build_object('config', 'vendite_contabili_righe_stati.ABBINATA'), NULL::uuid, 'lo stato ABBINATA delle righe contabili');
    END IF;

    -- Lotto associato
    SELECT lf.lotto_id INTO v_lotto_id FROM vendite.fatturazione_lotti_fatture lf WHERE lf.fattura_id = p_fattura_figlia_id ORDER BY lf.id DESC LIMIT 1;

    -- Loop fondi assegnati
    -- ⭐ Il filtro su ASSEGNATO e' cio' che, dal 2026-08-21, tiene
    --    fuori i fondi ESEGUITI: il quarto stato li porta via da
    --    qui senza che questa WHERE cambi.
    FOR r IN
        SELECT s.id AS source_id, s.fattura_sorgente_id, s.importo, s.billing_account_id,
               (si.id IS NOT NULL) AS da_sistemazione,
               -- ⭐ La data della distinta. Un fondo automatico nasce dalla
               --    fattura appena prima, e ne porta la data. Un riporto e'
               --    una decisione presa in un altro giorno, anche un anno
               --    dopo: porta il giorno della conferma, come il rimborso e
               --    la compensazione, e un ricalcolo non la sposta.
               CASE WHEN si.id IS NOT NULL
                    THEN (s.data_assegnazione AT TIME ZONE script.fn_fuso_operativo())::date
                    ELSE fsrc.data
               END AS data_distinta
          FROM vendite.fatture_fondi_fattura_source s
          JOIN vendite.tipi_fondi_fattura t ON t.id = s.tipo_fondo_fattura_id
          JOIN vendite.fatture fsrc ON fsrc.id = s.fattura_sorgente_id
          LEFT JOIN pagamenti.sistemazioni si ON si.fondo_source_id = s.id
         WHERE s.fattura_figlia_id = p_fattura_figlia_id AND s.attivo IS TRUE AND s.stato = 'ASSEGNATO' AND t.codice_interno = 'F_F_ADD_ACC'
         ORDER BY s.id
    LOOP
        -- =====================================================
        -- La riga contabile di QUESTO atto, letta dalla COLONNA
        -- (S1-14) e non piu' da una stringa dentro il meta.
        --
        -- ⚠️ Si cerca PRIMA di calcolare il saldo, ed e' parte
        --    del rimedio: con l'ordine vecchio un fondo con riga
        --    registrata e saldo zero passava per il ramo di
        --    annullamento (C-3) prima che la rete lo vedesse.
        --
        -- ORDER BY id DESC: per invariante c'e' una riga sola
        -- per atto, ma se ce ne fossero due vale la piu' recente.
        -- =====================================================
        SELECT cr.id, cr.stato_id, st.codice_interno
          INTO v_riga_id, v_riga_stato_id, v_riga_stato
          FROM pagamenti.vendite_contabili_righe cr
          JOIN pagamenti.vendite_contabili_righe_stati st ON st.id = cr.stato_id
         WHERE cr.attivo IS TRUE
           AND cr.fondo_source_id = r.source_id
         ORDER BY cr.id DESC
         LIMIT 1;

        -- =====================================================
        -- 🛟 S1-8 — LA RETE. Non e' il rimedio (quello e' il
        --    quarto stato del fondo): e' il fail-closed
        --    sull'invariante «un fondo ASSEGNATO non ha righe
        --    che non possono tornare ad ABBINATA».
        --
        -- ⭐ La domanda si fa alla MATRICE, non a un elenco di
        --    stati scritto qui: copre POSTATA (terminale) e
        --    anche SCARTATA, da cui non esiste passaggio verso
        --    ABBINATA — e che oggi farebbe cadere il ricalcolo
        --    della fattura con un errore che accusa il ricalcolo.
        --
        -- ⛔ Si LOGGA e si salta: mai un RAISE, questa funzione
        --    e' su percorso vivo della pipeline.
        -- =====================================================
        IF v_riga_id IS NOT NULL
           AND v_riga_stato_id IS DISTINCT FROM v_stato_riga_id
           AND NOT EXISTS (
               SELECT 1
                 FROM pagamenti.transizioni_stati_contabile_riga t
                WHERE t.stato_da_id = v_riga_stato_id
                  AND t.stato_a_id  = v_stato_riga_id
                  AND t.attivo IS TRUE)
        THEN
            INSERT INTO vendite.fatture_log (fattura_id, data_ora, messaggio, status, disabilitato, meta, data_insert, user_insert, data_update, user_update)
            VALUES (
                p_fattura_figlia_id,
                now(),
                format('Fondo non sincronizzato: la riga contabile e'' in stato %s e da li'' non si torna ad ABBINATA', v_riga_stato),
                'W',
                FALSE,
                jsonb_build_object(
                    'source_id',         r.source_id,
                    'contabile_riga_id', v_riga_id,
                    'stato_riga',        v_riga_stato,
                    'error_code',        'W_FONDO_RIGA_CONTABILE_NON_AGGIORNABILE',
                    'cause',             'RIGA_NON_RIPORTABILE_AD_ABBINATA'),
                now(), current_user, now(), current_user);
            CONTINUE;
        END IF;

        -- Formula unica (changeSet 20260815-05): il residuo della
        -- sorgente al netto del contributo di QUESTO fondo.
        v_saldo_effettivo := vendite.fn_saldo_sorgente_fondo(r.fattura_sorgente_id, r.source_id);

        -- ⭐ Cade solo un fondo AUTOMATICO su una figlia ancora lavorabile.
        --    Un riporto lo ha deciso una persona, e lo disfa una persona
        --    annullando la sistemazione: se la sorgente nel frattempo si
        --    copre, registrandolo torna a debito, e quel debito si vede.
        IF COALESCE(v_saldo_effettivo, 0) = 0
           AND NOT r.da_sistemazione
           AND NOT COALESCE(v_figlia_congelata, false) THEN
            -- ⭐ Il fondo cade INTERO: la riga contabile, la riga sulla
            --    figlia, poi l'atto. Con la prima in piedi si registrerebbe
            --    un trasferimento annullato; con la seconda la figlia
            --    terrebbe un importo senza provenienza.
            --    La porta del DELETE vale l'id dell'atto, e si richiude.
            PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', r.source_id::text, true);
            DELETE FROM pagamenti.vendite_contabili_righe cr WHERE cr.id = v_riga_id;
            PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);

            DELETE FROM vendite.fatture_fondi_fattura ff WHERE ff.fondo_source_id = r.source_id;

            -- ⭐ La ragione dell'annullamento sta ora SUL DATO, non
            --    solo nel comportamento: chi guarda la riga sa
            --    perche' e' finita li'.
            UPDATE vendite.fatture_fondi_fattura_source s
               SET stato = 'ANNULLATO',
                   motivo = COALESCE(s.motivo, 'Sorgente gia coperta: saldo effettivo zero alla sincronizzazione contabile'),
                   data_update = now(), user_update = current_user
             WHERE s.id = r.source_id AND s.stato IS DISTINCT FROM 'ANNULLATO';
            IF FOUND THEN v_annullati := v_annullati + 1; END IF;
            CONTINUE;
        END IF;

        v_data_valuta := CASE
            WHEN r.da_sistemazione THEN r.data_distinta
            ELSE GREATEST(script.fn_data_operativa(), r.data_distinta)
        END;

        v_contabile_id := pagamenti.fn_get_or_create_vendite_contabile(
            p_centro_riscossione_id => v_centro_fondo_id, p_data_contabile => r.data_distinta,
            p_data_registrazione => r.data_distinta, p_ente_incasso_id => NULL, p_lotto_id => v_lotto_id,
            p_codice_stato_interno => v_stato_contabile_codice,
            p_meta => jsonb_build_object('origine', 'FONDO_FATTURA', 'fattura_figlia_id', p_fattura_figlia_id),
            p_emittente_fiscale_id => v_emittente_fiscale_id);

        IF v_riga_id IS NULL THEN
            INSERT INTO pagamenti.vendite_contabili_righe (contabile_id, riferimento_ente, data_pagamento, data_valuta, data_operazione, importo, fattura_id, billing_account_id, stato_id, motivo_sospeso, fondo_source_id, meta, attivo, data_insert, user_insert, data_update, user_update)
            VALUES (v_contabile_id, concat('FONDO_SRC_', r.source_id::TEXT), r.data_distinta, v_data_valuta, now(), r.importo, r.fattura_sorgente_id, r.billing_account_id, v_stato_riga_id, NULL, r.source_id, jsonb_build_object('origine', 'FONDO_FATTURA', 'fattura_figlia_id', p_fattura_figlia_id), TRUE, now(), current_user, now(), current_user);
            v_inserted := v_inserted + 1;
        ELSE
            -- ⚠️ `- 'fondo_source_id'` toglie la chiave storica dal
            --    meta: il legame ha una colonna, e due sorgenti di
            --    verita' sulla stessa cosa sono il difetto che
            --    S1-14 chiude.
            UPDATE pagamenti.vendite_contabili_righe cr SET contabile_id = v_contabile_id, riferimento_ente = concat('FONDO_SRC_', r.source_id::TEXT), data_pagamento = r.data_distinta, data_valuta = v_data_valuta, data_operazione = r.data_distinta, importo = r.importo, fattura_id = r.fattura_sorgente_id, billing_account_id = r.billing_account_id, stato_id = v_stato_riga_id, motivo_sospeso = NULL, fondo_source_id = r.source_id, meta = (COALESCE(cr.meta, '{}'::JSONB) - 'fondo_source_id') || jsonb_build_object('origine', 'FONDO_FATTURA', 'fattura_figlia_id', p_fattura_figlia_id), data_update = now(), user_update = current_user WHERE cr.id = v_riga_id;
            v_updated := v_updated + 1;
        END IF;
    END LOOP;

    -- Le GUC di porta tornano come il chiamante le aveva.
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', COALESCE(v_guc_delete_riga, ''), true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', COALESCE(v_guc_reset_lotto, ''), true);

    RETURN QUERY SELECT v_inserted, v_updated, v_annullati;
END;
$function$

COMMENT ON FUNCTION vendite.fn_sync_contabili_fondo_fattura(p_fattura_figlia_id bigint)
IS 'Sync delle righe contabili dei fondi fattura ASSEGNATI di una fattura figlia: conseguenza del ricalcolo, chiamata in testa da vendite.fn_ricalcola_totali_fattura, che somma i fondi dopo. Funzione del proprietario (SECURITY DEFINER, search_path bloccato) senza guard di permesso: il gesto e'' il ricalcolo, che ha la sua porta. Il perimetro lo rimette lei, sulla fattura figlia: inesistente o fuori perimetro di chi ricalcola risponde E_FATTURA_NON_TROVATA, come la row security. Le GUC delle porte «GUC + proprietario» (zeroerp.allow_contabile_riga_delete_override, zeroerp.maintenance_reset_lotto_draft) sono spente per la durata della chiamata e all''uscita tornano come il chiamante le aveva. Prende in testa, con pagamenti.fn_prendi_lucchetti_fatture, i lucchetti di tutte le fatture sorgenti. La distinta del fondo nasce GENERATA e VALIDATA sul centro di riscossione dei fondi fattura, legata al lotto della fattura figlia quando c''e'', e la sua azienda e'' l''emittente della figlia. La sua data e'' quella della fattura sorgente per un fondo automatico, e il giorno della conferma per il riporto di una sistemazione. Per ogni fondo la riga contabile si legge dalla colonna fondo_source_id. Se la riga c''e'' e la matrice non ammette il suo ritorno ad ABBINATA (POSTATA, DA_ATTRIBUIRE, SCARTATA) non la si tocca: si logga W_FONDO_RIGA_CONTABILE_NON_AGGIORNABILE su vendite.fatture_log e si passa al fondo successivo, senza sollevare. Il saldo effettivo della sorgente viene da vendite.fn_saldo_sorgente_fondo, la stessa formula di fn_applica_fondi_fattura: a saldo zero un fondo automatico cade intero, cioe'' si tolgono la sua riga contabile e la riga applicata alla figlia e l''atto va ad ANNULLATO con la ragione in motivo. Non cade il fondo trattenuto da una sistemazione, che si disfa annullando quella, ne'' quello di una figlia oltre la soglia congela_fiscale. Altrimenti la riga si crea o si aggiorna in stato ABBINATA, e l''UPDATE puo'' spostarla nella distinta del giorno. Uno stato ABBINATA o un centro dei fondi mancanti sono configurazione rotta: E_CONFIG_MANCANTE. Ritorna i contatori di righe inserite, aggiornate e fondi annullati.';
```

</div>

---
{% include-markdown "signature-core.md" %}
