{% include-markdown "it/dbzero/pagamenti/manual/fn_registra_distinta_interna.md" %}
# ⚙️ Funzione `fn_registra_distinta_interna`

```sql
CREATE FUNCTION fn_registra_distinta_interna(p_contabile_id bigint, p_righe_abbinate integer, p_totale_abbinate numeric, p_righe_sospese integer, p_totale_sospese numeric)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_registra_distinta_interna(p_contabile_id bigint, p_righe_abbinate integer DEFAULT NULL::integer, p_totale_abbinate numeric DEFAULT NULL::numeric, p_righe_sospese integer DEFAULT NULL::integer, p_totale_sospese numeric DEFAULT NULL::numeric)
 RETURNS TABLE(movimenti_creati integer, righe_postate integer, righe_da_attribuire integer, righe_scartate integer, totale_postato numeric, totale_da_attribuire numeric, esito text)
 LANGUAGE plpgsql
AS $function$
-- Scopo: registrare una distinta contabile — i movimenti, lo stato di
--   ogni riga, la chiusura della testata — in una transazione.
-- Chiamanti: pagamenti.fn_posta_contabile, pagamenti.fn_ripensa_righe
--   (SECURITY DEFINER). ⛔ Nessuna porta qui: permesso, GUC spente e
--   perimetro li fa il verbo; il nucleo e' riservato (niente EXECUTE
--   all'app) e gira coi diritti del verbo.
-- ⭐ Il percorso della riga lo dice il CATALOGO: lo stato di partenza
--   porta codice_interno_alla_registrazione, lo stato d'arrivo dice se
--   ha un movimento (ha_movimento) e se pretende la fattura
--   (richiede_abbinamento). Nessun letterale di stato di riga qui.
DECLARE
    v_stato              pagamenti.vendite_contabili_stati.codice_interno%TYPE;
    v_stato_label        pagamenti.vendite_contabili_stati.descrizione%TYPE;
    v_registrabile       pagamenti.vendite_contabili_stati.is_registrabile%TYPE;
    v_codice             pagamenti.vendite_contabili.codice%TYPE;
    v_centro_id          pagamenti.vendite_contabili.centro_riscossione_id%TYPE;
    v_data_contabile     pagamenti.vendite_contabili.data_contabile%TYPE;
    v_importo_dichiarato pagamenti.vendite_contabili.importo_dichiarato%TYPE;
    v_stato_chiusa_id    pagamenti.vendite_contabili_stati.id%TYPE;
    v_data_operativa     pagamenti.vendite_movimenti.data_registrazione%TYPE;
    -- NUDI di proposito: conteggi, non colonne.
    v_righe_abbinate     integer;
    v_righe_sospese      integer;
    v_senza_abbinamento  integer;
    v_movimenti          integer := 0;
    v_postate            integer := 0;
    v_da_attribuire      integer := 0;
    v_scartate           integer := 0;
    v_totale_abbinate    pagamenti.vendite_contabili_righe.importo%TYPE;
    v_totale_sospese     pagamenti.vendite_contabili_righe.importo%TYPE;
    v_totale_postato     pagamenti.vendite_contabili_righe.importo%TYPE := 0;
    v_totale_da_attribuire pagamenti.vendite_contabili_righe.importo%TYPE := 0;
    -- ⚠️ `colonna%TYPE[]` non esiste in PostgreSQL: qui il tipo resta
    --    esplicito. Porta id di vendite_contabili_righe.
    v_righe_ids          bigint[];
BEGIN
    -- =========================================================
    -- 1) GUARD DI PARAMETRO
    --    Un id nullo o non positivo lo produce solo un chiamante
    --    rotto (TECNICO). La dichiarazione e' UNA cosa sola: le
    --    due coppie insieme, o nessuna (il chiamante interno).
    -- =========================================================
    IF p_contabile_id IS NULL OR p_contabile_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_registra_distinta_interna',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_contabile_id', 'valore', p_contabile_id),
            NULL::uuid,
            'pagamenti.fn_registra_distinta_interna',
            'p_contabile_id obbligatorio e maggiore di zero');
    END IF;

    IF num_nulls(p_righe_abbinate, p_totale_abbinate,
                 p_righe_sospese, p_totale_sospese) NOT IN (0, 4)
       OR p_righe_abbinate < 0 OR p_righe_sospese < 0
    THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_registra_distinta_interna',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'p_righe_abbinate',  p_righe_abbinate,
                'p_totale_abbinate', p_totale_abbinate,
                'p_righe_sospese',   p_righe_sospese,
                'p_totale_sospese',  p_totale_sospese),
            NULL::uuid,
            'pagamenti.fn_registra_distinta_interna',
            'la dichiarazione sono quattro valori non negativi, tutti o nessuno');
    END IF;

    -- =========================================================
    -- 2) LOCK DELLA TESTATA, poi delle RIGHE (S-B3)
    --    La testata impedisce due registrazioni in parallelo; le
    --    righe, che una riga cambi fra il conteggio e la scrittura.
    --    Le righe in ordine di id: lo stesso ordine per tutti, niente
    --    incroci fra due transazioni.
    -- =========================================================
    -- La riga si blocca da sola, poi si legge lo stato: in una frase sola, dopo
    -- un'attesa, il join cercherebbe ancora lo stato di prima e non troverebbe
    -- piu' la riga («non esiste» al posto del motivo vero).
    PERFORM 1
       FROM pagamenti.vendite_contabili c
      WHERE c.id = p_contabile_id
        FOR UPDATE;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_registra_distinta_interna',
            'E_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_id', p_contabile_id),
            NULL::uuid,
            p_contabile_id::text);
    END IF;

    SELECT s.codice_interno, s.descrizione, s.is_registrabile, c.codice,
           c.centro_riscossione_id, c.data_contabile, c.importo_dichiarato
      INTO v_stato, v_stato_label, v_registrabile, v_codice,
           v_centro_id, v_data_contabile, v_importo_dichiarato
      FROM pagamenti.vendite_contabili c
      JOIN pagamenti.vendite_contabili_stati s ON s.id = c.stato_id
     WHERE c.id = p_contabile_id;

    PERFORM 1
       FROM pagamenti.vendite_contabili_righe cr
      WHERE cr.contabile_id = p_contabile_id
      ORDER BY cr.id
        FOR UPDATE;

    -- =========================================================
    -- 3) GUARD DI STATO
    --    Si registra solo da uno stato is_registrabile (oggi la
    --    VALIDATA). Fail-closed: uno stato non classificato no.
    -- =========================================================
    IF v_registrabile IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_registra_distinta_interna',
            'E_CONTABILE_NON_REGISTRABILE',
            jsonb_build_object(
                'contabile_id', p_contabile_id,
                'codice',       v_codice,
                'stato',        v_stato),
            NULL::uuid,
            v_codice,
            lower(v_stato_label));
    END IF;

    -- =========================================================
    -- 4) LA DISTINTA E' ANCORA VALIDABILE
    --    Righe tutte lavorate e totale dichiarato che quadra:
    --    la sede e' la check della validazione, e si ripete
    --    perche' fra la validazione e adesso le righe possono
    --    essere cambiate. ⭐ Dopo la registrazione nessuna riga
    --    si lavora piu' (Q20 (a)): una non lavorata resterebbe
    --    li' per sempre.
    -- =========================================================
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'database',
        'pagamenti.fn_registra_distinta_interna',
        script.fn_check_contabile_validabile(p_contabile_id, v_importo_dichiarato),
        NULL,
        NULL::uuid,
        jsonb_build_object('contabile_id', p_contabile_id, 'codice', v_codice));

    -- =========================================================
    -- 5) LA PARTIZIONE, e la DICHIARAZIONE di chi registra
    --    Abbinate: le righe il cui stato alla registrazione
    --    pretende la fattura. Sospese: quelle il cui stato alla
    --    registrazione non la pretende. Le altre (le scartate)
    --    restano come sono.
    --    ⚠️ Si rifiuta PRIMA di scrivere: la registrazione non si
    --    torna indietro.
    -- =========================================================
    SELECT COUNT(*) FILTER (WHERE arrivo.richiede_abbinamento IS TRUE)::integer,
           COALESCE(SUM(cr.importo) FILTER (WHERE arrivo.richiede_abbinamento IS TRUE), 0),
           COUNT(*) FILTER (WHERE arrivo.richiede_abbinamento IS NOT TRUE)::integer,
           COALESCE(SUM(cr.importo) FILTER (WHERE arrivo.richiede_abbinamento IS NOT TRUE), 0),
           COUNT(*) FILTER (WHERE arrivo.richiede_abbinamento IS TRUE
                              AND num_nulls(cr.fattura_id, cr.billing_account_id) > 0)::integer
      INTO v_righe_abbinate, v_totale_abbinate,
           v_righe_sospese, v_totale_sospese,
           v_senza_abbinamento
      FROM pagamenti.vendite_contabili_righe cr
      JOIN pagamenti.vendite_contabili_righe_stati partenza ON partenza.id = cr.stato_id
      JOIN pagamenti.vendite_contabili_righe_stati arrivo
        ON arrivo.codice_interno = partenza.codice_interno_alla_registrazione
     WHERE cr.contabile_id = p_contabile_id
       AND cr.attivo IS TRUE;

    IF p_righe_abbinate IS NOT NULL
       AND (p_righe_abbinate <> v_righe_abbinate
            OR p_totale_abbinate IS DISTINCT FROM v_totale_abbinate) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_registra_distinta_interna',
            'E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE',
            jsonb_build_object(
                'contabile_id',  p_contabile_id,
                'codice',        v_codice,
                'gruppo',        'abbinate',
                'righe_attese',  p_righe_abbinate,
                'totale_atteso', p_totale_abbinate,
                'righe_pronte',  v_righe_abbinate,
                'totale_pronte', v_totale_abbinate),
            NULL::uuid,
            v_codice,
            'abbinate',
            p_righe_abbinate::text,
            p_totale_abbinate::text,
            v_righe_abbinate::text,
            v_totale_abbinate::text);
    END IF;

    IF p_righe_sospese IS NOT NULL
       AND (p_righe_sospese <> v_righe_sospese
            OR p_totale_sospese IS DISTINCT FROM v_totale_sospese) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_registra_distinta_interna',
            'E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE',
            jsonb_build_object(
                'contabile_id',  p_contabile_id,
                'codice',        v_codice,
                'gruppo',        'sospese',
                'righe_attese',  p_righe_sospese,
                'totale_atteso', p_totale_sospese,
                'righe_pronte',  v_righe_sospese,
                'totale_pronte', v_totale_sospese),
            NULL::uuid,
            v_codice,
            'sospese',
            p_righe_sospese::text,
            p_totale_sospese::text,
            v_righe_sospese::text,
            v_totale_sospese::text);
    END IF;

    -- Il rifiuto parlante: da una riga che va alla fattura senza
    -- fattura non si deriva un movimento. Lo direbbe la sincronia,
    -- ma piu' tardi e parlando del movimento.
    IF v_senza_abbinamento > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_registra_distinta_interna',
            'E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO',
            jsonb_build_object(
                'contabile_id', p_contabile_id,
                'codice',       v_codice,
                'quante',       v_senza_abbinamento),
            NULL::uuid,
            'registrata',
            'la fattura e il cliente');
    END IF;

    -- =========================================================
    -- 6) LO STATO DELLA TESTATA REGISTRATA, letto per
    --    codice_interno. Nessun ripiego: mancante = configurazione
    --    rotta, e si dice.
    -- =========================================================
    SELECT s.id INTO v_stato_chiusa_id
      FROM pagamenti.vendite_contabili_stati s
     WHERE s.codice_interno = 'CHIUSA' AND s.attivo IS TRUE
     LIMIT 1;

    IF v_stato_chiusa_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_registra_distinta_interna',
            'E_CONTABILE_STATO_NON_CONFIGURATO',
            jsonb_build_object('codice_interno', 'CHIUSA', 'catalogo', 'vendite_contabili_stati'),
            NULL::uuid,
            'CHIUSA');
    END IF;

    v_data_operativa := script.fn_data_operativa();

    -- =========================================================
    -- 7) LE SOSPESE perdono la fattura provvisoria
    --    Il denaro da attribuire non e' di nessuna fattura: la
    --    fattura, il cliente e la rata messi in prova si tolgono
    --    PRIMA del movimento, che li copia dalla riga.
    -- =========================================================
    UPDATE pagamenti.vendite_contabili_righe cr
       SET fattura_id         = NULL,
           billing_account_id = NULL,
           scadenza_id        = NULL,
           forzata            = false,
           motivo_forzatura   = NULL
      FROM pagamenti.vendite_contabili_righe_stati partenza
      JOIN pagamenti.vendite_contabili_righe_stati arrivo
        ON arrivo.codice_interno = partenza.codice_interno_alla_registrazione
     WHERE partenza.id = cr.stato_id
       AND cr.contabile_id = p_contabile_id
       AND cr.attivo IS TRUE
       AND arrivo.richiede_abbinamento IS NOT TRUE
       AND (num_nulls(cr.fattura_id, cr.billing_account_id, cr.scadenza_id) < 3
            OR cr.forzata IS TRUE);

    -- =========================================================
    -- 8) PRIMO STATEMENT — i MOVIMENTI
    --    Uno per ogni riga il cui stato alla registrazione ha un
    --    movimento. fattura_id, billing_account_id, contabile_id e
    --    scadenza_id li deriva dalla riga la sincronia; l'importo
    --    deve essere quello della riga. data_registrazione e' il
    --    giorno operativo (Q9 (a)), data_contabile la data della
    --    distinta, data_effettiva il giorno del pagamento.
    --    centro_riscossione_id distingue la cassa dai centri interni.
    -- =========================================================
    WITH ins AS (
        INSERT INTO pagamenti.vendite_movimenti (
            contabile_riga_id, data_effettiva, data_registrazione,
            data_contabile, data_valuta, data_contabilizzazione,
            importo, centro_riscossione_id, meta)
        SELECT cr.id,
               COALESCE(cr.data_pagamento, v_data_contabile),
               v_data_operativa,
               v_data_contabile,
               cr.data_valuta,
               v_data_operativa,
               cr.importo,
               v_centro_id,
               jsonb_build_object('origine', 'POSTING', 'contabile_codice', v_codice)
          FROM pagamenti.vendite_contabili_righe cr
          JOIN pagamenti.vendite_contabili_righe_stati partenza ON partenza.id = cr.stato_id
          JOIN pagamenti.vendite_contabili_righe_stati arrivo
            ON arrivo.codice_interno = partenza.codice_interno_alla_registrazione
         WHERE cr.contabile_id = p_contabile_id
           AND cr.attivo IS TRUE
           AND arrivo.ha_movimento IS TRUE
        RETURNING 1
    )
    SELECT COUNT(*)::integer INTO v_movimenti FROM ins;

    -- =========================================================
    -- 9) SECONDO STATEMENT — le RIGHE nel loro stato alla
    --    registrazione. Statement separato: il guard del movimento
    --    (trgfn_vendite_contabili_righe_guard_movimento) deve
    --    vedere i movimenti appena scritti.
    --    ⭐ E' questo UPDATE a portare a ESEGUITO l'atto del fondo
    --    fattura delle righe che ne vengono.
    -- =========================================================
    WITH upd AS (
        UPDATE pagamenti.vendite_contabili_righe cr
           SET stato_id = arrivo.id
          FROM pagamenti.vendite_contabili_righe_stati partenza
          JOIN pagamenti.vendite_contabili_righe_stati arrivo
            ON arrivo.codice_interno = partenza.codice_interno_alla_registrazione
         WHERE partenza.id = cr.stato_id
           AND cr.contabile_id = p_contabile_id
           AND cr.attivo IS TRUE
        RETURNING cr.id, cr.importo, arrivo.richiede_abbinamento
    )
    SELECT COUNT(*) FILTER (WHERE upd.richiede_abbinamento IS TRUE)::integer,
           COALESCE(SUM(upd.importo) FILTER (WHERE upd.richiede_abbinamento IS TRUE), 0),
           COUNT(*) FILTER (WHERE upd.richiede_abbinamento IS NOT TRUE)::integer,
           COALESCE(SUM(upd.importo) FILTER (WHERE upd.richiede_abbinamento IS NOT TRUE), 0),
           array_agg(upd.id)
      INTO v_postate, v_totale_postato, v_da_attribuire, v_totale_da_attribuire, v_righe_ids
      FROM upd;

    -- Le altre righe attive: lavorate senza esito alla
    -- registrazione, cioe' le scartate.
    SELECT COUNT(*)::integer
      INTO v_scartate
      FROM pagamenti.vendite_contabili_righe cr
     WHERE cr.contabile_id = p_contabile_id
       AND cr.attivo IS TRUE
       AND cr.id <> ALL (COALESCE(v_righe_ids, '{}'::bigint[]));

    -- =========================================================
    -- 10) CONFERMA E CHIUSURA — sempre, anche a zero movimenti
    --     (Q10 (a)). La conferma e' l'atto di registrare: il
    --     COALESCE tiene la prima volta. Chi conferma e'
    --     l'operatore di sessione, non il ruolo del database.
    -- =========================================================
    UPDATE pagamenti.vendite_contabili c
       SET data_conferma = COALESCE(c.data_conferma, now()),
           user_conferma = COALESCE(c.user_conferma, script.fn_nome_utente_di_sessione()),
           stato_id      = v_stato_chiusa_id
     WHERE c.id = p_contabile_id;

    RETURN QUERY SELECT v_movimenti, v_postate, v_da_attribuire, v_scartate,
                        COALESCE(v_totale_postato, 0),
                        COALESCE(v_totale_da_attribuire, 0),
                        CASE WHEN v_movimenti > 0 THEN 'POSTATA'
                             ELSE 'NULLA_DA_POSTARE' END::text;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_registra_distinta_interna(p_contabile_id bigint, p_righe_abbinate integer, p_totale_abbinate numeric, p_righe_sospese integer, p_totale_sospese numeric)
IS 'Nucleo della registrazione di una distinta contabile, comune ai verbi che registrano: pagamenti.fn_posta_contabile e pagamenti.fn_ripensa_righe. Riservato: nessun EXECUTE all''app, nessuna porta propria (permesso, GUC spente e perimetro li fa il verbo), INVOKER coi diritti del verbo DEFINER. Blocca la testata e poi le righe (FOR UPDATE, in ordine di id); rifiuta uno stato non is_registrabile (E_CONTABILE_NON_REGISTRABILE); ripete la check della validazione (script.fn_check_contabile_validabile: righe tutte lavorate, totale dichiarato che quadra), perche'' dopo la registrazione nessuna riga si lavora piu''. Ogni riga attiva va nel suo stato alla registrazione (catalogo vendite_contabili_righe_stati.codice_interno_alla_registrazione): quella il cui stato d''arrivo pretende la fattura (ABBINATA -> POSTATA) col movimento sulla fattura; quella il cui stato d''arrivo non la pretende (SOSPESA -> DA_ATTRIBUIRE) col movimento senza fattura, dopo aver svuotato la fattura, il cliente e la rata provvisori. Le altre (le scartate) restano come sono. Prima i movimenti, poi gli stati: il guard del movimento lo pretende. Il movimento porta il giorno operativo in data_registrazione, la data della distinta in data_contabile, il giorno del pagamento in data_effettiva, il centro della distinta. La dichiarazione (due coppie: righe e totale delle abbinate, righe e totale delle sospese) e'' facoltativa qui, per il chiamante interno: tutte e quattro o nessuna (E_PAGAMENTI_CHIAMATA_NON_VALIDA); se c''e'' e non corrisponde, E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE prima di scrivere. Chiude sempre, anche a zero movimenti: data_conferma, user_conferma (l''operatore di sessione), stato CHIUSA. Ritorna movimenti_creati, righe_postate, righe_da_attribuire, righe_scartate, totale_postato, totale_da_attribuire, esito (POSTATA se ha scritto movimenti, NULLA_DA_POSTARE altrimenti).';
```

</div>

---
{% include-markdown "signature-core.md" %}
