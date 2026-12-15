{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_guard_validazione.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_guard_validazione`

```sql
CREATE FUNCTION trgfn_vendite_contabili_guard_validazione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_guard_validazione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_stato_da              pagamenti.vendite_contabili_stati.codice_interno%TYPE;
    v_stato_a               pagamenti.vendite_contabili_stati.codice_interno%TYPE;
    v_a_finale              pagamenti.vendite_contabili_stati.is_final%TYPE;
    v_a_registrata          pagamenti.vendite_contabili_stati.is_registrata%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Le CONDIZIONI su una transizione che la matrice
    --   (stato_da, stato_a) non puo' portare, perche' dipendono da
    --   colonne della riga o dalle righe figlie:
    --
    --   1) entrando in VALIDATA — «ho finito di inserire»: nessuna
    --      riga attiva non lavorata (IMPORTATA, DA_ABBINARE), e se
    --      la distinta DICHIARA un totale la somma delle righe deve
    --      corrispondere. ⭐ Rev 2026-09-18 (D20-a): i due motivi
    --      stanno in script.fn_check_contabile_validabile, in
    --      quest'ordine; qui si chiama la check e si solleva il
    --      primo. Il guard non fa piu' i conti da se': la stessa
    --      check la legge il dettaglio della distinta, e cosi'
    --      il pulsante spento e il rifiuto non possono divergere;
    --   2) uscendo da VALIDATA verso BOZZA — solo se e' MANUALE;
    --   3) ⭐ Rev 2026-09-30 (D-4): ANNULLARE — entrare in uno
    --      stato finale NON registrato (is_final e non
    --      is_registrata, oggi ANNULLATA) — solo se e' MANUALE.
    --      Rev 2026-12-14 (giro 2b): prima la domanda era
    --      righe_lavorabili = false, che dal giro 2b vale anche per
    --      CHIUSA (Q20 (a)): ogni registrazione di una generata
    --      sarebbe stata un annullo.
    --
    -- ⚠️ La quadratura NON puo' stare in un trigger di riga: la
    --    somma torna solo alla fine del caricamento. Qui il
    --    momento e' dichiarato dall'operatore.
    -- =========================================================

    IF NEW.stato_id IS NOT DISTINCT FROM OLD.stato_id THEN
        RETURN NEW;
    END IF;

    SELECT
        max(CASE WHEN s.id = OLD.stato_id THEN s.codice_interno END),
        max(CASE WHEN s.id = NEW.stato_id THEN s.codice_interno END),
        bool_or(s.is_final)      FILTER (WHERE s.id = NEW.stato_id),
        bool_or(s.is_registrata) FILTER (WHERE s.id = NEW.stato_id)
      INTO v_stato_da, v_stato_a, v_a_finale, v_a_registrata
      FROM pagamenti.vendite_contabili_stati s
     WHERE s.id IN (OLD.stato_id, NEW.stato_id);

    -- ── 1) Entrando in VALIDATA: la check decide, il guard solleva
    -- ⭐ NEW.importo_dichiarato e non una rilettura: BEFORE ROW, il
    --    valore che sta entrando non e' ancora nella tabella.
    -- ⛔ Il codice si legge dall'array → fn_raise_primo_motivo_se_presente
    --    (AGENTS.md §«Due funzioni per sollevare»). p_campo NULL: il
    --    campo, quando c'e', viaggia nel dettaglio della check.
    IF v_stato_a = 'VALIDATA' THEN
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'database',
            'pagamenti.trgfn_vendite_contabili_guard_validazione',
            script.fn_check_contabile_validabile(NEW.id, NEW.importo_dichiarato),
            NULL,
            NULL::uuid,
            jsonb_build_object(
                'contabile_id', NEW.id,
                'codice',       NEW.codice,
                'origine',      NEW.origine));
    END IF;

    -- ── 2) La riapertura e' solo della MANUALE
    IF v_stato_da = 'VALIDATA' AND v_stato_a = 'BOZZA'
       AND NEW.origine IS DISTINCT FROM 'MANUALE' THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_guard_validazione',
            'E_CONTABILE_RIAPERTURA_NON_MANUALE',
            jsonb_build_object(
                'contabile_id', NEW.id,
                'codice',       NEW.codice,
                'origine',      NEW.origine
            ),
            NULL::uuid,
            NEW.codice,
            CASE NEW.origine
                WHEN 'AUTOMATICA' THEN 'arrivata da un file'
                WHEN 'GENERATA'   THEN 'prodotta dal sistema'
                ELSE NEW.origine
            END
        );
    END IF;

    -- ── 3) L'annullo e' solo della MANUALE (D-4, 2026-09-30)
    -- ⭐ Sulle BANDIERE e non sul letterale 'ANNULLATA': annullare e'
    --    entrare in uno stato finale che non e' una registrazione.
    -- ⚠️ IS TRUE / IS FALSE: uno stato d'arrivo che non si legge non
    --    e' un annullo — lo decide la matrice, che ha gia' parlato.
    -- ⚠️ Whitelist sull'origine: l'AUTOMATICA cade nel rifiuto
    --    finche' il cantiere dell'import non decide.
    IF v_a_finale IS TRUE AND v_a_registrata IS FALSE
       AND NEW.origine IS DISTINCT FROM 'MANUALE' THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_guard_validazione',
            'E_CONTABILE_ANNULLO_NON_MANUALE',
            jsonb_build_object(
                'contabile_id', NEW.id,
                'codice',       NEW.codice,
                'origine',      NEW.origine,
                'stato_a',      v_stato_a,
                'reason',       'ANNULLO_NON_MANUALE'
            ),
            NULL::uuid,
            NEW.codice,
            CASE NEW.origine
                WHEN 'AUTOMATICA' THEN 'arrivata da un file'
                WHEN 'GENERATA'   THEN 'prodotta dal sistema'
                ELSE NEW.origine
            END
        );
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_guard_validazione()
IS 'Le condizioni su una transizione della distinta contabile che la matrice non sa esprimere, perche'' dipendono da colonne della riga o dalle righe figlie (BEFORE UPDATE OF stato_id, fase a10). (1) Entrando in VALIDATA, il gesto «ho finito di inserire», chiama script.fn_check_contabile_validabile(NEW.id, NEW.importo_dichiarato) e solleva il codice del primo motivo (script.fn_raise_primo_motivo_se_presente): prima le righe attive non lavorate (E_CONTABILE_VALIDAZIONE_RIGHE_NON_LAVORATE), poi la quadratura col dichiarato quando c''e'' (E_CONTABILE_TOTALE_DICHIARATO_NON_QUADRA, scartate comprese). La check e'' la sede unica, letta anche dal dettaglio della distinta: pulsante spento e rifiuto non divergono. NEW.importo_dichiarato e non una rilettura: BEFORE ROW, il valore che entra non e'' ancora nella tabella. (2) VALIDATA -> BOZZA solo se origine = MANUALE (E_CONTABILE_RIAPERTURA_NON_MANUALE): l''automatica e'' la copia di un file, la generata si rifa''. (3) Annullare, cioe'' entrare in uno stato finale che non e'' una registrazione (is_final e non is_registrata: ANNULLATA), solo se origine = MANUALE (E_CONTABILE_ANNULLO_NON_MANUALE): la generata la governa il giro che l''ha prodotta. Entrare in CHIUSA non e'' un annullo: lo fa la registrazione, anche di una generata. Sulle bandiere e non sul letterale.';
```

</div>

---
{% include-markdown "signature-core.md" %}
