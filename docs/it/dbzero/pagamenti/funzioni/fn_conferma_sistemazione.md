{% include-markdown "it/dbzero/pagamenti/manual/fn_conferma_sistemazione.md" %}
# ⚙️ Funzione `fn_conferma_sistemazione`

```sql
CREATE FUNCTION fn_conferma_sistemazione(p_sistemazione_id bigint, p_ente_incasso_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_conferma_sistemazione(p_sistemazione_id bigint, p_ente_incasso_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(contabile_id bigint, fondo_source_id bigint, esito text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_atto            pagamenti.sistemazioni%ROWTYPE;
    v_fattura         vendite.fatture%ROWTYPE;
    v_saldo           vendite.fatture.totale_a_pagare%TYPE;
    v_eccedenza       vendite.fatture.totale_a_pagare%TYPE;
    v_importo_riga    pagamenti.vendite_contabili_righe.importo%TYPE;
    v_centro_id       pagamenti.centri_riscossione.id%TYPE;
    v_stato_bozza_id  pagamenti.vendite_contabili_stati.id%TYPE;
    v_stato_riga_id   pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_tipo_fondo_id   vendite.tipi_fondi_fattura.id%TYPE;
    v_contabile_id    pagamenti.vendite_contabili.id%TYPE;
    v_fondo_id        vendite.fatture_fondi_fattura_source.id%TYPE;
    v_mancante        text;
    v_operatore       pagamenti.sistemazioni.user_esecuzione%TYPE;
    v_utente          config.user_override_aree.auth_user_id%TYPE;
    v_trovato         boolean;
    v_dest_congelata  config.stati_doc_fiscale.congela_fiscale%TYPE;
    v_dest_numero     vendite.fatture.numero%TYPE;
    v_dest_residuo    vendite.fatture.totale_a_pagare%TYPE;
BEGIN
    -- ── 0. Il permesso, prima di ogni altra cosa ─────────────
    -- Lo stesso della gemella fn_annulla_sistemazione: il livello
    -- TUTTO sull'AREA pagamenti, senza oggetto. Il verbo gira come
    -- proprietario: il perimetro lo rimette lui, sull'atto.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_conferma_sistemazione');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    -- Le GUC che dentro un verbo DEFINER aprirebbero una porta «GUC +
    -- proprietario» si spengono all'ingresso: il DELETE delle righe
    -- contabili, il reset del lotto.
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    -- =========================================================
    -- Scopo:
    --   Eseguire un atto di sistemazione: sceglie la strada e ci
    --   mette sopra il denaro. ⭐ Non inventa nessuna macchina —
    --   le tre esistevano gia' tutte (D15-a).
    --
    -- ⭐ E' una MADRE: scrive la distinta, le sue righe e l'atto,
    --   e o riescono tutte o non ne resta nessuna. Sta nel
    --   database perche' e' tutto SQL: nessuna orchestrazione
    --   Python, l'atomicita' e' dentro la funzione.
    --
    -- Rev 2026-09-15 (brief distinta-numerata-sul-registro, L7):
    --   la distinta non porta piu' un codice composto qui
    --   (SIS_…): lo assegna il trigger sul registro DISTINTA
    --   dell'emittente dell'ATTO, che entra nell'INSERT (D5).
    -- =========================================================

    -- ── 1. L'atto, e il lucchetto ───────────────────────────
    -- ⚠️ FOR UPDATE: due conferme in parallelo sullo stesso atto
    --   creerebbero due documenti per la stessa decisione.
    SELECT * INTO v_atto
      FROM pagamenti.sistemazioni
     WHERE id = p_sistemazione_id
       FOR UPDATE;
    v_trovato := FOUND;

    -- ⚠️ «Non esiste» e «non e' tuo» danno lo stesso messaggio di
    --   proposito: distinguerli direbbe a chi e' fuori perimetro
    --   che quell'atto c'e'. Stessa scelta di E_FATTURA_NON_TROVATA
    --   e di E_RATA_NON_TROVATA. Il perimetro e' la regola della
    --   policy di pagamenti.sistemazioni (l'emittente del suo
    --   emittente_soggetto_ruolo_id), rimessa qui perche' il verbo
    --   legge da proprietario.
    IF NOT v_trovato
       OR NOT script.fn_scope_ef_via(
              v_utente,
              'soggetto_ruolo', v_atto.emittente_soggetto_ruolo_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_conferma_sistemazione',
            'E_SISTEMAZIONE_NON_TROVATA',
            jsonb_build_object('detail', 'sistemazione inesistente o fuori perimetro',
                               'sistemazione_id', p_sistemazione_id),
            NULL::uuid,
            p_sistemazione_id::text
        );
    END IF;

    IF v_atto.stato <> 'BOZZA' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_conferma_sistemazione',
            'E_SISTEMAZIONE_NON_CONFERMABILE',
            jsonb_build_object('detail', 'si conferma solo una sistemazione in bozza',
                               'sistemazione_id', v_atto.id,
                               'stato', v_atto.stato),
            NULL::uuid,
            v_atto.id::text, v_atto.stato::text
        );
    END IF;

    -- ── 2. I documenti, e la fila ───────────────────────────
    -- ⭐ Il riporto entra nel TOTALE della fattura di destinazione: la si
    --   puo' toccare finche' non e' uno snapshot fiscale, la stessa soglia
    --   che vendite.fn_check_fondo_cancellabile usa per disfarlo.
    -- ⚠️ La riga si BLOCCA prima di leggerne lo stato, o un'altra sessione
    --   potrebbe portarla oltre la soglia subito dopo. E si blocca prima
    --   della fila qui sotto: e' l'ordine del ricalcolo.
    -- ⛔ Blocco e lettura in DUE istruzioni. In una sola, dopo l'attesa PostgreSQL
    --   rilegge la riga bloccata ma non lo stato in join: una fattura congelata
    --   nel frattempo risulterebbe ancora modificabile.
    IF v_atto.destinazione = 'RIPORTO' THEN
        PERFORM 1
           FROM vendite.fatture f
          WHERE f.id = v_atto.fattura_destinazione_id
            FOR NO KEY UPDATE;

        SELECT COALESCE(sd.congela_fiscale, false), f.numero
          INTO v_dest_congelata, v_dest_numero
          FROM vendite.fatture f
          LEFT JOIN config.stati_doc_fiscale sd ON sd.id = f.stato_doc_fiscale_id
         WHERE f.id = v_atto.fattura_destinazione_id;

        IF v_dest_congelata THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_conferma_sistemazione',
                'E_SISTEMAZIONE_DESTINAZIONE_CONGELATA',
                jsonb_build_object(
                    'detail', 'la fattura di destinazione e'' oltre la soglia di congelamento',
                    'sistemazione_id', v_atto.id,
                    'fattura_destinazione_id', v_atto.fattura_destinazione_id,
                    'soglia', 'congela_fiscale',
                    'bersaglio', jsonb_build_array(
                        jsonb_build_object('tipo', 'FATTURA',
                                           'id',   v_atto.fattura_destinazione_id::text))),
                NULL::uuid,
                COALESCE(v_dest_numero::text, 'con id ' || v_atto.fattura_destinazione_id::text)
            );
        END IF;

        -- Una fattura in correzione e' in bozza, e la soglia non la vede: ma
        -- ha gia' il suo numero, e un riporto le cambierebbe il totale per una
        -- ragione che non e' la correzione.
        PERFORM 1
           FROM vendite.correzioni_fatture c
          WHERE c.fattura_id = v_atto.fattura_destinazione_id
            AND c.chiusa_il IS NULL;

        IF FOUND THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_conferma_sistemazione',
                'E_CORREZIONE_GIA_APERTA',
                jsonb_build_object(
                    'detail', 'la fattura di destinazione e'' in correzione',
                    'sistemazione_id', v_atto.id,
                    'fattura_destinazione_id', v_atto.fattura_destinazione_id,
                    'bersaglio', jsonb_build_array(
                        jsonb_build_object('tipo', 'FATTURA',
                                           'id',   v_atto.fattura_destinazione_id::text))),
                NULL::uuid,
                v_dest_numero::text
            );
        END IF;
    END IF;

    -- ⭐ In fila su TUTTI i documenti dell'atto, con una chiamata sola e
    --   prima di leggere lo spazio: due conferme sulla stessa eccedenza la
    --   leggerebbero intera tutte e due. Un rimborso ne ha uno solo: il
    --   NULL non chiede niente.
    PERFORM pagamenti.fn_prendi_lucchetti_fatture(
        ARRAY[v_atto.fattura_origine_id, v_atto.fattura_destinazione_id]);

    -- ── 2-bis. L'eccedenza DISPONIBILE, adesso ──────────────
    SELECT * INTO v_fattura
      FROM vendite.fatture
     WHERE id = v_atto.fattura_origine_id;

    -- ⭐ La regola sta in pagamenti.fn_get_eccedenze_fatture, la stessa
    --   dell'elenco: cio' che un altro atto confermato ha gia' impegnato
    --   non si puo' usare due volte, anche se il suo denaro non e' ancora
    --   registrato.
    SELECT e.saldo, COALESCE(e.eccedenza_disponibile, 0)
      INTO v_saldo, v_eccedenza
      FROM pagamenti.fn_get_eccedenze_fatture(ARRAY[v_atto.fattura_origine_id]) e;

    IF v_atto.importo > v_eccedenza THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_conferma_sistemazione',
            'E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE',
            jsonb_build_object(
                'detail', 'eccedenza disponibile insufficiente',
                'sistemazione_id', v_atto.id,
                'fattura_origine_id', v_atto.fattura_origine_id,
                'eccedenza_disponibile', v_eccedenza,
                'importo', v_atto.importo
            ),
            NULL::uuid,
            v_atto.fattura_origine_id::text,
            to_char(v_eccedenza, 'FM999999990.00'),
            to_char(v_atto.importo, 'FM999999990.00')
        );
    END IF;

    v_operatore := script.fn_nome_utente_di_sessione();

    -- ⭐ Il segno lo da' il SALDO, non il tipo di documento: su una
    --   fattura sovra-incassata (saldo negativo) la riga esce
    --   negativa, su una nota sovra-rimborsata (saldo positivo)
    --   esce positiva. Nessun IF su «fattura o nota».
    v_importo_riga := sign(v_saldo) * v_atto.importo;

    -- ⭐ La compensazione copre il residuo della destinazione: se non ci
    --   sta, sposterebbe l'eccedenza da un documento all'altro. Qui non c'e'
    --   una forzatura: si registra un atto piu' piccolo. La regola e' quella
    --   del guard della rata, che sulle righe di sistema tace.
    -- ⚠️ Un totale non calcolato da' NULL, e vale «nessuno spazio».
    IF v_atto.destinazione = 'COMPENSAZIONE' THEN
        SELECT s.saldo - COALESCE(s.in_lavorazione, 0)
          INTO v_dest_residuo
          FROM pagamenti.fn_get_saldo_fattura(v_atto.fattura_destinazione_id) s;

        IF NOT COALESCE(script.fn_check_importo_in_capienza(- v_importo_riga, v_dest_residuo), false) THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_conferma_sistemazione',
                'E_SISTEMAZIONE_DESTINAZIONE_NON_CAPIENTE',
                jsonb_build_object(
                    'detail', 'il documento di destinazione non ha spazio per l''importo',
                    'sistemazione_id', v_atto.id,
                    'fattura_destinazione_id', v_atto.fattura_destinazione_id,
                    'residuo', v_dest_residuo,
                    'importo', - v_importo_riga,
                    'bersaglio', jsonb_build_array(
                        jsonb_build_object('tipo', 'FATTURA',
                                           'id',   v_atto.fattura_destinazione_id::text))),
                NULL::uuid,
                (SELECT COALESCE(f.numero::text, 'con id ' || f.id::text)
                   FROM vendite.fatture f
                  WHERE f.id = v_atto.fattura_destinazione_id),
                -- Nel verso di questo atto: un documento gia' in credito non ha
                -- niente da coprire, e il suo residuo negativo non si mostra.
                to_char(CASE WHEN sign(v_dest_residuo) = sign(- v_importo_riga)
                             THEN abs(v_dest_residuo) ELSE 0 END, 'FM999999990.00'),
                to_char(v_atto.importo, 'FM999999990.00')
            );
        END IF;
    END IF;

    -- ── 3. La strada ───────────────────────────────────────
    IF v_atto.destinazione = 'RIPORTO' THEN
        -- ⚠️ Le tre colonne che il fondo pretende NOT NULL sono
        --   NULLABILI su vendite.fatture: il riporto e' il punto in
        --   cui le due regole si incontrano, e un 23502 direbbe il
        --   nome della colonna senza dire quale documento la ha
        --   vuota.
        v_mancante := CASE
            WHEN v_fattura.utility_id IS NULL          THEN 'il servizio (utility)'
            WHEN v_fattura.tipo_doc_fiscale_id IS NULL THEN 'il tipo di documento fiscale'
            WHEN v_fattura.valuta_id IS NULL           THEN 'la valuta'
            ELSE NULL
        END;

        IF v_mancante IS NOT NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_conferma_sistemazione',
                'E_SISTEMAZIONE_RIPORTO_NON_POSSIBILE',
                jsonb_build_object(
                    'detail', 'la fattura di partenza non ha i dati che un fondo pretende',
                    'fattura_origine_id', v_atto.fattura_origine_id,
                    'mancante', v_mancante
                ),
                NULL::uuid,
                v_atto.fattura_origine_id::text, v_mancante
            );
        END IF;

        -- ⚠️ Unico tipo generico a catalogo. L'altro e' CANONE_RAI,
        --   che e' un'altra cosa. Se il dominio ne vorra' uno
        --   dedicato al riporto, e' un seed e questa riga.
        SELECT t.id INTO v_tipo_fondo_id
          FROM vendite.tipi_fondi_fattura t
         WHERE t.codice_interno = 'F_F_ADD_ACC' AND t.attivo IS TRUE
         ORDER BY t.id LIMIT 1;

        IF v_tipo_fondo_id IS NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_conferma_sistemazione', 'E_CONFIG_MANCANTE',
                jsonb_build_object('detail', 'tipo fondo fattura F_F_ADD_ACC assente o spento'),
                NULL::uuid,
                'il tipo di fondo fattura per addebiti e accrediti (F_F_ADD_ACC)'
            );
        END IF;

        -- ⭐ Nasce ASSEGNATO, non DISPONIBILE: il riporto nomina gia'
        --   la fattura di destinazione, e un fondo disponibile
        --   sarebbe un credito che aspetta una decisione gia' presa.
        -- ⭐ Col segno del saldo, come le righe delle altre due strade: un
        --   credito del cliente e' NEGATIVO, e toglie dal totale della
        --   fattura che lo riceve.
        INSERT INTO vendite.fatture_fondi_fattura_source (
            fattura_sorgente_id, tipo_fondo_fattura_id, importo, stato,
            fattura_figlia_id, data_assegnazione, user_assegnazione,
            billing_account_id, utility_id, tipo_doc_fiscale_id,
            emittente_soggetto_ruolo_id, valuta_id, origine, motivo, meta
        ) VALUES (
            v_atto.fattura_origine_id, v_tipo_fondo_id, v_importo_riga, 'ASSEGNATO',
            v_atto.fattura_destinazione_id, now(), v_operatore,
            v_fattura.billing_account_id, v_fattura.utility_id, v_fattura.tipo_doc_fiscale_id,
            v_atto.emittente_soggetto_ruolo_id, v_fattura.valuta_id, 'MANUALE', v_atto.motivo,
            jsonb_build_object('origine', 'SISTEMAZIONE', 'sistemazione_id', v_atto.id)
        )
        RETURNING id INTO v_fondo_id;

        -- ⭐ E si APPLICA alla destinazione: senza questa riga il fondo
        --   esisterebbe e la fattura non ne saprebbe niente.
        INSERT INTO vendite.fatture_fondi_fattura (
            fattura_id, tipo_fondo_fattura_id, importo,
            riferimento_fattura_id, fondo_source_id, meta
        ) VALUES (
            v_atto.fattura_destinazione_id, v_tipo_fondo_id, v_importo_riga,
            v_atto.fattura_origine_id, v_fondo_id,
            jsonb_build_object('origine', 'SISTEMAZIONE', 'sistemazione_id', v_atto.id)
        );

    ELSE
        -- RIMBORSO e COMPENSAZIONE: tutte e due producono una distinta.
        IF v_atto.destinazione = 'RIMBORSO' THEN
            -- ⚠️ Da quale conto esce il bonifico e' una decisione del
            --   momento in cui si paga, non di quando si decide: per
            --   questo e' un parametro e non una colonna dell'atto.
            IF p_ente_incasso_id IS NULL THEN
                PERFORM script.fn_log_and_raise_error(
                    'database', 'pagamenti.fn_conferma_sistemazione',
                    'E_CONTABILE_DATI_OBBLIGATORI',
                    jsonb_build_object('detail', 'rimborso senza canale di uscita',
                                       'campo', 'ente_incasso_id',
                                       'sistemazione_id', v_atto.id),
                    NULL::uuid,
                    'il canale da cui esce il rimborso'
                );
            END IF;

            SELECT e.centro_riscossione_id INTO v_centro_id
              FROM pagamenti.enti_incasso e
             WHERE e.id = p_ente_incasso_id;
        ELSE
            -- ⚠️ Il centro di compensazione e' UNICO per costruzione
            --   dal lotto 1 (indice unico parziale su is_compensazione).
            SELECT c.id INTO v_centro_id
              FROM pagamenti.centri_riscossione c
             WHERE c.is_compensazione IS TRUE AND c.attivo IS TRUE;
        END IF;

        IF v_centro_id IS NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_conferma_sistemazione', 'E_CONFIG_MANCANTE',
                jsonb_build_object('detail', 'centro di riscossione non risolvibile',
                                   'destinazione', v_atto.destinazione,
                                   'ente_incasso_id', p_ente_incasso_id),
                NULL::uuid,
                'il centro di riscossione della sistemazione'
            );
        END IF;

        SELECT s.id INTO v_stato_bozza_id
          FROM pagamenti.vendite_contabili_stati s
         WHERE s.codice_interno = 'BOZZA' AND s.attivo IS TRUE
         ORDER BY s.id LIMIT 1;

        SELECT s.id INTO v_stato_riga_id
          FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.codice_interno = 'ABBINATA' AND s.attivo IS TRUE
         ORDER BY s.id LIMIT 1;

        IF v_stato_bozza_id IS NULL OR v_stato_riga_id IS NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_conferma_sistemazione', 'E_CONFIG_MANCANTE',
                jsonb_build_object('detail', 'stati contabili BOZZA/ABBINATA assenti o spenti'),
                NULL::uuid,
                'gli stati contabili BOZZA e ABBINATA'
            );
        END IF;

        -- ⭐ La distinta si crea DIRETTA e non con
        --   fn_get_or_create_vendite_contabile, che e' costruita per
        --   CONDIVIDERE: due rimborsi sullo stesso canale nello
        --   stesso giorno riuserebbero la stessa testata, e il
        --   secondo atto sbatterebbe su uq_sistemazioni_contabile con
        --   un 23505 muto.
        -- ⭐ Rev 2026-09-15 (D5): il codice NON si compone qui. Lo
        --   assegna il trigger sul registro DISTINTA dell'emittente
        --   dell'ATTO — che entra nell'INSERT: e' NOT NULL su
        --   sistemazioni ed e' lo stesso valore scritto sul fondo
        --   nel ramo RIPORTO, una sorgente sola dentro la stessa
        --   madre. L'atto si ritrova da meta.sistemazione_id e da
        --   sistemazioni.contabile_id; l'unicita' «una contabile per
        --   atto» la tiene uq_sistemazioni_contabile.
        INSERT INTO pagamenti.vendite_contabili (
            centro_riscossione_id, ente_incasso_id, emittente_soggetto_ruolo_id,
            data_contabile, data_registrazione, stato_id, origine, meta
        ) VALUES (
            v_centro_id,
            CASE WHEN v_atto.destinazione = 'RIMBORSO' THEN p_ente_incasso_id END,
            v_atto.emittente_soggetto_ruolo_id,
            (SELECT script.fn_data_operativa()), (SELECT script.fn_data_operativa()), v_stato_bozza_id, 'GENERATA',
            jsonb_build_object('origine', 'SISTEMAZIONE',
                               'sistemazione_id', v_atto.id,
                               'destinazione', v_atto.destinazione)
        )
        RETURNING id INTO v_contabile_id;

        -- ⚠️ Statement SEPARATO, non una CTE: padre e figlio nella
        --   stessa CTE non passano sotto la row security — il padre
        --   non e' ancora visibile e il WITH CHECK del figlio nega.
        --   Lezione pagata nel lotto 4.
        INSERT INTO pagamenti.vendite_contabili_righe (
            contabile_id, riferimento_ente, data_pagamento, importo,
            fattura_id, billing_account_id, stato_id, meta
        ) VALUES (
            v_contabile_id,
            concat('SIS_', v_atto.id, '_ORIGINE'),
            (SELECT script.fn_data_operativa()),
            v_importo_riga,
            v_atto.fattura_origine_id,
            v_fattura.billing_account_id,
            v_stato_riga_id,
            jsonb_build_object('origine', 'SISTEMAZIONE', 'sistemazione_id', v_atto.id)
        );

        IF v_atto.destinazione = 'COMPENSAZIONE' THEN
            -- ⭐ L'opposto esatto della prima: due righe che sommano a
            --   zero, che e' letteralmente che cosa vuol dire compensare.
            INSERT INTO pagamenti.vendite_contabili_righe (
                contabile_id, riferimento_ente, data_pagamento, importo,
                fattura_id, billing_account_id, stato_id, meta
            )
            SELECT v_contabile_id,
                   concat('SIS_', v_atto.id, '_DESTINAZIONE'),
                   (SELECT script.fn_data_operativa()),
                   - v_importo_riga,
                   f.id,
                   f.billing_account_id,
                   v_stato_riga_id,
                   jsonb_build_object('origine', 'SISTEMAZIONE', 'sistemazione_id', v_atto.id)
              FROM vendite.fatture f
             WHERE f.id = v_atto.fattura_destinazione_id;
        END IF;
    END IF;

    -- ── 4. L'atto diventa un fatto ─────────────────────────
    UPDATE pagamenti.sistemazioni s
       SET stato           = 'CONFERMATA',
           data_esecuzione = now(),
           user_esecuzione = v_operatore,
           contabile_id    = v_contabile_id,
           fondo_source_id = v_fondo_id
     WHERE s.id = v_atto.id;

    -- ── 5. La fattura che riceve il riporto ─────────────────
    -- ⚠️ DOPO l'atto: il ricalcolo riallinea i fondi, e deve trovare
    --   questo gia' trattenuto dalla sua sistemazione.
    IF v_atto.destinazione = 'RIPORTO' THEN
        PERFORM vendite.fn_riallinea_figlia_fondo(v_atto.fattura_destinazione_id);
    END IF;

    RETURN QUERY
    SELECT v_contabile_id,
           v_fondo_id,
           CASE v_atto.destinazione
               WHEN 'RIPORTO'       THEN 'FONDO_CREATO'
               WHEN 'RIMBORSO'      THEN 'DISTINTA_RIMBORSO_CREATA'
               ELSE                      'DISTINTA_COMPENSAZIONE_CREATA'
           END::text;
END
$function$

COMMENT ON FUNCTION pagamenti.fn_conferma_sistemazione(p_sistemazione_id bigint, p_ente_incasso_id bigint)
IS 'Verbo che esegue un atto di sistemazione: sceglie la strada e ci mette sopra il denaro. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO), lo stesso di fn_annulla_sistemazione: sotto il livello, o senza utente, E_PERMESSO_NEGATO. Poi le GUC delle porte spente, il lucchetto sull''atto e il perimetro (l''emittente dell''atto): inesistente o fuori perimetro, E_SISTEMAZIONE_NON_TROVATA. Si conferma solo una BOZZA (E_SISTEMAZIONE_NON_CONFERMABILE). Prima di leggere lo spazio prende i lucchetti dei due documenti (pagamenti.fn_prendi_lucchetti_fatture); su un riporto, prima ancora, blocca la riga della fattura di destinazione. L''importo deve stare nell''eccedenza DISPONIBILE della fattura d''origine (pagamenti.fn_get_eccedenze_fatture, la regola dell''elenco), cioe'' tolto cio'' che altri atti hanno gia'' impegnato: oltre, E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE. Il segno di cio'' che scrive lo da'' il residuo dell''origine: sign(saldo) x importo. RIPORTO: la destinazione deve essere sotto la soglia congela_fiscale (E_SISTEMAZIONE_DESTINAZIONE_CONGELATA), non avere una correzione aperta (E_CORREZIONE_GIA_APERTA) e l''origine avere servizio, tipo documento e valuta (E_SISTEMAZIONE_RIPORTO_NON_POSSIBILE); nasce un fondo fattura MANUALE in ASSEGNATO, si applica alla destinazione, e vendite.fn_riallinea_figlia_fondo ne rifa'' totali e rate (E_SCADENZE_RATE_IMPEGNATE se una rata ha gia'' un incasso). RIMBORSO: una distinta GENERATA in BOZZA sul canale p_ente_incasso_id, obbligatorio (E_CONTABILE_DATI_OBBLIGATORI), con una riga ABBINATA sulla fattura d''origine. COMPENSAZIONE: l''importo deve stare nel residuo della destinazione, tolto cio'' che e'' in lavorazione (E_SISTEMAZIONE_DESTINAZIONE_NON_CAPIENTE, senza forzatura; un totale non calcolato vale nessuno spazio); nasce una distinta sul centro di compensazione con due righe opposte, origine e destinazione. Ogni atto ha la sua distinta; il codice lo assegna il registro delle distinte dell''azienda dell''atto. Configurazione mancante: E_CONFIG_MANCANTE. L''atto va a CONFERMATA con data, operatore ed esito. Ritorna la distinta o il fondo e l''esito (FONDO_CREATO, DISTINTA_RIMBORSO_CREATA, DISTINTA_COMPENSAZIONE_CREATA). SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
