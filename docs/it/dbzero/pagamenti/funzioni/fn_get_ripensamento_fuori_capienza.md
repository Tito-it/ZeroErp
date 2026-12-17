{% include-markdown "it/dbzero/pagamenti/manual/fn_get_ripensamento_fuori_capienza.md" %}
# ⚙️ Funzione `fn_get_ripensamento_fuori_capienza`

```sql
CREATE FUNCTION fn_get_ripensamento_fuori_capienza(p_contabile_id bigint, p_ripensamenti jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_ripensamento_fuori_capienza(p_contabile_id bigint, p_ripensamenti jsonb)
 RETURNS TABLE(contabile_riga_id bigint, posizione integer, fattura_id bigint, scadenza_id bigint, numero_rata smallint, data_scadenza date, residuo numeric, importo numeric, importo_rata numeric)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: quali destinazioni di un ripensamento non troveranno spazio sulla
--        loro rata, o sul documento se la rata manca. Riceve lo stesso
--        elenco di pagamenti.fn_ripensa_righe e non scrive niente.
-- ⭐ Rifa' l'ordine del verbo: prima gli storni di TUTTE le righe, poi le
--    destinazioni una alla volta, ognuna sullo spazio lasciato dalle altre.
-- ⭐ Una destinazione senza spazio occupa la rata lo stesso: al secondo
--    tentativo entrera' forzata. Cosi' basta una conferma sola.
-- ⚠️ Non giudica il resto: una riga di un'altra distinta, una fattura fuori
--    perimetro, una rata di un'altra fattura qui si saltano, e a
--    rifiutarle e' il verbo. Vuoto = nessuna destinazione senza spazio.
DECLARE
    v_utente         config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_dest           record;
    v_importo        pagamenti.vendite_contabili_righe.importo%TYPE;
    v_saldo          vendite.fatture_scadenze.importo%TYPE;
    v_in_lavorazione pagamenti.vendite_contabili_righe.importo%TYPE;
    v_residuo        vendite.fatture_scadenze.importo%TYPE;
    -- NUDO di proposito: le righe ipotetiche del nucleo dei saldi.
    v_ipotesi        jsonb;
BEGIN
    -- 0) IL PERMESSO: lo stesso del gesto che prepara.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_get_ripensamento_fuori_capienza');
    PERFORM script.fn_guard_azione(v_utente, 'registra_distinta');

    -- 1) GUARD DI PARAMETRO (TECNICO).
    IF p_contabile_id IS NULL OR p_contabile_id <= 0
       OR p_ripensamenti IS NULL
       OR jsonb_typeof(p_ripensamenti) IS DISTINCT FROM 'array'
    THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_get_ripensamento_fuori_capienza',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'p_contabile_id', p_contabile_id,
                'p_ripensamenti', p_ripensamenti),
            NULL::uuid,
            'pagamenti.fn_get_ripensamento_fuori_capienza',
            'servono la distinta e un elenco di righe da ripensare');
    END IF;

    -- 2) IL PERIMETRO, sulla distinta di partenza.
    IF NOT EXISTS (SELECT 1 FROM pagamenti.vendite_contabili c WHERE c.id = p_contabile_id)
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              v_utente,
              script.fn_resolve_emittente_fiscale_id('contabile', p_contabile_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_get_ripensamento_fuori_capienza',
            'E_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_id', p_contabile_id),
            NULL::uuid,
            p_contabile_id::text);
    END IF;

    -- 3) GLI STORNI: ogni riga col movimento libera cio' che occupava.
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
               'fattura_id',  cr.fattura_id,
               'scadenza_id', cr.scadenza_id,
               'importo',     -cr.importo)), '[]'::jsonb)
      INTO v_ipotesi
      FROM pagamenti.vendite_contabili_righe cr
      JOIN pagamenti.vendite_contabili_righe_stati st ON st.id = cr.stato_id
     WHERE cr.contabile_id = p_contabile_id
       AND cr.fattura_id IS NOT NULL
       AND st.ha_movimento IS TRUE
       AND cr.id IN (SELECT (e.v ->> 'contabile_riga_id')::bigint
                       FROM jsonb_array_elements(p_ripensamenti) AS e(v)
                      WHERE jsonb_typeof(e.v -> 'contabile_riga_id') = 'number');

    -- 4) LE DESTINAZIONI sulle fatture, nell'ordine in cui il verbo le scrive.
    FOR v_dest IN
        SELECT cr.id                                         AS riga_id,
               d.ord::integer                                AS posizione,
               f.id                                          AS fattura_id,
               s.id                                          AS scadenza_id,
               s.numero_rata,
               s.data_scadenza,
               s.importo                                     AS importo_rata,
               (d.v ->> 'importo')::numeric                  AS importo,
               COALESCE((d.v ->> 'forzata')::boolean, false) AS forzata
          FROM jsonb_array_elements(p_ripensamenti) WITH ORDINALITY AS e(v, ord)
          JOIN pagamenti.vendite_contabili_righe cr
            ON cr.contabile_id = p_contabile_id
           AND cr.id = CASE WHEN jsonb_typeof(e.v -> 'contabile_riga_id') = 'number'
                            THEN (e.v ->> 'contabile_riga_id')::bigint END
         CROSS JOIN LATERAL jsonb_array_elements(
                        CASE WHEN jsonb_typeof(e.v -> 'destinazioni') = 'array'
                             THEN e.v -> 'destinazioni' ELSE '[]'::jsonb END)
                    WITH ORDINALITY AS d(v, ord)
          JOIN vendite.fatture f
            ON f.id = CASE WHEN jsonb_typeof(d.v -> 'fattura_id') = 'number'
                           THEN (d.v ->> 'fattura_id')::bigint END
          LEFT JOIN vendite.fatture_scadenze s
            ON s.id = (d.v ->> 'scadenza_id')::bigint
           AND s.fattura_id = f.id
         WHERE d.v ->> 'tipo' = 'FATTURA'
           AND jsonb_typeof(d.v -> 'importo') = 'number'
           -- Una rata di un'altra fattura si salta, non diventa «senza rata».
           AND (d.v ->> 'scadenza_id' IS NULL OR s.id IS NOT NULL)
           AND COALESCE(script.fn_check_user_emittente_scope(
                   v_utente,
                   script.fn_resolve_emittente_fiscale_id('fattura', f.id)), false)
         ORDER BY e.ord, d.ord
    LOOP
        v_importo := v_dest.importo;

        -- Chi e' gia' forzato l'ha gia' dichiarata.
        IF v_dest.forzata IS FALSE THEN
            IF v_dest.scadenza_id IS NOT NULL THEN
                SELECT r.saldo, r.in_lavorazione
                  INTO v_saldo, v_in_lavorazione
                  FROM pagamenti.fn_get_saldi_rate_con_ipotesi(
                           ARRAY[v_dest.scadenza_id], NULL, v_ipotesi) r;
            ELSE
                -- Senza rata, come nel guard: il residuo del documento, meno
                -- cio' che questo elenco ci avra' gia' scritto.
                SELECT r.saldo,
                       r.in_lavorazione
                       + COALESCE((SELECT sum(h.importo)
                                     FROM jsonb_to_recordset(v_ipotesi)
                                          AS h(fattura_id bigint, importo numeric)
                                    WHERE h.fattura_id = v_dest.fattura_id), 0)
                  INTO v_saldo, v_in_lavorazione
                  FROM pagamenti.fn_get_saldo_fattura(v_dest.fattura_id) r;
            END IF;

            v_residuo := COALESCE(v_saldo, 0) - COALESCE(v_in_lavorazione, 0);

            IF NOT COALESCE(script.fn_check_importo_in_capienza(v_importo, v_residuo), false) THEN
                contabile_riga_id := v_dest.riga_id;
                posizione         := v_dest.posizione;
                fattura_id        := v_dest.fattura_id;
                scadenza_id       := v_dest.scadenza_id;
                numero_rata       := v_dest.numero_rata;
                data_scadenza     := v_dest.data_scadenza;
                residuo           := v_residuo;
                importo           := v_importo;
                importo_rata      := v_dest.importo_rata;
                RETURN NEXT;
            END IF;
        END IF;

        v_ipotesi := v_ipotesi || jsonb_build_array(jsonb_build_object(
            'fattura_id',  v_dest.fattura_id,
            'scadenza_id', v_dest.scadenza_id,
            'importo',     v_importo));
    END LOOP;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_get_ripensamento_fuori_capienza(p_contabile_id bigint, p_ripensamenti jsonb)
IS 'Quali destinazioni di un ripensamento non troveranno spazio sulla loro rata, o sul residuo del documento se non la indicano: riceve lo stesso elenco di pagamenti.fn_ripensa_righe, non scrive niente, e restituisce una riga per destinazione, nominata dalla riga ripensata e dalla posizione nel suo elenco (da 1), con fattura, rata, residuo, importo e importo_rata, l''importo della rata col suo segno: negativo, la rata e'' da rimborsare (senza rata le quattro colonne della rata sono vuote). Serve dopo un E_RIGA_CONTABILE_CAPIENZA_SUPERATA del verbo, per forzare solo le destinazioni che lo chiedono. Segue l''ordine del verbo: prima gli storni di tutte le righe, poi le destinazioni una alla volta. Una destinazione senza spazio si conta come se occupasse la rata, perche'' al secondo tentativo entra forzata: cosi'' basta una conferma. Con la forzatura gia'' dichiarata la capienza non si chiede. Non giudica il resto: una riga di un''altra distinta, una fattura fuori perimetro o una rata di un''altra fattura si saltano, e a rifiutarle e'' il verbo; un elenco vuoto dice solo che nessuna destinazione e'' senza spazio. La regola e'' script.fn_check_importo_in_capienza, lo spazio viene da pagamenti.fn_get_saldi_rate_con_ipotesi per la rata e da pagamenti.fn_get_saldo_fattura per il documento: le stesse del guard della rata, che resta il solo a fermare. DEFINER, con l''azione registra_distinta e il perimetro della distinta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
