{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_righe_guard_rata.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_righe_guard_rata`

```sql
CREATE FUNCTION trgfn_vendite_contabili_righe_guard_rata()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_rata()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_coerente       boolean;  -- la risposta di una check: nessuna colonna
    v_postabile      pagamenti.vendite_contabili_righe_stati.is_postabile%TYPE;
    v_saldo          vendite.fatture_scadenze.importo%TYPE;
    v_in_lavorazione pagamenti.vendite_contabili_righe.importo%TYPE;
    v_residuo        vendite.fatture_scadenze.importo%TYPE;
    -- NUDO di proposito: una frase, non una colonna.
    v_dove           text;
    v_origine        pagamenti.vendite_contabili.origine%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Due domande sulla destinazione della riga, con due esiti
    --   opposti:
    --     COERENZA  — «la rata è di questa fattura?» → RIFIUTA
    --     CAPIENZA  — «c'è ancora spazio?»           → SEGNALA
    --   La capienza si chiede sulla rata, se la riga la indica;
    --   senza rata, sul residuo del documento.
    --
    -- ⭐ Un guard solo e non due: la seconda domanda ha senso
    --    solo se la prima è passata, e due BEFORE ROW separati
    --    girerebbero in ordine ALFABETICO — che qui non è
    --    l'ordine giusto.
    --
    -- Uso: BEFORE INSERT OR UPDATE FOR EACH ROW
    -- =========================================================

    -- Su UPDATE si guarda solo se è cambiato qualcosa che conta.
    IF TG_OP = 'UPDATE'
       AND NEW.scadenza_id IS NOT DISTINCT FROM OLD.scadenza_id
       AND NEW.fattura_id  IS NOT DISTINCT FROM OLD.fattura_id
       AND NEW.importo     IS NOT DISTINCT FROM OLD.importo
       AND NEW.stato_id    IS NOT DISTINCT FROM OLD.stato_id
       AND NEW.attivo      IS NOT DISTINCT FROM OLD.attivo
       AND NEW.forzata     IS NOT DISTINCT FROM OLD.forzata
    THEN
        RETURN NEW;
    END IF;

    -- =====================================================
    -- 1) COERENZA — e si RIFIUTA
    --
    -- ⚠️ La domanda si fa FUORI dalla row security: un guard che
    --    leggesse le scadenze sotto RLS non distinguerebbe «non
    --    appartiene» da «non la vedo», e rifiuterebbe una cosa
    --    vera dicendone una falsa.
    --
    -- ⭐ Una rata SENZA fattura non è incoerente: è INCOMPLETA, e
    --    a dirlo è il guard sui dati quando lo stato lo pretende
    --    («per portare la riga in ABBINATA servono la fattura e
    --    il cliente»). Parlare qui vorrebbe dire rispondere
    --    «la rata non è di quella fattura» a chi la fattura non
    --    l'ha ancora messa: vero, e inutile.
    --    ⚠️ I BEFORE ROW girano in ordine ALFABETICO, quindi
    --    questo guard parla PRIMA di quello sui dati: tacere qui
    --    è ciò che lascia parlare il messaggio giusto.
    -- =====================================================
    IF NEW.fattura_id IS NULL THEN
        RETURN NEW;
    END IF;

    -- Senza rata non c'è coerenza da chiedere: la funzione non si chiama.
    IF NEW.scadenza_id IS NULL THEN
        v_coerente := true;
    ELSE
        v_coerente := script.fn_check_scadenza_di_fattura(NEW.scadenza_id, NEW.fattura_id);
    END IF;

    IF COALESCE(v_coerente, false) IS FALSE THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_righe_guard_rata',
            'E_RIGA_CONTABILE_RATA_INCOERENTE',
            jsonb_build_object(
                'campo',             'scadenza_id',
                'contabile_riga_id', NEW.id,
                'contabile_id',      NEW.contabile_id,
                'scadenza_id',       NEW.scadenza_id,
                'fattura_id',        NEW.fattura_id),
            NULL::uuid,
            -- ⚠️ Si passa l'ID e non «la rata 3 del 30/09 della
            --    fattura 2026/118»: quella rata è di un ALTRO
            --    documento, che può non essere di questo
            --    operatore. La coerenza si chiede fuori dalla row
            --    security proprio per non far uscire niente:
            --    raccontarne i dati nel messaggio disferebbe la
            --    ragione per cui è fatta così.
            NEW.scadenza_id::text);
    END IF;

    -- =====================================================
    -- 2) CAPIENZA — solo se la riga occupa spazio davvero
    --
    -- 🔴 Se si guardasse a ogni cambio di stato, portare a
    --    SCARTATA una riga sospesa — cioè TOGLIERLA di mezzo —
    --    verrebbe rifiutata perché nel frattempo un'altra riga ha
    --    occupato lo spazio: si rifiuterebbe un gesto che libera.
    -- =====================================================
    IF NEW.attivo IS NOT TRUE THEN
        RETURN NEW;
    END IF;

    -- Un importo zero non occupa spazio: a rifiutarlo e' il vincolo della
    -- colonna. Chiedere qui la capienza proporrebbe una conferma a chi,
    -- confermando, incontrerebbe il rifiuto vero.
    IF NEW.importo = 0 THEN
        RETURN NEW;
    END IF;

    -- ⭐ Rev 2026-12-14 (giro 2b): lo STORNO del ripensamento toglie
    --    dalla rata cio' che la riga ripensata ci aveva messo, con
    --    l'importo di segno opposto. Per la regola sarebbe «il verso
    --    sbagliato» su una rata saldata: si rifiuterebbe un gesto che
    --    LIBERA, come per lo scarto qui sopra. La coerenza l'ha gia'
    --    chiesta. Il valore e' del vincolo CHECK della colonna.
    IF NEW.ruolo_ripensamento = 'STORNO' THEN
        RETURN NEW;
    END IF;

    SELECT s.is_postabile
      INTO v_postabile
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.id = NEW.stato_id;

    IF COALESCE(v_postabile, false) IS FALSE THEN
        RETURN NEW;
    END IF;

    -- ⭐ In fila sulla fattura PRIMA di leggere lo spazio, e prima di
    --    guardare la forzatura: anche una riga forzata lo occupa, e
    --    chi arriva insieme deve vederla.
    PERFORM pagamenti.fn_prendi_lucchetti_fatture(ARRAY[NEW.fattura_id]);

    -- ⭐ Chi ha già dichiarato di sapere che non ci rientra è
    --    passato di qui una volta: non glielo si richiede.
    IF NEW.forzata IS TRUE THEN
        RETURN NEW;
    END IF;

    -- Lo spazio che c'era PRIMA di questa riga. La formula sta
    -- in una funzione sola: due copie della regola darebbero
    -- prima o poi due risposte diverse alla stessa domanda.
    IF NEW.scadenza_id IS NOT NULL THEN
        SELECT r.saldo, r.in_lavorazione
          INTO v_saldo, v_in_lavorazione
          FROM pagamenti.fn_get_saldo_rata(NEW.scadenza_id, NEW.id) r;
    ELSE
        -- ⭐ La riga che il sistema scrive sotto una GENERATA (il fondo,
        --    l'atto di sistemazione) porta l'importo del suo atto, che ha
        --    già chiesto lo spazio a modo suo: qui non c'è nessuno che
        --    possa confermare una forzatura. Le destinazioni di un
        --    ripensamento invece le sceglie una persona.
        IF num_nulls(NEW.ruolo_ripensamento) = 1 THEN
            SELECT d.origine
              INTO v_origine
              FROM script.fn_get_contabile_stato_origine(NEW.contabile_id) d;

            IF v_origine = 'GENERATA' THEN
                RETURN NEW;
            END IF;
        END IF;

        SELECT r.saldo, r.in_lavorazione
          INTO v_saldo, v_in_lavorazione
          FROM pagamenti.fn_get_saldo_fattura(NEW.fattura_id, NEW.id) r;
    END IF;

    v_residuo := COALESCE(v_saldo, 0) - COALESCE(v_in_lavorazione, 0);

    -- ⭐ LA REGOLA: va nel verso di ciò che resta, e non lo
    --    scavalca. Nessun estremo fisso da invertire su un
    --    documento a credito. La dice una check sola, la stessa
    --    che legge chi annuncia il rifiuto prima di scrivere.
    --    ⚠️ IS FALSE e non NOT: un importo mancante da' NULL, e a
    --    dirlo e' il NOT NULL della colonna, non una capienza che
    --    si potrebbe forzare.
    IF script.fn_check_importo_in_capienza(NEW.importo, v_residuo) IS FALSE THEN

        IF NEW.scadenza_id IS NOT NULL THEN
            SELECT format('rata %s del %s', s.numero_rata,
                          to_char(s.data_scadenza, 'DD/MM/YYYY'))
              INTO v_dove
              FROM vendite.fatture_scadenze s
             WHERE s.id = NEW.scadenza_id;
        ELSE
            SELECT 'fattura ' || COALESCE(f.numero::text, 'in bozza, id ' || f.id::text)
              INTO v_dove
              FROM vendite.fatture f
             WHERE f.id = NEW.fattura_id;
        END IF;

        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_righe_guard_rata',
            'E_RIGA_CONTABILE_CAPIENZA_SUPERATA',
            -- Il context tiene i valori GREZZI: è diagnosi per
            -- dbops.error_log, non la frase.
            jsonb_build_object(
                'contabile_riga_id', NEW.id,
                'contabile_id',      NEW.contabile_id,
                'scadenza_id',       NEW.scadenza_id,
                'fattura_id',        NEW.fattura_id,
                'residuo',           v_residuo,
                'importo',           NEW.importo),
            NULL::uuid,
            COALESCE(v_dove, 'fattura ' || NEW.fattura_id::text),
            -- Due decimali, e la STESSA forma per i due numeri della
            -- frase: la scala di stoccaggio non è un dato per chi legge.
            to_char(v_residuo,   'FM999999990.00'),
            to_char(NEW.importo, 'FM999999990.00'));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_rata()
