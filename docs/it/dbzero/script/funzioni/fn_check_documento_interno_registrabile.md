{% include-markdown "it/dbzero/script/manual/fn_check_documento_interno_registrabile.md" %}
# ⚙️ Funzione `fn_check_documento_interno_registrabile`

```sql
CREATE FUNCTION fn_check_documento_interno_registrabile(p_famiglia text, p_documento_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_documento_interno_registrabile(p_famiglia text, p_documento_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: elencare i motivi che impediscono di REGISTRARE un documento
--        interno di magazzino — un inventario, una rettifica o un
--        trasferimento. Funzione
--        PURA (fn_check_*): nessuna scrittura, nessun raise di dominio
--        salvo i due guard di chiamata (parametro, documento non letto).
-- Consumatori: magazzino.fn_posta_inventario e magazzino.fn_posta_rettifica,
--        che sollevano il codice del PRIMO motivo, e
--        script.fn_available_actions_inventario / _rettifica, che dallo
--        stesso primo motivo accendono o spengono «Registra» con la sua
--        reason_key. Una sede sola: il pulsante non puo' promettere cio'
--        che la madre rifiutera' (linee-guida-sql §12.1, §12.5.2).
-- Ritorna: [] se si puo' registrare, altrimenti array ORDINATO di
--        {codice, reason, reason_key, dettaglio, valori}.
-- Precedenza DICHIARATA (§12.2 punto 3): stato > righe > giorno finito
--        (solo inventario) > postabilita' > registro chiuso > merce (per
--        l'inventario la differenza negativa, per rettifica e trasferimento i
--        movimenti nell'ordine in cui si scrivono). Dalla postabilita' in poi
--        e' l'ordine dei passi della primitiva.
--        Si esce al primo motivo: gli altri parlerebbero di un documento
--        che comunque non si registra, e il lavoro (il piano) non e'
--        gratis.
-- ⚠️ p_documento_id e' `bigint` e non un %TYPE, ed e' voluto: la funzione
--        e' PARAMETRICA su due tabelle (inventari, rettifiche), come il
--        guard di famiglia. Il %TYPE di una delle due direbbe una cosa
--        falsa dell'altra.
-- Brief: brief-db-magazzino-lotto-2-bis-be-fe R-1;
--        brief-db-magazzino-lotto-2-motore sezione 4.5 (le due madri).
DECLARE
    v_motivi       jsonb := '[]'::jsonb;
    v_magazzino_id magazzino.inventari.magazzino_id%TYPE;
    v_stato        text;
    v_data         magazzino.inventari.data%TYPE;
    v_stock_neg    magazzino.causali.consente_stock_negativo%TYPE;
    v_delta        magazzino.inventari_righe.qta_contata%TYPE;
    v_n_righe      bigint;
    v_riga_id      magazzino.inventari_righe.id%TYPE;
    v_articolo_id  magazzino.inventari_righe.articolo_id%TYPE;
    v_lotto_id     magazzino.inventari_righe.lotto_id%TYPE;
    v_asset_id     magazzino.inventari_righe.asset_id%TYPE;
    v_ubicazione   magazzino.inventari_righe.ubicazione_id%TYPE;
    v_motivi_riga  jsonb;
    v_primo        jsonb;
    -- rev 2026-09-28: il magazzino di ARRIVO del trasferimento interno.
    v_magazzino_to magazzino.trasferimenti.magazzino_id_to%TYPE;
    -- La merce di rettifica e trasferimento (motivo 5): un movimento alla
    -- volta, e quelli gia' giudicati.
    v_mov          record;
    v_prima        jsonb := '[]'::jsonb;
    v_gia_pos      magazzino.movimenti.qta%TYPE;
    v_gia_art      magazzino.movimenti.qta%TYPE;
    v_pos_mag_id   magazzino.movimenti.magazzino_id%TYPE;
    v_pos_qta      magazzino.movimenti.qta%TYPE;
    v_seriale      magazzino.assets.seriale%TYPE;
    v_mag_codice   magazzino.magazzini.codice%TYPE;
    -- Il seriale fuori posto: il dettaglio della posizione trovata e le
    -- parole che dicono dov'e' («gia' presente nel…», «assente dal…»).
    -- Tipi espliciti: un pezzo di motivo e un pezzo di frase, nessuna
    -- colonna dietro.
    v_ser_dettaglio jsonb;
    v_ser_dove      text;
    -- La riga del registro delle famiglie (nomi di tabella e di colonna).
    v_fam          record;
    -- Il giorno chiuso (motivo 4): gli articoli nell'ordine della loro prima
    -- riga, e quella riga.
    v_articoli     magazzino.inventari_righe.articolo_id%TYPE[];
    v_righe        magazzino.inventari_righe.id%TYPE[];
BEGIN
    -- ⛔ Guard di PARAMETRO: forme che nessuna interfaccia produce. TECNICO,
    --    e non E_PARAMETRO_INVALIDO, che e' un debito e non una sede.
    -- La famiglia e le sue tabelle: dal registro, la sede unica
    -- (magazzino.fn_documento_interno_famiglia). Nessuna riga = la famiglia
    -- non esiste.
    SELECT f.* INTO v_fam FROM magazzino.fn_documento_interno_famiglia(p_famiglia) AS f;

    IF v_fam.famiglia IS NULL
       OR p_documento_id IS NULL OR p_documento_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_documento_interno_registrabile',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'famiglia INVENTARIO, RETTIFICA o TRASFERIMENTO, documento maggiore di zero',
                               'p_famiglia', p_famiglia,
                               'p_documento_id', p_documento_id),
            NULL::uuid,
            'script.fn_check_documento_interno_registrabile',
            'p_famiglia (INVENTARIO | RETTIFICA | TRASFERIMENTO), p_documento_id (obbligatorio, maggiore di zero)');
    END IF;

    -- La testata, sotto RLS. ⚠️ «Non trovata» vuol dire «non esiste» oppure
    -- «non e' nel tuo perimetro», e le due risposte restano indistinguibili
    -- (convenzione no-leak).
    -- Il magazzino di riferimento e' quello del perimetro (per il
    -- trasferimento la PARTENZA). Nomi dal registro, quotati: mai da un input.
    -- La data e' una colonna di tutte e tre le famiglie, con lo stesso nome.
    EXECUTE format('SELECT t.%I, t.%I, t.data FROM magazzino.%I t WHERE t.id = $1',
                   v_fam.colonna_magazzino, v_fam.colonna_stato, v_fam.tabella)
       INTO v_magazzino_id, v_stato, v_data
      USING p_documento_id;

    -- ⛔ Non si risponde [] su un documento che non si legge: sarebbe «si
    --    puo' registrare» detto di una cosa che non si vede. Stesso codice
    --    e stessa frase della madre. (Lo stato e' NOT NULL: NULL qui vuol
    --    dire che la riga non c'e'.)
    IF v_stato IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_documento_interno_registrabile',
            'E_MAG_DOCUMENTO_NON_TROVATO',
            jsonb_build_object('famiglia', p_famiglia, 'documento_id', p_documento_id),
            NULL::uuid,
            p_documento_id::text);
    END IF;

    -- ============================================================
    -- MOTIVO 1 — lo stato: si registra da CONFIRM, e solo da li'.
    -- ============================================================
    IF v_stato <> 'CONFIRM' THEN
        -- ⚠️ Il CODICE e' uno solo — e' quello che la madre solleva, e la
        --    frase per l'operatore e' la sua. Ma il `reason` che accende il
        --    tooltip del pulsante NO: «il documento non e' confermato»
        --    detto di un documento GIA' REGISTRATO e' una frase falsa, e un
        --    motivo sbagliato e' peggio di nessun motivo (§12.1). Tre stati,
        --    tre motivi: da fare (DRAFT), gia' fatto (POSTED), non si fa piu'
        --    (CANCEL).
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA',
            'reason',     CASE v_stato
                              WHEN 'POSTED' THEN 'DOCUMENTO_GIA_REGISTRATO'
                              WHEN 'CANCEL' THEN 'DOCUMENTO_ANNULLATO'
                              ELSE 'DOCUMENTO_NON_CONFERMATO'
                          END,
            'reason_key', CASE v_stato
                              WHEN 'POSTED' THEN 'magazzino.documenti_interni.registra_reason.gia_registrato'
                              WHEN 'CANCEL' THEN 'magazzino.documenti_interni.registra_reason.annullato'
                              ELSE 'magazzino.documenti_interni.registra_reason.non_confermato'
                          END,
            'dettaglio',  jsonb_build_object('detail', 'il posting parte da CONFIRM',
                                             'famiglia', p_famiglia,
                                             'documento_id', p_documento_id,
                                             'stato', v_stato),
            -- «Il documento e' in stato %s: il passaggio a %s non e' ammesso.»
            'valori',     jsonb_build_array(v_stato, 'POSTED'));
        RETURN v_motivi;
    END IF;

    -- ============================================================
    -- MOTIVO 2 — almeno una riga: un documento vuoto non registra niente.
    -- ============================================================
    EXECUTE format('SELECT count(*) FROM magazzino.%I r WHERE r.%I = $1',
                   v_fam.tabella_righe, v_fam.colonna_fk)
       INTO v_n_righe
      USING p_documento_id;

    IF v_n_righe = 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_MAG_DOCUMENTO_SENZA_RIGHE',
            'reason',     'DOCUMENTO_SENZA_RIGHE',
            'reason_key', 'magazzino.documenti_interni.registra_reason.senza_righe',
            'dettaglio',  jsonb_build_object('famiglia', p_famiglia,
                                             'documento_id', p_documento_id),
            -- «Il documento %s non ha righe: niente da registrare.»
            'valori',     jsonb_build_array(p_documento_id::text));
        RETURN v_motivi;
    END IF;

    -- ============================================================
    -- MOTIVO 2-bis — un inventario si registra a giorno FINITO: il
    --   conteggio vale alla chiusura, e un giorno ancora aperto ha altri
    --   movimenti da ricevere. Copre anche una data futura.
    -- ============================================================
    IF p_famiglia = 'INVENTARIO' AND v_data >= script.fn_data_operativa() THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_MAG_INVENTARIO_GIORNO_APERTO',
            'reason',     'GIORNO_NON_FINITO',
            'reason_key', 'magazzino.documenti_interni.registra_reason.giorno_non_finito',
            'dettaglio',  jsonb_build_object('famiglia', p_famiglia,
                                             'documento_id', p_documento_id,
                                             'data', v_data),
            -- «L'inventario del %s si registra dal giorno dopo: ...»
            'valori',     jsonb_build_array(to_char(v_data, 'DD/MM/YYYY')));
        RETURN v_motivi;
    END IF;

    -- ============================================================
    -- MOTIVO 3 — la prima riga che la primitiva rifiuterebbe.
    --   Inventario: dal PIANO (fn_inventario_piano), che e' la sede che
    --   fn_posta_inventario legge — l'esito NON_POSTABILE lo calcola gia'
    --   con script.fn_check_riga_magazzino.
    --   Rettifica: non ha un piano (i delta sono dati), quindi la stessa
    --   check riga per riga, in ordine di id: la prima che parla vince.
    -- ============================================================
    IF p_famiglia = 'INVENTARIO' THEN
        SELECT pi.riga_id, pi.articolo_id, pi.lotto_id, pi.asset_id, pi.ubicazione_id
          INTO v_riga_id, v_articolo_id, v_lotto_id, v_asset_id, v_ubicazione
          FROM magazzino.fn_inventario_piano(p_documento_id) pi
         WHERE pi.esito = 'NON_POSTABILE'
           AND pi.riga_id IS NOT NULL
         ORDER BY pi.riga_id
         LIMIT 1;
    ELSIF p_famiglia = 'RETTIFICA' THEN
        SELECT r.id, r.articolo_id, r.lotto_id, r.asset_id, r.ubicazione_id
          INTO v_riga_id, v_articolo_id, v_lotto_id, v_asset_id, v_ubicazione
          FROM magazzino.rettifiche_righe r
         WHERE r.rettifica_id = p_documento_id
           AND jsonb_array_length(
                   script.fn_check_riga_magazzino(v_magazzino_id, r.articolo_id,
                                                  r.lotto_id, r.asset_id, r.ubicazione_id)) > 0
         ORDER BY r.id
         LIMIT 1;
    ELSE
        -- rev 2026-09-28 — il TRASFERIMENTO INTERNO (D-L2-g), tre domande per
        -- riga, in ordine di id: la prima che parla vince. L'arrivo e' una
        -- colonna della sola famiglia: si legge qui, dove serve.
        SELECT t.magazzino_id_to INTO v_magazzino_to
          FROM magazzino.trasferimenti t
         WHERE t.id = p_documento_id;
        -- (a) Nello stesso magazzino una riga deve andare da un'ubicazione a
        --     un'ALTRA: senza le due ubicazioni partenza e arrivo coincidono.
        --     (Due ubicazioni uguali le rifiuta gia' il CHECK di riga.)
        IF v_magazzino_to = v_magazzino_id THEN
            SELECT r.id INTO v_riga_id
              FROM magazzino.trasferimenti_righe r
             WHERE r.trasferimento_id = p_documento_id
               AND (r.ubicazione_id_da IS NULL OR r.ubicazione_id_a IS NULL)
             ORDER BY r.id
             LIMIT 1;
            IF v_riga_id IS NOT NULL THEN
                v_motivi := v_motivi || jsonb_build_object(
                    'codice',     'E_MAG_TRASFERIMENTO_STESSA_POSIZIONE',
                    'reason',     'RIGHE_NON_POSTABILI',
                    'reason_key', 'magazzino.documenti_interni.registra_reason.righe_non_postabili',
                    'dettaglio',  jsonb_build_object('famiglia', p_famiglia,
                                                     'documento_id', p_documento_id,
                                                     'riga_id', v_riga_id,
                                                     'riga_reason', 'STESSA_POSIZIONE'),
                    -- «Riga %s del trasferimento: partenza e arrivo coincidono. ...»
                    'valori',     jsonb_build_array(v_riga_id::text));
                RETURN v_motivi;
            END IF;
        END IF;
        -- (b) la partenza, come la vedrebbe la primitiva (uscita)...
        SELECT r.id, r.articolo_id, r.lotto_id, r.asset_id, r.ubicazione_id_da
          INTO v_riga_id, v_articolo_id, v_lotto_id, v_asset_id, v_ubicazione
          FROM magazzino.trasferimenti_righe r
         WHERE r.trasferimento_id = p_documento_id
           AND jsonb_array_length(
                   script.fn_check_riga_magazzino(v_magazzino_id, r.articolo_id,
                                                  r.lotto_id, r.asset_id, r.ubicazione_id_da)) > 0
         ORDER BY r.id
         LIMIT 1;
        -- (c) ...e l'arrivo (entrata). Il motivo comune sotto rilegge la riga
        --     col magazzino giusto: per l'arrivo e' quello di destinazione.
        IF v_riga_id IS NULL THEN
            SELECT r.id, r.articolo_id, r.lotto_id, r.asset_id, r.ubicazione_id_a
              INTO v_riga_id, v_articolo_id, v_lotto_id, v_asset_id, v_ubicazione
              FROM magazzino.trasferimenti_righe r
             WHERE r.trasferimento_id = p_documento_id
               AND jsonb_array_length(
                       script.fn_check_riga_magazzino(v_magazzino_to, r.articolo_id,
                                                      r.lotto_id, r.asset_id, r.ubicazione_id_a)) > 0
             ORDER BY r.id
             LIMIT 1;
            IF v_riga_id IS NOT NULL THEN
                v_magazzino_id := v_magazzino_to;
            END IF;
        END IF;
    END IF;

    IF v_riga_id IS NOT NULL THEN
        -- Il motivo della riga, dalla STESSA funzione che la primitiva
        -- chiama: il codice e i valori restano i suoi, cosi' la frase che
        -- l'operatore legge e' quella di sempre.
        v_motivi_riga := script.fn_check_riga_magazzino(
                             v_magazzino_id, v_articolo_id,
                             v_lotto_id, v_asset_id, v_ubicazione);
        v_primo := v_motivi_riga -> 0;

        IF v_primo IS NOT NULL THEN
            -- reason e reason_key sono del DOCUMENTO: il tooltip del
            -- pulsante dice che ci sono righe da sistemare, il dettaglio
            -- della singola riga sta nella lista delle righe (e qui sotto).
            v_motivi := v_motivi || script.fn_motivo_delegato(
                v_primo,
                jsonb_build_object('reason',     'RIGHE_NON_POSTABILI',
                                   'reason_key', 'magazzino.documenti_interni.registra_reason.righe_non_postabili'),
                jsonb_build_object('famiglia', p_famiglia,
                                   'documento_id', p_documento_id,
                                   'riga_id', v_riga_id));
            RETURN v_motivi;
        END IF;
    END IF;

    -- ============================================================
    -- MOTIVO 4 — il giorno del documento e' gia' chiuso per un articolo:
    --   un inventario registrato lo ha contato a quella data o dopo. Il
    --   trasferimento scrive in due magazzini, e si chiede a tutti e due.
    --   Gli articoli nell'ordine della loro prima riga, e per ognuno i
    --   magazzini nel loro ordine; la riga del motivo e' la prima riga
    --   con quell'articolo.
    -- ============================================================
    EXECUTE format(
        'SELECT array_agg(x.articolo_id ORDER BY x.riga_id),
                array_agg(x.riga_id     ORDER BY x.riga_id)
           FROM (SELECT r.articolo_id, min(r.id) AS riga_id
                   FROM magazzino.%I r
                  WHERE r.%I = $1
                  GROUP BY r.articolo_id) x',
        v_fam.tabella_righe, v_fam.colonna_fk)
       INTO v_articoli, v_righe
      USING p_documento_id;
    v_primo := script.fn_primo_registro_chiuso(
                   CASE WHEN v_magazzino_to IS NULL OR v_magazzino_to = v_magazzino_id
                        THEN ARRAY[v_magazzino_id]
                        ELSE ARRAY[v_magazzino_id, v_magazzino_to] END,
                   v_articoli, v_data);
    IF v_primo IS NOT NULL THEN
        -- L'articolo del motivo. v_articolo_id e' ancorato a
        -- magazzino.inventari_righe.articolo_id; il cast scrive uuid
        -- perche' un cast non accetta %TYPE.
        v_articolo_id := (v_primo #>> '{dettaglio,articolo_id}')::uuid;
        v_riga_id := v_righe[array_position(v_articoli, v_articolo_id)];
        v_motivi := v_motivi || script.fn_motivo_delegato(
            v_primo,
            jsonb_build_object('reason',     'REGISTRO_CHIUSO',
                               'reason_key', 'magazzino.documenti_interni.registra_reason.registro_chiuso'),
            jsonb_build_object('famiglia', p_famiglia,
                               'documento_id', p_documento_id,
                               'riga_id', v_riga_id));
        RETURN v_motivi;
    END IF;

    -- ============================================================
    -- MOTIVO 5 — la differenza negativa di un inventario toglie merce che
    --   dopo quel giorno e' gia' uscita. Il contato e' di allora, la
    --   giacenza che la primitiva controlla e' di adesso: a registro manca
    --   un'entrata, e finche' non c'e' la correzione non si puo' scrivere.
    --   La STESSA domanda della primitiva: il fisico, senza i blocchi.
    -- ============================================================
    IF p_famiglia = 'INVENTARIO' THEN
        SELECT c.consente_stock_negativo INTO v_stock_neg
          FROM magazzino.causali c
         WHERE c.codice_interno = 'RETT_NEG';
        IF NOT COALESCE(v_stock_neg, false) THEN
            FOR v_riga_id, v_articolo_id, v_lotto_id, v_asset_id, v_ubicazione, v_delta IN
                SELECT pi.riga_id, pi.articolo_id, pi.lotto_id, pi.asset_id, pi.ubicazione_id, pi.delta
                  FROM magazzino.fn_inventario_piano(p_documento_id) pi
                 WHERE pi.esito = 'RETT_NEG'
                 ORDER BY pi.riga_id
            LOOP
                v_primo := script.fn_check_disponibilita_uscita(
                               p_magazzino_id   => v_magazzino_id,
                               p_articolo_id    => v_articolo_id,
                               p_qta_uscita     => -v_delta,
                               p_lotto_id       => v_lotto_id,
                               p_asset_id       => v_asset_id,
                               p_ubicazione_id  => v_ubicazione,
                               p_ignora_blocchi => true) -> 0;
                IF v_primo IS NOT NULL THEN
                    v_motivi := v_motivi || script.fn_motivo_delegato(
                        v_primo,
                        jsonb_build_object('reason',     'MERCE_GIA_USCITA',
                                           'reason_key', 'magazzino.documenti_interni.registra_reason.merce_gia_uscita'),
                        jsonb_build_object('famiglia', p_famiglia,
                                           'documento_id', p_documento_id,
                                           'riga_id', v_riga_id));
                    RETURN v_motivi;
                END IF;
            END LOOP;
        END IF;
    END IF;

    -- ============================================================
    -- MOTIVO 5 (rettifica e trasferimento) — la merce, movimento per
    --   movimento, nell'ordine in cui la registrazione la scrive: le righe
    --   per id, e nel trasferimento l'uscita prima dell'entrata della stessa
    --   riga. Ognuno si giudica sulla giacenza di adesso PIU' cio' che i
    --   movimenti prima di lui hanno gia' spostato (v_prima): +5 e poi -5
    --   passa, -5 e poi +5 no. Le domande e i codici sono quelli della
    --   primitiva, nel suo ordine: il seriale (passo 9-bis), poi in uscita
    --   il fisico della posizione e, dove li guarda, i blocchi (passo 11).
    --   I blocchi: la rettifica li ignora (il fatto vince sulla promessa),
    --   il trasferimento solo nello stesso magazzino (la merce resta). Un
    --   blocco intestato al documento stesso non esiste: nessuno blocca
    --   merce per un documento interno, e la provenienza non si passa.
    -- ============================================================
    IF p_famiglia IN ('RETTIFICA', 'TRASFERIMENTO') THEN
        FOR v_mov IN
            SELECT m.*
              FROM (
                SELECT r.id AS riga_id, 1 AS passo, v_magazzino_id AS magazzino_id,
                       r.articolo_id, r.lotto_id, r.asset_id, r.ubicazione_id,
                       r.qta_delta AS qta, true AS ignora_blocchi,
                       CASE WHEN r.qta_delta > 0 THEN 'RETT_POS' ELSE 'RETT_NEG' END AS causale
                  FROM magazzino.rettifiche_righe r
                 WHERE p_famiglia = 'RETTIFICA'
                   AND r.rettifica_id = p_documento_id
                UNION ALL
                SELECT r.id, 1, v_magazzino_id,
                       r.articolo_id, r.lotto_id, r.asset_id, r.ubicazione_id_da,
                       -r.qta, v_magazzino_to = v_magazzino_id, 'TRASF_OUT'
                  FROM magazzino.trasferimenti_righe r
                 WHERE p_famiglia = 'TRASFERIMENTO'
                   AND r.trasferimento_id = p_documento_id
                UNION ALL
                SELECT r.id, 2, v_magazzino_to,
                       r.articolo_id, r.lotto_id, r.asset_id, r.ubicazione_id_a,
                       r.qta, true, 'TRASF_IN'
                  FROM magazzino.trasferimenti_righe r
                 WHERE p_famiglia = 'TRASFERIMENTO'
                   AND r.trasferimento_id = p_documento_id
              ) m
             ORDER BY m.riga_id, m.passo
        LOOP
            v_primo := NULL;
            v_ser_dettaglio := NULL;

            -- (a) Il seriale: la sua posizione la dice il registro, piu' i
            --     movimenti gia' giudicati.
            IF v_mov.asset_id IS NOT NULL THEN
                SELECT s.seriale INTO v_seriale FROM magazzino.assets s WHERE s.id = v_mov.asset_id;
                IF v_mov.qta > 0 THEN
                    SELECT x.magazzino_id, sum(x.qta) INTO v_pos_mag_id, v_pos_qta
                      FROM (SELECT mv.magazzino_id, mv.qta
                              FROM magazzino.movimenti mv
                             WHERE mv.asset_id = v_mov.asset_id
                            UNION ALL
                            SELECT p.magazzino_id, p.qta
                              FROM jsonb_to_recordset(v_prima)
                                   AS p(magazzino_id bigint, asset_id bigint, qta numeric)
                             WHERE p.asset_id = v_mov.asset_id) x
                     GROUP BY x.magazzino_id
                    HAVING sum(x.qta) <> 0
                     ORDER BY sum(x.qta) DESC, x.magazzino_id
                     LIMIT 1;
                    IF FOUND THEN
                        SELECT mg.codice INTO v_mag_codice FROM magazzino.magazzini mg WHERE mg.id = v_pos_mag_id;
                        v_ser_dettaglio := jsonb_build_object('asset_id', v_mov.asset_id,
                                                              'posizione_magazzino_id', v_pos_mag_id,
                                                              'posizione_qta', v_pos_qta);
                        v_ser_dove := 'gia'' presente nel magazzino '
                                      || COALESCE(v_mag_codice::text, v_pos_mag_id::text);
                    END IF;
                ELSE
                    SELECT COALESCE(sum(x.qta), 0) INTO v_pos_qta
                      FROM (SELECT mv.qta
                              FROM magazzino.movimenti mv
                             WHERE mv.asset_id = v_mov.asset_id
                               AND mv.magazzino_id = v_mov.magazzino_id
                            UNION ALL
                            SELECT p.qta
                              FROM jsonb_to_recordset(v_prima)
                                   AS p(magazzino_id bigint, asset_id bigint, qta numeric)
                             WHERE p.asset_id = v_mov.asset_id
                               AND p.magazzino_id = v_mov.magazzino_id) x;
                    IF v_pos_qta <> 1 THEN
                        SELECT mg.codice INTO v_mag_codice FROM magazzino.magazzini mg WHERE mg.id = v_mov.magazzino_id;
                        v_ser_dettaglio := jsonb_build_object('asset_id', v_mov.asset_id,
                                                              'magazzino_id', v_mov.magazzino_id,
                                                              'posizione_qta', v_pos_qta);
                        v_ser_dove := 'assente dal magazzino '
                                      || COALESCE(v_mag_codice::text, v_mov.magazzino_id::text);
                    END IF;
                END IF;
            END IF;

            -- Il seriale fuori posto e' un motivo di QUESTA check, non di una
            -- primitiva: nasce completo qui, con la sua reason e la sua chiave,
            -- e non passa da script.fn_motivo_delegato (niente riga_reason: non
            -- c'e' un motivo di partenza da tracciare).
            IF v_ser_dettaglio IS NOT NULL THEN
                v_motivi := v_motivi || jsonb_build_object(
                    'codice',     'E_MAG_ASSET_POSIZIONE_INCOERENTE',
                    'reason',     'SERIALE_FUORI_POSTO',
                    'reason_key', 'magazzino.documenti_interni.registra_reason.seriale_fuori_posto',
                    'dettaglio',  v_ser_dettaglio
                                  || jsonb_build_object('famiglia', p_famiglia,
                                                        'documento_id', p_documento_id,
                                                        'riga_id', v_mov.riga_id,
                                                        'causale', v_mov.causale,
                                                        'gia_spostato', 0),
                    -- «Il seriale %s non puo' fare questo movimento: a registro
                    --  risulta %s.»: il seriale e dove sta.
                    'valori',     jsonb_build_array(
                                      COALESCE(v_seriale::text, v_mov.asset_id::text),
                                      v_ser_dove));
                RETURN v_motivi;
            END IF;

            -- (b) In uscita, salvo una causale che ammette la giacenza negativa.
            IF v_mov.qta < 0
               AND NOT COALESCE((SELECT c.consente_stock_negativo
                                   FROM magazzino.causali c
                                  WHERE c.codice_interno = v_mov.causale), false) THEN
                -- Il fisico nella posizione: le stesse dimensioni della primitiva.
                SELECT COALESCE(sum(p.qta), 0) INTO v_gia_pos
                  FROM jsonb_to_recordset(v_prima)
                       AS p(magazzino_id bigint, articolo_id uuid, lotto_id bigint,
                            asset_id bigint, ubicazione_id bigint, qta numeric)
                 WHERE p.magazzino_id = v_mov.magazzino_id
                   AND p.articolo_id  = v_mov.articolo_id
                   AND (v_mov.asset_id      IS NULL OR p.asset_id      = v_mov.asset_id)
                   AND (v_mov.lotto_id      IS NULL OR p.lotto_id      = v_mov.lotto_id)
                   AND (v_mov.ubicazione_id IS NULL OR p.ubicazione_id = v_mov.ubicazione_id);
                IF -v_mov.qta - v_gia_pos > 0 THEN
                    v_primo := script.fn_check_disponibilita_uscita(
                                   p_magazzino_id   => v_mov.magazzino_id,
                                   p_articolo_id    => v_mov.articolo_id,
                                   p_qta_uscita     => -v_mov.qta - v_gia_pos,
                                   p_lotto_id       => v_mov.lotto_id,
                                   p_asset_id       => v_mov.asset_id,
                                   p_ubicazione_id  => v_mov.ubicazione_id,
                                   p_ignora_blocchi => true) -> 0;
                    IF v_primo IS NOT NULL THEN
                        -- La frase coi numeri della primitiva: la giacenza al
                        -- momento del movimento e la quantita' della riga.
                        v_primo := jsonb_set(jsonb_set(v_primo,
                            '{valori,2}', to_jsonb(trim_scale((v_primo #>> '{dettaglio,fisico}')::numeric + v_gia_pos)::text)),
                            '{valori,3}', to_jsonb(trim_scale(-v_mov.qta)::text));
                    END IF;
                END IF;

                -- I blocchi, alla grana dell'articolo nel magazzino.
                IF v_primo IS NULL AND NOT v_mov.ignora_blocchi THEN
                    SELECT COALESCE(sum(p.qta), 0) INTO v_gia_art
                      FROM jsonb_to_recordset(v_prima)
                           AS p(magazzino_id bigint, articolo_id uuid, qta numeric)
                     WHERE p.magazzino_id = v_mov.magazzino_id
                       AND p.articolo_id  = v_mov.articolo_id;
                    IF -v_mov.qta - v_gia_art > 0 THEN
                        v_primo := script.fn_check_disponibilita_uscita(
                                       p_magazzino_id   => v_mov.magazzino_id,
                                       p_articolo_id    => v_mov.articolo_id,
                                       p_qta_uscita     => -v_mov.qta - v_gia_art) -> 0;
                        IF v_primo ->> 'codice' = 'E_MAG_MERCE_BLOCCATA' THEN
                            v_primo := jsonb_set(jsonb_set(v_primo,
                                '{valori,2}', to_jsonb(trim_scale((v_primo #>> '{dettaglio,disponibile}')::numeric + v_gia_art)::text)),
                                '{valori,4}', to_jsonb(trim_scale(-v_mov.qta)::text));
                        ELSIF v_primo IS NOT NULL THEN
                            v_primo := jsonb_set(jsonb_set(v_primo,
                                '{valori,2}', to_jsonb(trim_scale((v_primo #>> '{dettaglio,fisico}')::numeric + v_gia_art)::text)),
                                '{valori,3}', to_jsonb(trim_scale(-v_mov.qta)::text));
                        END IF;
                    END IF;
                END IF;
            END IF;

            IF v_primo IS NOT NULL THEN
                -- La merce della primitiva si veste da MERCE_NON_DISPONIBILE,
                -- e la sua reason (giacenza, blocchi) resta in riga_reason.
                v_motivi := v_motivi || script.fn_motivo_delegato(
                    v_primo,
                    jsonb_build_object('reason',     'MERCE_NON_DISPONIBILE',
                                       'reason_key', 'magazzino.documenti_interni.registra_reason.merce_non_disponibile'),
                    jsonb_build_object('famiglia', p_famiglia,
                                       'documento_id', p_documento_id,
                                       'riga_id', v_mov.riga_id,
                                       'causale', v_mov.causale,
                                       'gia_spostato', COALESCE(v_gia_pos, 0)));
                RETURN v_motivi;
            END IF;

            v_prima := v_prima || jsonb_build_object(
                'magazzino_id', v_mov.magazzino_id, 'articolo_id', v_mov.articolo_id,
                'lotto_id', v_mov.lotto_id, 'asset_id', v_mov.asset_id,
                'ubicazione_id', v_mov.ubicazione_id, 'qta', v_mov.qta);
            v_gia_pos := NULL;
        END LOOP;
    END IF;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_documento_interno_registrabile(p_famiglia text, p_documento_id bigint)
IS 'I motivi che impediscono di REGISTRARE un documento interno di magazzino (p_famiglia = INVENTARIO | RETTIFICA | TRASFERIMENTO). Funzione PURA: torna [] se si può registrare, altrimenti un array con il primo motivo {codice, reason, reason_key, dettaglio, valori}. Nell''ordine: (1) stato diverso da CONFIRM (E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA, reason DOCUMENTO_NON_CONFERMATO | DOCUMENTO_GIA_REGISTRATO | DOCUMENTO_ANNULLATO); (2) nessuna riga (E_MAG_DOCUMENTO_SENZA_RIGHE); (3) un inventario il cui giorno non è finito, anche futuro (E_MAG_INVENTARIO_GIORNO_APERTO, reason GIORNO_NON_FINITO); (4) una riga che la primitiva rifiuterebbe: codice e valori del primo motivo di script.fn_check_riga_magazzino, reason RIGHE_NON_POSTABILI; per il trasferimento le domande sono tre, le due ubicazioni nello stesso magazzino (E_MAG_TRASFERIMENTO_STESSA_POSIZIONE), la partenza e l''arrivo; (5) il giorno del documento chiuso per un suo articolo da un inventario registrato, in ogni magazzino che il documento tocca (E_MAG_REGISTRO_CHIUSO da script.fn_check_registro_chiuso, reason REGISTRO_CHIUSO); (6) la merce: per l''inventario una differenza negativa maggiore della merce che la posizione ha adesso (il codice di script.fn_check_disponibilita_uscita, senza i blocchi, reason MERCE_GIA_USCITA); per rettifica e trasferimento i movimenti che la registrazione scriverebbe, nel suo ordine (righe per id, nel trasferimento l''uscita prima dell''entrata), ognuno sulla giacenza di adesso piu'' cio'' che i precedenti hanno gia'' spostato, con le domande e i codici della primitiva: il seriale in entrata non dentro da nessuna parte e in uscita presente qui (E_MAG_ASSET_POSIZIONE_INCOERENTE, reason SERIALE_FUORI_POSTO), in uscita il fisico della posizione e, salvo per la rettifica e per il trasferimento nello stesso magazzino, i blocchi dell''articolo (E_MAG_GIACENZA_INSUFFICIENTE, E_MAG_MERCE_BLOCCATA, reason MERCE_NON_DISPONIBILE), con nella frase la giacenza al momento del movimento e la quantita'' della riga. Chiavi i18n: magazzino.documenti_interni.registra_reason.{non_confermato, gia_registrato, annullato, senza_righe, giorno_non_finito, righe_non_postabili, registro_chiuso, merce_gia_uscita, merce_non_disponibile, seriale_fuori_posto}. Tabelle e colonne le legge dal registro delle famiglie, magazzino.fn_documento_interno_famiglia (famiglia sconosciuta: E_MAG_CHIAMATA_NON_VALIDA). La chiamano i tre verbi di registrazione (magazzino.fn_posta_inventario, fn_posta_rettifica, fn_posta_trasferimento) e la capability script.fn_available_actions_documento_interno: il pulsante non promette ciò che il verbo rifiuta. I motivi che vengono da una primitiva (la riga, il giorno chiuso, la merce) tengono il suo codice e i suoi valori, con reason e reason_key del documento, e nel dettaglio quello della primitiva, famiglia, documento_id, riga_id, riga_reason e riga_reason_key (script.fn_motivo_delegato): riga_reason dice la reason della primitiva, per esempio GIACENZA_INSUFFICIENTE o MERCE_BLOCCATA_PER_ALTRI sotto MERCE_NON_DISPONIBILE. Il seriale fuori posto non viene da una primitiva: il motivo lo compone questa funzione, e nel dettaglio porta asset_id, la posizione trovata, famiglia, documento_id, riga_id, causale e gia_spostato, senza riga_reason. Il primo articolo col giorno chiuso lo trova script.fn_primo_registro_chiuso, nell''ordine delle righe; la riga del motivo è la prima riga con quell''articolo. INVOKER e STABLE: un documento fuori perimetro solleva E_MAG_DOCUMENTO_NON_TROVATO, mai [].';
```

</div>

---
{% include-markdown "signature-core.md" %}
