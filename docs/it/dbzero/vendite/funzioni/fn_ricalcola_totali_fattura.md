{% include-markdown "it/dbzero/vendite/manual/fn_ricalcola_totali_fattura.md" %}
# ⚙️ Funzione `fn_ricalcola_totali_fattura`

```sql
CREATE FUNCTION fn_ricalcola_totali_fattura(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_ricalcola_totali_fattura(p_fattura_id bigint)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
-- Scopo: ricalcola imponibile, imposta, fondi, arrotondamento e
--        totale a pagare della fattura, aggiornando il saldo
--        dell'ambito di compensazione.
-- Regole: totale a pagare = totale documento + fondi + arrotondamento
--         precedente + attuale. Il precedente e' il saldo dell'ambito col
--         segno girato: cio' che le altre fatture hanno chiesto in piu' si
--         toglie, cio' che hanno chiesto in meno si aggiunge. Il saldo e' la
--         somma dei contributi (vendite.fn_contributo_arrotondamento) e si
--         legge al netto del proprio, cosi' una riesecuzione ripete il primo
--         calcolo. Il riporto puo' portare il totale a pagare sotto zero: il
--         segno del documento e' quello di totale_doc, e non cambia.
DECLARE
    v_imponibile_tot  vendite.fatture.imponibile_tot%TYPE;
    v_imposta_tot     vendite.fatture.imposta_tot%TYPE;
    v_totale_doc      vendite.fatture.totale_doc%TYPE;
    v_totale_fondi    vendite.fatture_fondi_fattura.importo%TYPE;
    v_totale_a_pagare vendite.fatture.totale_a_pagare%TYPE;
    v_raw_totale      vendite.fatture.totale_a_pagare%TYPE;
    v_round_totale    vendite.fatture.totale_a_pagare%TYPE;
    v_arro_attuale    vendite.fatture.arrotondamento_attuale%TYPE;
    v_arro_precedente vendite.fatture.arrotondamento_precedente%TYPE;
    -- Tipo esplicito: una somma di due colonne (vendite.fn_contributo_arrotondamento).
    v_arro_proprio    numeric;
    v_saldo_scope     vendite.fatture_arrotondamenti_scope.saldo_arrotondamento%TYPE;
    v_saldo_altre     vendite.fatture_arrotondamenti_scope.saldo_arrotondamento%TYPE;
    v_billing_account_id          vendite.fatture.billing_account_id%TYPE;
    v_tipo_doc_fiscale_id         vendite.fatture.tipo_doc_fiscale_id%TYPE;
    v_emittente_soggetto_ruolo_id vendite.fatture.emittente_soggetto_ruolo_id%TYPE;
    v_valuta_id      vendite.fatture.valuta_id%TYPE;
    v_termine_id     vendite.fatture.termine_pagamento_id%TYPE;
    v_modalita_id    vendite.fatture.modalita_pagamento_id%TYPE;
    v_utility_id     config.utilities.id%TYPE;
    v_min_soglia_min anagrafiche.emittenti_fiscali_utilities.minimo_soglia_min%TYPE;
    v_min_soglia_max anagrafiche.emittenti_fiscali_utilities.minimo_soglia_max%TYPE;
    v_decimali       anagrafiche.emittenti_fiscali_utilities.arrotondamento_importi_dec%TYPE;
    v_metodo         anagrafiche.emittenti_fiscali_utilities.metodo_arrotondamento_importi%TYPE;
BEGIN
    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_ricalcola_totali_fattura', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_fattura_id', 'valore', p_fattura_id), NULL::uuid, 'p_fattura_id obbligatorio e > 0');
    END IF;

    -- L'ambito comprende le condizioni di pagamento. L'utility si legge dalla
    -- testata e non si indovina: senza, E_CONFIG_MANCANTE poche righe sotto.
    SELECT f.billing_account_id, f.tipo_doc_fiscale_id, f.emittente_soggetto_ruolo_id, f.valuta_id,
           f.termine_pagamento_id, f.modalita_pagamento_id,
           vendite.fn_contributo_arrotondamento(f.arrotondamento_precedente, f.arrotondamento_attuale),
           f.utility_id
      INTO v_billing_account_id, v_tipo_doc_fiscale_id, v_emittente_soggetto_ruolo_id, v_valuta_id,
           v_termine_id, v_modalita_id, v_arro_proprio, v_utility_id
      FROM vendite.fatture f WHERE f.id = p_fattura_id
       FOR NO KEY UPDATE;

    -- ⭐ I fondi si riallineano PRIMA di sommarli: un fondo la cui sorgente
    --   si e' coperta cade qui, e il totale nasce gia' senza. Il sync non
    --   legge i totali di questa fattura.
    --   ⚠️ L'ordine dei lucchetti e' riga della fattura (la SELECT qui
    --   sopra), poi la fila sulle sorgenti: lo stesso della conferma e
    --   dell'annullo di un riporto. Invertito, si fermerebbero a vicenda.
    PERFORM vendite.fn_sync_contabili_fondo_fattura(p_fattura_id);

    SELECT COALESCE(SUM(r.imponibile), 0), COALESCE(SUM(r.imposta), 0)
      INTO v_imponibile_tot, v_imposta_tot
      FROM vendite.fatture_riepiloghi_iva r WHERE r.fattura_id = p_fattura_id;

    v_totale_fondi := vendite.fn_get_totale_fondi_fattura(p_fattura_id);
    v_totale_doc := COALESCE(v_imponibile_tot, 0) + COALESCE(v_imposta_tot, 0);

    -- I parametri effettivi: la riga dell'emittente, o i valori di sistema
    -- dell'utility. Zero righe solo se l'utility manca.
    SELECT p.minimo_soglia_min, p.minimo_soglia_max, p.arrotondamento_importi_dec, p.metodo_arrotondamento_importi
      INTO v_min_soglia_min, v_min_soglia_max, v_decimali, v_metodo
      FROM anagrafiche.fn_parametri_importo_utility(v_emittente_soggetto_ruolo_id, v_utility_id) p;

    IF v_decimali IS NULL THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_ricalcola_totali_fattura', 'E_CONFIG_MANCANTE',
            jsonb_build_object('emittente', v_emittente_soggetto_ruolo_id, 'utility_id', v_utility_id, 'fattura_id', p_fattura_id),
            NULL::uuid, concat('utility mancante o sconosciuta per fattura ', p_fattura_id));
    END IF;

    -- ⛔ La riga d'ambito si blocca PRIMA di leggerla: il saldo si riscrive per
    --   intero, e due fatture dello stesso ambito ricalcolate insieme si
    --   cancellerebbero il contributo. Nasce a zero se manca, perche' una riga
    --   che non c'e' non si blocca. Lucchetti: fattura, sorgenti dei fondi, ambito.
    INSERT INTO vendite.fatture_arrotondamenti_scope (
        billing_account_id, utility_id, tipo_doc_fiscale_id, emittente_soggetto_ruolo_id,
        valuta_id, termine_pagamento_id, modalita_pagamento_id, saldo_arrotondamento)
    VALUES (v_billing_account_id, v_utility_id, v_tipo_doc_fiscale_id, v_emittente_soggetto_ruolo_id,
            v_valuta_id, v_termine_id, v_modalita_id, 0)
    ON CONFLICT (billing_account_id, utility_id, tipo_doc_fiscale_id, emittente_soggetto_ruolo_id,
                 valuta_id, termine_pagamento_id, modalita_pagamento_id) DO NOTHING;

    PERFORM 1
       FROM vendite.fatture_arrotondamenti_scope s
      WHERE s.billing_account_id          = v_billing_account_id
        AND s.utility_id                  = v_utility_id
        AND s.tipo_doc_fiscale_id         = v_tipo_doc_fiscale_id
        AND s.emittente_soggetto_ruolo_id = v_emittente_soggetto_ruolo_id
        AND s.valuta_id                   = v_valuta_id
        AND s.termine_pagamento_id  IS NOT DISTINCT FROM v_termine_id
        AND s.modalita_pagamento_id IS NOT DISTINCT FROM v_modalita_id
        FOR NO KEY UPDATE;

    -- Il saldo al netto del proprio contributo: cio' che le altre fatture
    -- dell'ambito hanno chiesto in piu' (positivo) o in meno (negativo).
    v_saldo_scope := vendite.fn_get_arrotondamento_scope(
        v_billing_account_id, v_utility_id, v_tipo_doc_fiscale_id,
        v_emittente_soggetto_ruolo_id, v_valuta_id,
        v_termine_id, v_modalita_id);
    v_saldo_altre     := COALESCE(v_saldo_scope, 0) - v_arro_proprio;
    v_arro_precedente := -v_saldo_altre;

    v_raw_totale := v_totale_doc + COALESCE(v_totale_fondi, 0) + COALESCE(v_arro_precedente, 0);
    v_round_totale := script.fn_arrotonda_importo(v_raw_totale, v_decimali, v_metodo);

    v_arro_attuale := v_round_totale - v_raw_totale;
    v_totale_a_pagare := v_raw_totale + v_arro_attuale;

    PERFORM vendite.fn_set_arrotondamento_scope(
        v_billing_account_id, v_utility_id, v_tipo_doc_fiscale_id,
        v_emittente_soggetto_ruolo_id, v_valuta_id,
        v_saldo_altre + vendite.fn_contributo_arrotondamento(v_arro_precedente, v_arro_attuale),
        v_termine_id, v_modalita_id);

    UPDATE vendite.fatture f
       SET imponibile_tot = v_imponibile_tot, imposta_tot = v_imposta_tot, totale_doc = v_totale_doc,
           arrotondamento_precedente = v_arro_precedente, arrotondamento_attuale = v_arro_attuale, totale_a_pagare = v_totale_a_pagare,
           minimo = ((v_min_soglia_min IS NOT NULL AND v_totale_a_pagare >= v_min_soglia_min) AND (v_min_soglia_max IS NULL OR v_totale_a_pagare <= v_min_soglia_max)),
           data_update = now(), user_update = current_user
     WHERE f.id = p_fattura_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_ricalcola_totali_fattura(p_fattura_id bigint)
IS 'Ricalcola totali e arrotondamento della fattura. Blocca la riga della fattura, riallinea i suoi fondi (vendite.fn_sync_contabili_fondo_fattura), poi somma: totale documento = imponibile + imposta dei riepiloghi IVA; totale a pagare = totale documento + fondi applicati + arrotondamento precedente + arrotondamento attuale. Il precedente e'' il saldo dell''ambito (vendite.fatture_arrotondamenti_scope) col segno girato: cio'' che le altre fatture hanno chiesto in meno si aggiunge, cio'' che hanno chiesto in piu'' si toglie, cosi'' lo scarto fra chiesto e dovuto non si accumula. L''ambito comprende termine e modalita'' di pagamento; la sua riga si blocca prima di leggerla, e il saldo si legge al netto del contributo di questa fattura (vendite.fn_contributo_arrotondamento): una riesecuzione ripete il primo calcolo. Il riporto puo'' portare sotto zero il totale a pagare di un documento piccolo; il totale documento non cambia. L''utility si legge dalla testata. Decimali, metodo e soglie del minimo vengono da anagrafiche.fn_parametri_importo_utility (la riga dell''emittente, o il valore di sistema dell''utility); senza utility E_CONFIG_MANCANTE. Arrotonda con script.fn_arrotonda_importo. Non tocca il piano rate: chi ricalcola una fattura che ne ha gia'' uno lo rigenera con vendite.fn_genera_scadenze_fattura.';
```

</div>

---
{% include-markdown "signature-core.md" %}
