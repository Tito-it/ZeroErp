{% include-markdown "it/dbzero/vendite/manual/fn_fattura_incoerenze.md" %}
# ⚙️ Funzione `fn_fattura_incoerenze`

```sql
CREATE FUNCTION fn_fattura_incoerenze(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_fattura_incoerenze(p_fattura_id bigint)
 RETURNS TABLE(motivi text[], dettaglio jsonb)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: dire che cosa non torna in una fattura, prima che prenda un numero o
--   che torni definitiva. Non solleva errori di dominio e non scrive.
DECLARE
    -- D-K: stato dei satelliti, letto una volta sola.
    v_tot_pagare  vendite.fatture.totale_a_pagare%TYPE;
    v_tot_doc     vendite.fatture.totale_doc%TYPE;
    v_impo_tot    vendite.fatture.imponibile_tot%TYPE;
    v_imps_tot    vendite.fatture.imposta_tot%TYPE;
    v_n_iva       INTEGER;
    v_sum_impo    vendite.fatture_riepiloghi_iva.imponibile%TYPE;
    v_sum_imps    vendite.fatture_riepiloghi_iva.imposta%TYPE;
    v_n_rate      INTEGER;
    v_sum_rate    vendite.fatture_scadenze.importo%TYPE;
    v_fondi       vendite.fatture_fondi_fattura.importo%TYPE;
    v_arr_prec    vendite.fatture.arrotondamento_precedente%TYPE;
    v_arr_att     vendite.fatture.arrotondamento_attuale%TYPE;
    v_motivi      TEXT[] := ARRAY[]::TEXT[];
    -- Condizione 8: i codici IVA che non tornano, composti qui per la frase.
    v_iva_diversa TEXT;
    -- D-K condizione 7: la natura del documento, per chiave naturale.
    v_natura_cod  config.nature_doc_fiscale.codice_interno%TYPE;
BEGIN
    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_fattura_incoerenze',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_fattura_id', p_fattura_id),
            NULL::uuid,
            'vendite.fn_fattura_incoerenze',
            'p_fattura_id (obbligatorio, maggiore di zero)');
    END IF;

    SELECT f.totale_a_pagare, f.totale_doc, f.imponibile_tot, f.imposta_tot,
           (SELECT count(*)::int             FROM vendite.fatture_riepiloghi_iva i WHERE i.fattura_id = p_fattura_id),
           (SELECT COALESCE(sum(i.imponibile), 0) FROM vendite.fatture_riepiloghi_iva i WHERE i.fattura_id = p_fattura_id),
           (SELECT COALESCE(sum(i.imposta), 0)    FROM vendite.fatture_riepiloghi_iva i WHERE i.fattura_id = p_fattura_id),
           (SELECT count(*)::int             FROM vendite.fatture_scadenze s WHERE s.fattura_id = p_fattura_id),
           (SELECT COALESCE(sum(s.importo), 0)    FROM vendite.fatture_scadenze s WHERE s.fattura_id = p_fattura_id),
           COALESCE(vendite.fn_get_totale_fondi_fattura(p_fattura_id), 0),
           f.arrotondamento_precedente, f.arrotondamento_attuale,
           nd.codice_interno
      INTO v_tot_pagare, v_tot_doc, v_impo_tot, v_imps_tot,
           v_n_iva, v_sum_impo, v_sum_imps, v_n_rate, v_sum_rate,
           v_fondi, v_arr_prec, v_arr_att, v_natura_cod
      FROM vendite.fatture f
      JOIN config.nature_doc_fiscale nd ON nd.id = f.natura_doc_id
     WHERE f.id = p_fattura_id;

    -- ⚠️ `array_append` e non `|| 'testo'`: con un letterale non
    --    tipizzato PostgreSQL prova a leggerlo come letterale di
    --    ARRAY e solleva «l'array deve iniziare con {». I rami che
    --    usano format() non lo mostrano — format() restituisce gia'
    --    un text — quindi il difetto si nasconde nei soli casi a
    --    testo fisso. Qui la forma e' una sola per tutti e cinque.

    -- 1) I totali non sono mai stati calcolati.
    IF v_tot_pagare IS NULL THEN
        v_motivi := array_append(v_motivi, 'totali non calcolati (totale_a_pagare assente)');
    END IF;

    -- 2) Righe presenti (verificato sopra) ma nessun riepilogo IVA.
    IF v_n_iva = 0 THEN
        v_motivi := array_append(v_motivi, 'riepilogo IVA assente');
    END IF;

    -- 3) Documento da REGOLARE (totale diverso da zero, col segno): il
    --    piano rate deve esserci e quadrare. ⭐ rev 2026-09-17 (P-5): vale
    --    anche sulla nota di credito, che ha UNA rata negativa uguale al
    --    totale — «> 0» e' diventato «<> 0», e la somma col segno e'
    --    ANCHE il presidio di coerenza di segno che prima faceva il CHECK
    --    sull'importo (tolto nel 20260917-11): una rata di segno sbagliato
    --    rompe l'uguaglianza. L'uguaglianza e' esatta perche' il generatore
    --    quadra per costruzione e i tipi sono NUMERIC, non floating point.
    IF v_tot_pagare <> 0 AND v_n_rate = 0 THEN
        v_motivi := array_append(v_motivi, 'piano rate assente');
    ELSIF v_tot_pagare <> 0 AND v_sum_rate <> v_tot_pagare THEN
        v_motivi := array_append(v_motivi, format(
            'somma delle rate (%s) diversa dal totale a pagare (%s)',
            v_sum_rate, v_tot_pagare));
    END IF;

    -- 4) D-D allo specchio: un documento a totale ZERO non si rateizza.
    --    ⭐ rev 2026-09-17 (P-5): era «non positivo»; il negativo ora ha
    --    il suo piano come il positivo, e D-D resta vera nel merito —
    --    zero e negativo sono documenti legittimi, solo che il negativo
    --    da regolare ha una rata.
    IF v_tot_pagare IS NOT NULL AND v_tot_pagare = 0 AND v_n_rate > 0 THEN
        v_motivi := array_append(v_motivi, format(
            'presenti %s rate su un totale a pagare zero (%s)',
            v_n_rate, v_tot_pagare));
    END IF;

    -- 5) I riepiloghi IVA devono quadrare con i totali di testata.
    --    Si controlla la catena intera e non il solo estremo: due
    --    scostamenti che si compensano darebbero un totale giusto
    --    con dentro numeri sbagliati.
    IF COALESCE(v_sum_impo, 0) <> COALESCE(v_impo_tot, 0)
       OR COALESCE(v_sum_imps, 0) <> COALESCE(v_imps_tot, 0)
       OR COALESCE(v_impo_tot, 0) + COALESCE(v_imps_tot, 0) <> COALESCE(v_tot_doc, 0) THEN
        v_motivi := array_append(v_motivi, format(
            'riepilogo IVA non coerente con i totali di testata (imponibile %s vs %s, imposta %s vs %s, totale_doc %s)',
            v_sum_impo, v_impo_tot, v_sum_imps, v_imps_tot, v_tot_doc));
    END IF;

    -- 6) L'ultimo anello: `totale_a_pagare` deve DERIVARE da
    --    `totale_doc`. Senza questo controllo la catena resta
    --    aperta nel mezzo — la 5 lega i riepiloghi a totale_doc e
    --    la 3 lega le rate a totale_a_pagare, ma nulla legherebbe
    --    i due totali fra loro, e un fondo aggiunto dopo il
    --    ricalcolo passerebbe indisturbato: rate che quadrano con
    --    un totale che non tiene conto dell'acconto.
    --    L'identita' e' quella di fn_ricalcola_totali_fattura:
    --      totale_a_pagare = totale_doc + fondi
    --                        + arrotondamento_precedente
    --                        + arrotondamento_attuale
    --    Non si ricalcola nulla: si verifica che il valore scritto
    --    sia ancora quello che i suoi addendi producono.
    --    Saltata se il totale e' NULL: l'ha gia' detto la 1, e
    --    ripeterlo qui come «0 non corrisponde» sarebbe rumore.
    IF v_tot_pagare IS NOT NULL
       AND v_tot_pagare <> COALESCE(v_tot_doc, 0) + COALESCE(v_fondi, 0)
                           + COALESCE(v_arr_prec, 0) + COALESCE(v_arr_att, 0) THEN
        v_motivi := array_append(v_motivi, format(
            'totale a pagare (%s) non corrisponde alla somma dei suoi addendi: totale_doc %s + fondi %s + arrotondamenti %s/%s',
            v_tot_pagare, v_tot_doc, v_fondi, v_arr_prec, v_arr_att));
    END IF;

    -- 7) La natura e il segno del DOCUMENTO vanno d'accordo:
    --      natura = NOTA_CREDITO  <=>  totale_doc <= 0
    --    Controllato PRIMA che il progressivo venga consumato: un numero
    --    fiscale valido su un documento invalido si ripara solo con una
    --    nota di variazione.
    --    ⭐ Si guarda totale_doc e non totale_a_pagare: il secondo somma i
    --    fondi, e un credito riportato piu' grande della fattura lo porta
    --    sotto zero senza cambiare che cosa il documento e'.
    --    ⚠️ Lo ZERO e' ammesso da entrambe le parti: si presidia il SEGNO,
    --    non l'importo.
    --    ⚠️ «Diverso da NOTA_CREDITO» e non «uguale a FATTURA»: copre anche
    --    NOTA_DEBITO senza doverla nominare.
    IF v_tot_doc IS NOT NULL AND v_natura_cod = 'NOTA_CREDITO' AND v_tot_doc > 0 THEN
        v_motivi := array_append(v_motivi, format(
            'natura NOTA_CREDITO con totale documento positivo (%s)', v_tot_doc));
    ELSIF v_tot_doc IS NOT NULL AND v_natura_cod <> 'NOTA_CREDITO' AND v_tot_doc < 0 THEN
        v_motivi := array_append(v_motivi, format(
            'natura %s con totale documento negativo (%s)', v_natura_cod, v_tot_doc));
    END IF;

    -- 8) Il riepilogo IVA dice ancora cio' che dicono le RIGHE, codice
    --    per codice. Le altre condizioni confrontano riepilogo, testata
    --    e rate fra loro: una riga che cambia IVA o importo DOPO il
    --    ricalcolo le lascia tutte d'accordo su un documento vecchio.
    --    ⭐ L'arrotondamento del riepilogo e' la differenza fra la somma
    --    grezza delle righe e l'imponibile a due decimali: imponibile
    --    piu' arrotondamento e' la somma delle righe, e il confronto e'
    --    esatto, senza tolleranze.
    --    ⚠️ Per codice IVA e non sul totale: uno spostamento da un
    --    codice all'altro lascia il totale com'era.
    --    Saltata senza riepilogo: l'ha gia' detto la 2.
    IF v_n_iva > 0 THEN
        SELECT string_agg(format('%s: righe %s, riepilogo %s',
                                 COALESCE(iv.codice, 'senza codice IVA'),
                                 d.righe, d.riepilogo),
                          ', ' ORDER BY iv.codice)
          INTO v_iva_diversa
          FROM (SELECT x.iva_id,
                       sum(x.righe)     AS righe,
                       sum(x.riepilogo) AS riepilogo
                  FROM (SELECT r.iva_id,
                               COALESCE(r.imponibile_riga, 0) AS righe,
                               0                              AS riepilogo
                          FROM vendite.fatture_righe r
                         WHERE r.fattura_id = p_fattura_id
                         UNION ALL
                        SELECT i.iva_id,
                               0,
                               COALESCE(i.imponibile, 0) + COALESCE(i.arrotondamento, 0)
                          FROM vendite.fatture_riepiloghi_iva i
                         WHERE i.fattura_id = p_fattura_id) x
                 GROUP BY x.iva_id
                HAVING sum(x.righe) <> sum(x.riepilogo)) d
          LEFT JOIN config.iva iv ON iv.id = d.iva_id;

        IF v_iva_diversa IS NOT NULL THEN
            v_motivi := array_append(v_motivi, format(
                'riepilogo IVA non coerente con le righe (%s)', v_iva_diversa));
        END IF;
    END IF;

    RETURN QUERY
    SELECT v_motivi,
           jsonb_build_object(
               'natura',          v_natura_cod,
               'totale_a_pagare', v_tot_pagare,
               'totale_doc',      v_tot_doc,
               'riepiloghi_iva',  v_n_iva,
               'rate',            v_n_rate,
               'somma_rate',      v_sum_rate,
               'fondi',           v_fondi,
               'arrotondamento_precedente', v_arr_prec,
               'arrotondamento_attuale',    v_arr_att);
END;
$function$

COMMENT ON FUNCTION vendite.fn_fattura_incoerenze(p_fattura_id bigint)
IS 'Che cosa non torna in una fattura: una riga con motivi (array vuoto se e'' coerente) e dettaglio (i valori letti). Otto condizioni, lette tutte: 1) i totali sono calcolati; 2) c''e'' il riepilogo IVA; 3) con un totale a pagare diverso da zero c''e'' il piano rate, e la somma delle rate e'' il totale, col segno; 4) con un totale a pagare zero non ci sono rate; 5) i riepiloghi IVA quadrano coi totali di testata; 6) il totale a pagare e'' la somma di totale documento, fondi e arrotondamenti; 7) natura NOTA_CREDITO se e solo se il totale del documento e'' negativo o zero; 8) per ogni codice IVA il riepilogo (imponibile piu'' arrotondamento) e'' la somma degli imponibili delle righe. Non guarda se le righe ci sono: lo chiede chi chiama. La leggono vendite.fn_assign_numero_fattura, prima di dare il numero, e vendite.fn_chiudi_correzione_fattura, prima di riportare avanti una fattura che il numero ce l''ha gia''. Parametro assente o non positivo: E_VENDITE_CHIAMATA_NON_VALIDA. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
