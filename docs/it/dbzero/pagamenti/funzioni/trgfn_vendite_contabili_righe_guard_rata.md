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
    v_coerente       boolean;
    v_postabile      pagamenti.vendite_contabili_righe_stati.is_postabile%TYPE;
    v_saldo          vendite.fatture_scadenze.importo%TYPE;
    v_in_lavorazione pagamenti.vendite_contabili_righe.importo%TYPE;
    v_residuo        vendite.fatture_scadenze.importo%TYPE;
    v_rata_label     text;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Due domande sulla rata indicata dalla riga, con due
    --   esiti opposti:
    --     COERENZA  — «è una rata di questa fattura?» → RIFIUTA
    --     CAPIENZA  — «c'è ancora spazio?»            → SEGNALA
    --
    -- ⭐ Un guard solo e non due: la seconda domanda ha senso
    --    solo se la prima è passata, e due BEFORE ROW separati
    --    girerebbero in ordine ALFABETICO — che qui non è
    --    l'ordine giusto.
    --
    -- Uso: BEFORE INSERT OR UPDATE FOR EACH ROW
    -- =========================================================

    -- Nessuna rata: non c'è niente da verificare. È il caso
    -- della riga del fondo fattura, che salda per trasferimento.
    IF NEW.scadenza_id IS NULL THEN
        RETURN NEW;
    END IF;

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

    v_coerente := script.fn_check_scadenza_di_fattura(NEW.scadenza_id, NEW.fattura_id);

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

    -- ⭐ Chi ha già dichiarato di sapere che non ci rientra è
    --    passato di qui una volta: non glielo si richiede.
    IF NEW.forzata IS TRUE THEN
        RETURN NEW;
    END IF;

    -- Lo spazio che c'era PRIMA di questa riga. La formula sta
    -- in una funzione sola: due copie della regola darebbero
    -- prima o poi due risposte diverse alla stessa domanda.
    SELECT r.saldo, r.in_lavorazione
      INTO v_saldo, v_in_lavorazione
      FROM pagamenti.fn_get_saldo_rata(NEW.scadenza_id, NEW.id) r;

    v_residuo := COALESCE(v_saldo, 0) - COALESCE(v_in_lavorazione, 0);

    -- ⭐ LA REGOLA: va nel verso di ciò che resta, e non lo
    --    scavalca. Nessun estremo fisso da invertire su un
    --    documento a credito. La dice una check sola, la stessa
    --    che legge chi annuncia il rifiuto prima di scrivere.
    --    ⚠️ IS FALSE e non NOT: un importo mancante da' NULL, e a
    --    dirlo e' il NOT NULL della colonna, non una capienza che
    --    si potrebbe forzare.
    IF script.fn_check_importo_in_capienza(NEW.importo, v_residuo) IS FALSE THEN

        SELECT format('%s del %s', s.numero_rata,
                      to_char(s.data_scadenza, 'DD/MM/YYYY'))
          INTO v_rata_label
          FROM vendite.fatture_scadenze s
         WHERE s.id = NEW.scadenza_id;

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
            COALESCE(v_rata_label, NEW.scadenza_id::text),
            -- ⭐ 2026-09-18: due decimali, e la STESSA forma per i
            --    due numeri della frase. v_residuo è
            --    fatture_scadenze.importo%TYPE = numeric(18,6) e
            --    con ::text usciva «500.000000» accanto a un
            --    «600.00»: la scala di stoccaggio non è un dato
            --    per chi legge. Stessa maschera di
            --    fn_conferma_sistemazione; il segno resta.
            to_char(v_residuo,   'FM999999990.00'),
            to_char(NEW.importo, 'FM999999990.00'));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_rata()
IS 'Il guard della RATA: due domande sullo stesso dato, con due esiti opposti (D14-b). COERENZA — «questa rata appartiene alla fattura di questa riga?» — si RIFIUTA, perche'' e'' un''incoerenza logica che nessun cliente puo'' provocare. CAPIENZA — «c''e'' ancora spazio su questa rata?» — si SEGNALA, perche'' che un cliente paghi piu'' del dovuto o paghi due volte e'' un FATTO DEL MONDO, e il database non lo dichiara impossibile. ⭐ La regola della capienza e'' UNA SOLA per fatture e note di credito, e non nomina nessuna delle due: «un movimento normale riduce cio'' che manca e non lo supera» (D14-c). Non ha estremi fissi, quindi non ricade nella trappola di `0 ≤ Σ ≤ importo`, che su un documento a credito diventa un intervallo VUOTO — una porta chiusa travestita da controllo. R = 0 non e'' un caso a parte: e'' «nessuno spazio in nessuna direzione», cioe'' il documento gia'' saldato. ⭐ FORZATURA a due tempi (D14-d): primo tentativo rifiutato coi numeri, secondo accettato se la riga porta forzata = true, e resta scritto. ⛔ Nessuna azione di processo e nessun permesso, e la regola e'' SIMMETRICA nei due versi (D14-e), perche'' un rimborso piu'' grande del credito e'' un calcolo fatto su un dato vecchio e capita: vietarlo sposterebbe il problema fuori dal sistema invece di registrarlo. ⚠️ La coerenza si verifica ogni volta che ci sono rata E fattura; la capienza SOLO se la riga occupa spazio davvero (attiva e in uno stato postabile) e non e'' lo STORNO di un ripensamento (ruolo_ripensamento = STORNO): lo storno toglie dalla rata cio'' che la riga ripensata ci aveva messo, con l''importo di segno opposto. 🔴 Altrimenti portare a SCARTATA una riga sospesa, o stornare una riga registrata, verrebbe rifiutato perche'' lo spazio non c''e'': si rifiuterebbe un gesto che LIBERA. ⭐ Una rata SENZA fattura non e'' incoerente ma INCOMPLETA, e a dirlo e'' il guard sui dati: questo tace apposta, perche'' girando prima (ordine alfabetico) coprirebbe il messaggio utile con uno vero e inutile. ℹ️ Il posting non lo incontra: quando la riga passa a POSTATA il suo movimento e'' gia'' scritto ed e'' escluso dal conto, che torna identico a quando era ABBINATA. 🔴 Un guard solo e non due perche'' la seconda domanda ha senso solo se la prima e'' passata, e due BEFORE ROW separati girerebbero in ordine alfabetico — che qui non e'' l''ordine giusto. ⚠️ La coerenza passa da script.fn_check_scadenza_di_fattura (fuori dalla row security), la capienza da pagamenti.fn_get_saldo_rata (invoker): li'' «non la vedi» diventa E_RATA_NON_TROVATA, ed e'' corretto — chi non vede quella rata non ci deve imputare denaro. Il ramo della coerenza passa l''ID della rata, non i suoi dati: quella rata e'' di un altro documento e potrebbe non essere di questo operatore. I due importi della frase di E_RIGA_CONTABILE_CAPIENZA_SUPERATA escono con to_char(x, ''FM999999990.00''): la scala di stoccaggio non e'' un dato per chi legge; il context per error_log tiene i valori grezzi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
