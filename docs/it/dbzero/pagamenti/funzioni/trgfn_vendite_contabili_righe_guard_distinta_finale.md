{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_righe_guard_distinta_finale.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_righe_guard_distinta_finale`

```sql
CREATE FUNCTION trgfn_vendite_contabili_righe_guard_distinta_finale()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_is_final         pagamenti.vendite_contabili_stati.is_final%TYPE;
    v_stato            pagamenti.vendite_contabili_stati.codice_interno%TYPE;
    v_codice           pagamenti.vendite_contabili.codice%TYPE;
    v_diventa_pronta   pagamenti.vendite_contabili_righe_stati.is_postabile%TYPE;
    v_righe_lavorabili pagamenti.vendite_contabili_stati.righe_lavorabili%TYPE;
    v_is_registrata    pagamenti.vendite_contabili_stati.is_registrata%TYPE;
    -- NUDO di proposito: un elenco di nomi di colonna, non una colonna.
    v_fuori            text[];
    -- NUDO di proposito: l'esito di una decisione, non il riflesso di una colonna.
    v_da_guardare      boolean;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Impedire che una riga contabile finisca — o torni utile —
    --   sotto una distinta in stato finale (CHIUSA o ANNULLATA):
    --   la' non entra in nessun conto e non verra' mai registrata.
    --   E CONGELARE le righe che stanno gia' sotto una distinta le
    --   cui righe non si lavorano piu': l'ANNULLATA (dal 2026-09-30)
    --   e, dal giro 2b (2026-12-14, Q20 (a)), la REGISTRATA (CHIUSA).
    --
    -- ⚠️ CINQUE mosse. Le quattro d'INGRESSO: nascere li', esserci
    --    RIATTIVATA, esserci SPOSTATA da un'altra distinta, e — dal
    --    2026-08-22 — diventarci PRONTA DA REGISTRARE restando
    --    dov'e'. Poi la quinta, che si valuta per PRIMA: TOCCARE una
    --    riga che sta gia' sotto una distinta con
    --    righe_lavorabili = false.
    --
    -- ⭐ Rev 2026-12-14 (giro 2b): la registrazione e' il punto in
    --    cui ogni riga riceve il suo esito (POSTATA, DA_ATTRIBUIRE,
    --    SCARTATA), e dopo non si tocca piu'. Un errore su una riga
    --    registrata si rimedia col RIPENSAMENTO
    --    (pagamenti.fn_ripensa_righe), che scrive lo storno e le
    --    destinazioni in una distinta nuova e lascia la riga com'e'.
    --    Sotto una ANNULLATA non c'e' niente da dire: quel denaro,
    --    per il registro, non e' mai arrivato (D-3, Tid 2026-09-30).
    --
    -- ⭐ UNA porta, nella quinta mossa e solo sotto la REGISTRATA:
    --    il proprietario della tabella (un verbo SECURITY DEFINER,
    --    oggi pagamenti.fn_chiudi_scartata) che cambia SOLO le
    --    colonne dell'esito dello scarto. Chi puo' scriverle, su
    --    quale riga e una volta sola lo dice
    --    trgfn_vendite_contabili_righe_guard_colonne_verbo: qui si
    --    controlla soltanto che non cambi nient'altro.
    --    La porta della registrazione tardiva (GUC
    --    app.registrazione_tardiva_riga_id) e' uscita col giro 2b.
    -- =========================================================

    -- ⭐ QUINTA MOSSA (2026-09-30, D-2/D-3). La riga STA gia' sotto
    --    una distinta le cui righe non si lavorano piu': ogni UPDATE
    --    e' rifiutato — cambio di stato (anche verso SOSPESA o
    --    SCARTATA), correzione di un dato, riattivazione, spostamento
    --    FUORI. Annullata vuol dire sola lettura.
    -- ⭐ Si guarda la distinta di PARTENZA (OLD.contabile_id): e'
    --    quella dove la riga sta. Le quattro mosse guardano l'arrivo,
    --    e tirare una riga fuori da un'annullata non lo vedevano.
    -- ⭐ Si valuta PRIMA delle altre: lo specifico batte il generico,
    --    e una riattivazione sotto un'annullata deve sentirsi dire
    --    «si legge soltanto», non «non accetta altre righe».
    -- ⚠️ La domanda si fa al CATALOGO (righe_lavorabili, poi
    --    is_registrata per scegliere il codice), non al nome dello
    --    stato.
    -- ⚠️ IS FALSE e non IS NOT TRUE: la colonna e' NOT NULL, quindi
    --    NULL vuol dire solo «testata non letta» — e dire «annullata»
    --    di una testata che non si legge sarebbe un messaggio falso.
    -- 🔴 Stato e origine si leggono FUORI dalla row security
    --    (script.fn_get_contabile_stato_origine, 2026-11-03): la riga
    --    si vede anche dalla FATTURA, e chi la vede cosi' non vede la
    --    sua distinta. Letta sotto RLS, la testata non c'era e il
    --    guard taceva. Il CODICE resta sotto RLS: chi non vede la
    --    distinta ne legge l'id, non il numero.
    -- ℹ️ Il DELETE e la disattivazione hanno la loro sede in
    --    guard_contenuto, che chiama script.fn_check_riga_contabile_eliminabile
    --    (motivo DISTINTA_ANNULLATA o DISTINTA_FINALE): la
    --    disattivazione arriva qui solo se quella check l'ha gia'
    --    lasciata passare.
    IF TG_OP = 'UPDATE' THEN
        SELECT s.righe_lavorabili, s.is_registrata, s.codice_interno
          INTO v_righe_lavorabili, v_is_registrata, v_stato
          FROM script.fn_get_contabile_stato_origine(OLD.contabile_id) d
          JOIN pagamenti.vendite_contabili_stati s ON s.id = d.stato_id;

        -- ⭐ LA PORTA DELL'ESITO DELLO SCARTO (Q24). Solo sotto la
        --    REGISTRATA, solo per il proprietario della tabella, e
        --    solo se la riga, tolte le colonne dell'esito e quelle
        --    fuori confronto (script.fn_colonne_fuori_confronto: le
        --    tecniche), resta IDENTICA. ⚠️ Il confronto e' sull'intera
        --    riga (to_jsonb), non su un elenco di colonne vietate: una
        --    colonna nuova cade nel rifiuto, non nel silenzio.
        IF v_righe_lavorabili IS FALSE
           AND v_is_registrata IS TRUE
           AND script.fn_is_proprietario_tabella(TG_RELID)
        THEN
            v_fuori := script.fn_colonne_fuori_confronto(TG_RELID)
                    || ARRAY['esito_scarto', 'nota_esito_scarto',
                             'data_esito_scarto', 'user_esito_scarto'];
        END IF;

        IF v_fuori IS NOT NULL
           AND (to_jsonb(NEW) - v_fuori) = (to_jsonb(OLD) - v_fuori)
        THEN
            RETURN NEW;
        END IF;

        IF v_righe_lavorabili IS FALSE THEN
            SELECT c.codice
              INTO v_codice
              FROM pagamenti.vendite_contabili c
             WHERE c.id = OLD.contabile_id;

            -- ⭐ Rev 2026-12-14 (giro 2b): la registrata ha il suo
            --    codice. Il rimedio e' diverso: sotto l'annullata non
            --    c'e' niente da fare, sotto la registrata si ripensa.
            IF v_is_registrata IS TRUE THEN
                PERFORM script.fn_log_and_raise_error(
                    'database',
                    'pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale',
                    'E_RIGA_CONTABILE_DISTINTA_REGISTRATA',
                    jsonb_build_object(
                        'contabile_riga_id', OLD.id,
                        'contabile_id',      OLD.contabile_id,
                        'contabile_codice',  v_codice,
                        'stato_distinta',    v_stato,
                        'operazione',        TG_OP,
                        'reason',            'DISTINTA_REGISTRATA'
                    ),
                    NULL::uuid,
                    COALESCE(v_codice, OLD.contabile_id::text)
                );
            END IF;

            PERFORM script.fn_log_and_raise_error(
                'database',
                'pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale',
                'E_RIGA_CONTABILE_DISTINTA_ANNULLATA',
                jsonb_build_object(
                    'contabile_riga_id', OLD.id,
                    'contabile_id',      OLD.contabile_id,
                    'contabile_codice',  v_codice,
                    'stato_distinta',    v_stato,
                    'operazione',        TG_OP,
                    'reason',            'DISTINTA_ANNULLATA'
                ),
                NULL::uuid,
                COALESCE(v_codice, OLD.contabile_id::text)
            );
        END IF;
    END IF;

    v_da_guardare := CASE
        WHEN TG_OP = 'INSERT' THEN NEW.attivo IS TRUE
        -- riattivazione, oppure spostamento sotto un'altra distinta
        ELSE (NEW.attivo IS TRUE AND OLD.attivo IS NOT TRUE)
          OR (NEW.contabile_id IS DISTINCT FROM OLD.contabile_id)
    END;

    -- ⭐ QUARTA MOSSA. La riga non si sposta e non si riattiva:
    --    cambia stato, e il nuovo stato la rende PRONTA DA
    --    REGISTRARE. Sotto una distinta finale quel denaro non
    --    verrebbe mai registrato — il posting parte dalla testata,
    --    e una CHIUSA la rifiuta.
    -- ⚠️ La domanda si fa al CATALOGO (`is_postabile`), non a un
    --    elenco di stati scritto qui: e' la stessa scelta di
    --    `richiede_abbinamento` sul guard gemello.
    -- ℹ️ La lettura si paga solo se le altre tre mosse non hanno
    --    gia' deciso, e solo su un cambio di stato vero.
    -- ℹ️ Dal giro 2b le due finali di oggi hanno le righe ferme, e la
    --    quinta mossa ha gia' rifiutato ogni cambio di stato sotto di
    --    loro: questa mossa resta la difesa per una finale che
    --    lasciasse le righe lavorabili (nessuna, oggi), e senza porte.
    IF NOT v_da_guardare
       AND TG_OP = 'UPDATE'
       AND NEW.attivo IS TRUE
       AND NEW.stato_id IS DISTINCT FROM OLD.stato_id
    THEN
        SELECT s.is_postabile
          INTO v_diventa_pronta
          FROM pagamenti.vendite_contabili_righe_stati s
         WHERE s.id = NEW.stato_id;

        v_da_guardare := COALESCE(v_diventa_pronta, false);
    END IF;

    IF NOT v_da_guardare THEN
        RETURN NEW;
    END IF;

    -- 🔴 Fuori dalla row security, come la quinta mossa: un guard
    --    che legge sotto RLS non distingue «non lo vedo» da «non
    --    c'e'», e la riga vista dalla fattura sta proprio li'.
    SELECT s.is_final, s.codice_interno
      INTO v_is_final, v_stato
      FROM script.fn_get_contabile_stato_origine(NEW.contabile_id) d
      JOIN pagamenti.vendite_contabili_stati s ON s.id = d.stato_id;

    IF COALESCE(v_is_final, false) IS FALSE THEN
        RETURN NEW;
    END IF;

    SELECT c.codice
      INTO v_codice
      FROM pagamenti.vendite_contabili c
     WHERE c.id = NEW.contabile_id;

    PERFORM script.fn_log_and_raise_error(
        'database',
        'pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale',
        'E_RIGA_CONTABILE_DISTINTA_FINALE',
        jsonb_build_object(
            'contabile_riga_id', NEW.id,
            'contabile_id',      NEW.contabile_id,
            'contabile_codice',  v_codice,
            'stato_distinta',    v_stato,
            'stato_riga_id',     NEW.stato_id,
            'diventa_pronta',    COALESCE(v_diventa_pronta, false),
            'operazione',        TG_OP
        ),
        NULL::uuid,
        COALESCE(v_codice, NEW.contabile_id::text),
        CASE WHEN v_stato = 'ANNULLATA' THEN 'annullata' ELSE 'chiusa' END
    );

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale()
IS 'Guard delle righe contabili sotto una distinta in stato finale. Cinque mosse. La prima si valuta per prima: ogni UPDATE di una riga la cui distinta di partenza (OLD.contabile_id) ha righe_lavorabili = false e'' rifiutato: cambio di stato, correzione di un dato, riattivazione, spostamento fuori. Sotto la distinta REGISTRATA (is_registrata, la CHIUSA) con E_RIGA_CONTABILE_DISTINTA_REGISTRATA: ogni riga ha avuto il suo esito, e un errore si rimedia col ripensamento (pagamenti.fn_ripensa_righe), che lascia la riga com''e''. Sotto l''ANNULLATA con E_RIGA_CONTABILE_DISTINTA_ANNULLATA: il documento non e'' mai successo, le righe si leggono soltanto. Una porta sola, sotto la registrata: il proprietario della tabella (un verbo SECURITY DEFINER, pagamenti.fn_chiudi_scartata) che cambia solo le colonne dell''esito dello scarto; la riga, tolte quelle e le colonne di script.fn_colonne_fuori_confronto, dev''essere identica (to_jsonb), cosi'' una colonna nuova cade nel rifiuto. Chi scrive l''esito, su quale riga e una volta sola lo dice pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo. Le altre quattro sono d''ingresso, e rifiutano con E_RIGA_CONTABILE_DISTINTA_FINALE una riga utile sotto una distinta finale, dove non entrerebbe in nessun conto: nascerci, esserci riattivata, esserci spostata, diventarci pronta da registrare (stato is_postabile) restando dov''e''. La quarta non ha porte, e oggi la precede la prima: le due finali hanno le righe ferme. Lo stato della distinta si legge fuori dalla row security (script.fn_get_contabile_stato_origine): una riga si vede anche dalla fattura, e chi la vede cosi'' puo'' non vedere la sua distinta. Le domande si fanno al catalogo (righe_lavorabili, is_registrata, is_postabile, is_final), non a un elenco nel guard. Il DELETE e la disattivazione hanno la loro sede in pagamenti.trgfn_vendite_contabili_righe_guard_contenuto; il gemello d''uscita e'' pagamenti.trgfn_vendite_contabili_guard_chiusura.';
```

</div>

---
{% include-markdown "signature-core.md" %}
