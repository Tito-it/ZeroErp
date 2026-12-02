{% include-markdown "it/dbzero/anagrafiche/manual/fn_restituisci_plafond_nota_credito.md" %}
# ⚙️ Funzione `fn_restituisci_plafond_nota_credito`

```sql
CREATE FUNCTION fn_restituisci_plafond_nota_credito(p_fattura_id bigint, p_data_movimento date, p_tx_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_restituisci_plafond_nota_credito(p_fattura_id bigint, p_data_movimento date, p_tx_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(fattura_riga_id bigint, riga_rettificata_id bigint, titolo_iva_id bigint, restituito numeric, movimento_id bigint)
 LANGUAGE plpgsql
AS $function$
-- Scopo: restituire ai titoli IVA il plafond che le righe rettificate
--   da una nota di credito avevano consumato (P4).
--   Perimetro: un movimento NOTA_CREDITO per riga di rettifica, sullo
--   stesso titolo del movimento FATTURA della riga rettificata, entro
--   il suo consumo; l'accumulatore riporta imponibile_utilizzato alla
--   somma.
--   Risultato atteso: una riga per ogni riga di rettifica la cui riga
--   rettificata ha consumato plafond, con l'importo restituito (zero
--   se non c'e' niente da rendere) e il movimento.
--   Brief: brief-db-titoli-iva-restituzione-plafond §4 (D-T10-1 … -3),
--   §4-bis (D-T10-10, -12); i due tetti dal building block
--   anagrafiche.fn_plafond_restituibile (§5.3, V-1).
-- ⚠️ Non e' la madre del consumo: la restituzione non ha capienza, ha
--   due tetti. Il netto della fattura stessa resta a
--   fn_consuma_plafond_titolo_iva_righe.
DECLARE
    v_natura_nc  vendite.fatture.natura_doc_id%TYPE;
    v_natura     vendite.fatture.natura_doc_id%TYPE;
    v_rec        record;
    -- ⭐ Gli importi si ancorano al REGISTRO: assegnando l'imponibile
    --   della riga (numeric(18,6)) a una variabile di questo tipo, il
    --   valore va alla scala del registro, che e' quella del consumo.
    --   Il movimento scritto e' cosi' esattamente il numero calcolato.
    v_imp        anagrafiche.soggetti_titoli_iva_movimenti.imponibile%TYPE;
    v_restituibile anagrafiche.soggetti_titoli_iva_movimenti.imponibile%TYPE;
    v_rest       anagrafiche.soggetti_titoli_iva_movimenti.imponibile%TYPE;
    v_mid        anagrafiche.soggetti_titoli_iva_movimenti.id%TYPE;
BEGIN
    -- ── Guard di invocazione: li produce un chiamante rotto, quindi
    --    la classe e' TECNICA e il messaggio nomina il PARAMETRO.
    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'fn_restituisci_plafond_nota_credito',
            'E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE',
            jsonb_build_object('parametro', 'fattura_id',
                               'valore', p_fattura_id),
            p_tx_id, 'fattura_id');
    END IF;

    -- ⚠️ La data e' un PARAMETRO e non now(): il lotto puo' girare il
    --    giorno dopo la data della nota.
    IF p_data_movimento IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'fn_restituisci_plafond_nota_credito',
            'E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE',
            jsonb_build_object('parametro', 'data_movimento'),
            p_tx_id, 'data_movimento');
    END IF;

    -- ⭐ Il documento esiste ed e' una nota di credito. La natura si
    --   legge dal vocabolario per codice interno, col building block
    --   che usa anche vendite.fn_lotto_natura_dal_segno.
    v_natura_nc := config.fn_get_natura_doc_fiscale_id('NOTA_CREDITO');

    SELECT f.natura_doc_id
      INTO v_natura
      FROM vendite.fatture f
     WHERE f.id = p_fattura_id;

    IF v_natura IS DISTINCT FROM v_natura_nc THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'fn_restituisci_plafond_nota_credito',
            'E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE',
            jsonb_build_object('parametro', 'fattura_id',
                               'valore', p_fattura_id,
                               'motivo', 'non e'' una nota di credito'),
            p_tx_id, 'fattura_id di una nota di credito');
    END IF;

    -- ══ IL LUCCHETTO (D15-bis) ══════════════════════════════
    -- ⭐ Sui titoli che le righe rettificate hanno consumato, in ordine
    --   di id: due transazioni che restituiscono sugli stessi titoli
    --   si serializzano, e la seconda legge il «gia' restituito» della
    --   prima. Prima di leggere consumi e restituzioni.
    PERFORM 1
       FROM anagrafiche.soggetti_titoli_iva t
      WHERE t.id IN (SELECT m.titolo_iva_id
                       FROM vendite.fatture_righe nc
                       JOIN anagrafiche.soggetti_titoli_iva_movimenti m
                         ON m.fattura_riga_id = nc.riga_rettificata_id
                        AND m.tipo_movimento  = 'FATTURA'
                      WHERE nc.fattura_id = p_fattura_id)
      ORDER BY t.id
        FOR UPDATE;

    -- ══ UNA RIGA DI RETTIFICA ALLA VOLTA ═════════════════════
    -- ⭐ Il join tiene le sole righe di rettifica (riga_rettificata_id
    --   valorizzata) la cui riga rettificata ha un movimento FATTURA:
    --   la NC «dal segno» resta fuori (D-T10-3-bis). Un movimento per
    --   riga, perche' una riga consuma un titolo solo (D-T10-10, il
    --   guard del registro).
    FOR v_rec IN
        SELECT nc.id                  AS nc_riga_id,
               nc.riga_rettificata_id AS rr_id,
               nc.imponibile_riga     AS imp,
               m.titolo_iva_id        AS tit
          FROM vendite.fatture_righe nc
          JOIN anagrafiche.soggetti_titoli_iva_movimenti m
            ON m.fattura_riga_id = nc.riga_rettificata_id
           AND m.tipo_movimento  = 'FATTURA'
         WHERE nc.fattura_id = p_fattura_id
         ORDER BY nc.riga_nr, nc.id
    LOOP
        -- ── IDEMPOTENZA: il movimento di questa riga c'e' gia'.
        SELECT mm.id, mm.imponibile
          INTO v_mid, v_rest
          FROM anagrafiche.soggetti_titoli_iva_movimenti mm
         WHERE mm.titolo_iva_id   = v_rec.tit
           AND mm.tipo_movimento  = 'NOTA_CREDITO'
           AND mm.fattura_id      = p_fattura_id
           AND mm.fattura_riga_id = v_rec.nc_riga_id;

        IF v_mid IS NULL THEN
            -- ⭐ I DUE TETTI (D-T10-2, D-T10-13) li calcola
            --   anagrafiche.fn_plafond_restituibile, la stessa che legge il
            --   guard del registro: la madre scrive cio' che il guard accetta.
            --   La chiamata e' un'istruzione nuova e vede i movimenti che le
            --   righe precedenti di questa nota hanno appena scritto: in una
            --   NC con piu' righe il tetto della fattura si consuma
            --   nell'ordine delle righe. Su una rettifica non negativa, o su
            --   una riga che non ha consumato (D-T10-12), il risultato e'
            --   >= 0: niente da rendere.
            SELECT pr.restituibile
              INTO v_restituibile
              FROM anagrafiche.fn_plafond_restituibile(v_rec.tit, v_rec.rr_id) pr;

            v_imp  := v_rec.imp;
            v_rest := GREATEST(v_imp, -v_restituibile);

            IF v_rest < 0 THEN
                INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
                    (titolo_iva_id, tipo_movimento, imponibile, data_movimento,
                     fattura_id, fattura_riga_id, tx_id)
                VALUES
                    (v_rec.tit, 'NOTA_CREDITO', v_rest, p_data_movimento,
                     p_fattura_id, v_rec.nc_riga_id, p_tx_id)
                RETURNING id INTO v_mid;
            ELSE
                -- ⚠️ `v_imp - v_imp` e non il letterale 0: zero alla
                --    scala del registro, come le altre righe.
                v_rest := v_imp - v_imp;
            END IF;
        END IF;

        fattura_riga_id     := v_rec.nc_riga_id;
        riga_rettificata_id := v_rec.rr_id;
        titolo_iva_id       := v_rec.tit;
        restituito          := v_rest;
        movimento_id        := v_mid;
        RETURN NEXT;
    END LOOP;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_restituisci_plafond_nota_credito(p_fattura_id bigint, p_data_movimento date, p_tx_id uuid)
IS 'Restituzione del plafond da una nota di credito (P4). Per ogni riga della NC che rettifica una riga con un movimento FATTURA scrive un movimento NOTA_CREDITO sullo STESSO titolo, anche scaduto (il plafond e'' di quella dichiarazione), con fattura_id = la NC, fattura_riga_id = la riga di rettifica e la data passata. L''importo e'' il massimo fra l''imponibile della rettifica, -(consumo della riga rettificata - gia'' restituito alla riga da ogni NC) e -(consumo netto della fattura rettificata sul titolo - gia'' restituito alle sue righe): le restituzioni non superano il consumo della riga (D-T10-2) ne'' quello netto della sua fattura (D-T10-13, la decisione C letta dalla nota), e la parte che avanza non ha plafond da rendere. In una NC con piu'' righe il tetto della fattura si consuma nell''ordine delle righe della NC. I due tetti li calcola anagrafiche.fn_plafond_restituibile, la stessa che legge il guard del registro. Una rettifica non negativa, o di una riga che non ha consumato (uno sconto), non muove niente. Le righe senza riga rettificata (la NC dal segno) restano fuori: la regola resta la decisione C. Lucchetto FOR UPDATE sui titoli toccati, in ordine di id; idempotente (un movimento gia'' scritto per titolo, NC e riga si rilegge). Ritorna una riga per riga di rettifica con plafond consumato a monte: importo restituito (zero se niente) e movimento. Guard: fattura e data presenti, il documento e'' una nota di credito (E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE, TECNICO). SECURITY INVOKER: scrive con la policy di chi chiama; il guard del registro rilegge appartenenza e tetto. La chiama il BE dal passo consuma_plafond_lotto della pipeline, per le note di credito del lotto, prima della numerazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