IS 'Guard della destinazione di una riga contabile (BEFORE INSERT OR UPDATE; fase a10): due domande, con due esiti opposti. COERENZA, «la rata e'' di questa fattura?»: si rifiuta (E_RIGA_CONTABILE_RATA_INCOERENTE), con l''id della rata e non i suoi dati, che sono di un altro documento. CAPIENZA, «c''e'' ancora spazio?»: si segnala (E_RIGA_CONTABILE_CAPIENZA_SUPERATA), perche'' un cliente puo'' pagare due volte, e il secondo tentativo con forzata = true passa e resta scritto. Se la riga indica la rata lo spazio e'' quello della rata (pagamenti.fn_get_saldo_rata); senza rata e'' il residuo del documento (pagamenti.fn_get_saldo_fattura). La regola e'' una sola per fatture e note di credito, script.fn_check_importo_in_capienza: l''importo va nel verso di cio'' che resta e non lo scavalca. La capienza si chiede solo se la riga occupa spazio: attiva, in uno stato postabile, con la fattura, con un importo diverso da zero, e non lo STORNO di un ripensamento, che lo libera. Un importo zero o mancante lo rifiuta il vincolo della colonna. Senza rata non si chiede alle righe che il sistema scrive sotto una distinta GENERATA (il fondo fattura, l''atto di sistemazione), che portano l''importo del loro atto; alle destinazioni di un ripensamento si''. Prima di leggere lo spazio prende il lucchetto della fattura (pagamenti.fn_prendi_lucchetti_fatture): due abbinamenti contemporanei si mettono in fila. Una rata senza fattura e'' incompleta, e lo dice il guard dei dati. La registrazione non lo incontra: lo stato con movimento non e'' postabile.';
```

</div>

---
{% include-markdown "signature-core.md" %}
