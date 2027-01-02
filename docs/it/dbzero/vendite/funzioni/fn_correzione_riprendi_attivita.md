{% include-markdown "it/dbzero/vendite/manual/fn_correzione_riprendi_attivita.md" %}
# ⚙️ Funzione `fn_correzione_riprendi_attivita`

```sql
CREATE FUNCTION fn_correzione_riprendi_attivita(p_fattura_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_correzione_riprendi_attivita(p_fattura_id bigint)
 RETURNS TABLE(attivita_fatturabile_id bigint)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: rimettere in carico al lotto della fattura le attivita' da cui si
--   rigenera, e solo quelle. Va chiamata una volta, dentro la transazione che
--   rigenera e chiude: se un passo dopo fallisce, torna tutto libero.
DECLARE
    v_utente     config.user_override_azioni.auth_user_id%TYPE;
    v_fattura    vendite.fatture%ROWTYPE;
    v_corr       vendite.correzioni_fatture%ROWTYPE;
    v_batch      vendite.fatturazione_lotti.lock_batch_id%TYPE;
    v_commesse   vendite.commesse.id%TYPE[];
    v_commessa   vendite.commesse.id%TYPE;
    -- i documenti delle attivita' riservate: chiavi composte, non una colonna
    v_gruppi     text[];
    v_da_emett   vendite.commesse_attivita.id%TYPE[];
    v_prese      vendite.attivita_fatturabili.id%TYPE[] := ARRAY[]::bigint[];
    v_lasciate   vendite.attivita_fatturabili.id%TYPE[] := ARRAY[]::bigint[];
    -- la testata attesa e quella che l'attivita' produrrebbe: oggetti
    -- composti, nella forma di vendite.fn_build_fattura_key
    v_attesa     jsonb;
    v_pagamento  jsonb;
    v_r          record;
    -- nudo: un conteggio
    v_n          integer;
    -- nomi leggibili di cio' che non torna, per la frase
    v_diverse    text[];
BEGIN
    v_utente := script.fn_utente_di_sessione('vendite.fn_correzione_riprendi_attivita');

    -- Le GUC che dentro un verbo DEFINER aprirebbero una porta si spengono
    -- all'ingresso: l'app puo' averle accese prima della chiamata.
    PERFORM set_config('zeroerp.correzione_fattura', '', true);
    PERFORM set_config('zeroerp.recupero_numeri_fatture', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);

    PERFORM script.fn_guard_azione(v_utente, 'correggi_fattura_numerata');

    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_correzione_riprendi_attivita', 'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_fattura_id', p_fattura_id),
            NULL::uuid, 'vendite.fn_correzione_riprendi_attivita',
            'p_fattura_id (obbligatorio, maggiore di zero)');
    END IF;

    -- Il perimetro prima di tutto il resto: fuori, la fattura «non c'e'».
    IF NOT script.fn_scope_ef_via(v_utente, 'fattura', p_fattura_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_correzione_riprendi_attivita', 'E_FATTURA_NON_TROVATA',
            jsonb_build_object('detail', 'fattura inesistente o fuori perimetro',
                               'fattura_id', p_fattura_id),
            NULL::uuid, p_fattura_id::text);
    END IF;

    -- I lucchetti nell'ordine del recupero dei numeri: lotto, poi fattura.
    -- ⚠️ FOR UPDATE sulla fattura: ferma anche l'INSERT di un tentativo SDI,
    --   che dalla sua chiave esterna chiede un FOR KEY SHARE.
    PERFORM 1
       FROM vendite.fatturazione_lotti l
      WHERE l.id = (SELECT lf.lotto_id
                      FROM vendite.fatturazione_lotti_fatture lf
                     WHERE lf.fattura_id = p_fattura_id)
        FOR UPDATE;

    SELECT f.*
      INTO v_fattura
      FROM vendite.fatture f
     WHERE f.id = p_fattura_id
       FOR UPDATE;

    SELECT c.*
      INTO v_corr
      FROM vendite.correzioni_fatture c
     WHERE c.fattura_id = p_fattura_id
       AND c.chiusa_il IS NULL
       FOR UPDATE;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_correzione_riprendi_attivita', 'E_CORREZIONE_NON_APERTA',
            jsonb_build_object(
                'fattura_id', p_fattura_id,
                'bersaglio',  jsonb_build_array(
                    jsonb_build_object('tipo', 'FATTURA', 'id', p_fattura_id::text))),
            NULL::uuid,
            COALESCE(v_fattura.numero::text, '-'));
    END IF;

    SELECT l.lock_batch_id
      INTO v_batch
      FROM vendite.fatturazione_lotti l
     WHERE l.id = v_corr.lotto_id;

    SELECT array_agg(DISTINCT ca.commessa_id),
           array_agg(DISTINCT vendite.fn_gruppo_fatturabile_key_di_attivita(
                                  ca.sorgente_tipo_id, ca.segment_key, ca.commessa_id))
      INTO v_commesse, v_gruppi
      FROM vendite.correzioni_fatture_attivita r
      JOIN vendite.commesse_attivita ca ON ca.id = r.commessa_attivita_id
     WHERE r.correzione_id = v_corr.id;

    v_commesse := COALESCE(v_commesse, ARRAY[]::bigint[]);
    v_gruppi   := COALESCE(v_gruppi, ARRAY[]::text[]);

    -- Che cosa emettera' la madre: serve a non toccare, dopo, un'attivita' che
    -- era gia' emessa per conto suo.
    SELECT COALESCE(array_agg(ca.id), ARRAY[]::bigint[])
      INTO v_da_emett
      FROM vendite.commesse_attivita ca
     WHERE ca.commessa_id = ANY (v_commesse)
       AND ca.stato_emissione = 'NON_EMESSA'
       AND vendite.fn_gruppo_fatturabile_key_di_attivita(
               ca.sorgente_tipo_id, ca.segment_key, ca.commessa_id) = ANY (v_gruppi);

    -- ══ 1. L'emissione, a nome del lotto della fattura ═══════════
    -- Per lui la riserva non trattiene.
    FOREACH v_commessa IN ARRAY v_commesse LOOP
        PERFORM 1
           FROM vendite.fn_emit_attivita_fatturabili_da_commessa(
                    v_commessa, true, false, v_gruppi, v_batch);
    END LOOP;

    -- Una riservata che la madre non ha emesso non e' pronta. Nemmeno quella
    -- che era gia' emessa prima di qui: l'ha presa un'altra strada (o questa
    -- funzione, chiamata due volte), e saltarla la toglierebbe alla fattura.
    SELECT count(*)
      INTO v_n
      FROM vendite.correzioni_fatture_attivita r
      JOIN vendite.commesse_attivita ca ON ca.id = r.commessa_attivita_id
     WHERE r.correzione_id = v_corr.id
       AND ((ca.stato_emissione = 'NON_EMESSA' AND ca.stato_approvazione <> 'RIFIUTATA')
            OR (ca.stato_emissione = 'EMESSA' AND ca.id <> ALL (v_da_emett)));

    IF v_n > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_correzione_riprendi_attivita', 'E_CORREZIONE_ATTIVITA_NON_PRONTE',
            jsonb_build_object(
                'fattura_id',    p_fattura_id,
                'correzione_id', v_corr.id,
                'quante',        v_n,
                'bersaglio',     jsonb_build_array(
                    jsonb_build_object('tipo', 'FATTURA', 'id', p_fattura_id::text))),
            NULL::uuid,
            v_n::text, v_fattura.numero::text);
    END IF;

    -- ══ 2. Quali restano: prima le riservate, poi le nuove ═══════
    v_attesa := jsonb_build_object(
        'billing_account_id',          v_fattura.billing_account_id,
        'tipo_doc_fiscale_id',         v_fattura.tipo_doc_fiscale_id,
        'valuta_id',                   v_fattura.valuta_id,
        'emittente_soggetto_ruolo_id', v_fattura.emittente_soggetto_ruolo_id,
        'reseller_id',                 v_fattura.reseller_id,
        'utility_id',                  v_fattura.utility_id);

    FOR v_r IN
        SELECT af.id,
               (ris.id IS NOT NULL) AS riservata,
               (af.sospesa IS TRUE
                -- ⚠️ Ancora posticipata OGGI, non alla data della fattura: il giro
                -- che l'aveva presa guardava il suo giorno, che puo' venire dopo.
                OR COALESCE(af.posticipa_al > script.fn_data_operativa(), false)) AS fuori,
               (ca.competenza_mese <= v_corr.competenza_mese) AS in_competenza,
               vendite.fn_build_fattura_key(af.id) AS chiave
          FROM vendite.attivita_fatturabili af
          JOIN vendite.commesse_attivita ca ON ca.id = af.commessa_attivita_id
          LEFT JOIN vendite.correzioni_fatture_attivita ris
            ON ris.commessa_attivita_id = ca.id
           AND ris.correzione_id = v_corr.id
         WHERE ca.id = ANY (v_da_emett)
           AND ca.stato_emissione = 'EMESSA'
           AND af.fattura_riga_id IS NULL
         ORDER BY (ris.id IS NULL), af.data_attivita, af.id
    LOOP
        IF v_r.fuori THEN
            v_lasciate := v_lasciate || v_r.id;
            CONTINUE;
        END IF;

        -- Che cosa cambierebbe sulla testata. Natura, registro e serie si
        -- guardano dopo, quando il segno del documento e' noto.
        SELECT array_agg(d.nome ORDER BY d.ord)
          INTO v_diverse
          FROM (VALUES (1, 'billing_account_id',          'cliente'),
                       (2, 'emittente_soggetto_ruolo_id', 'azienda'),
                       (3, 'utility_id',                  'utility'),
                       (4, 'tipo_doc_fiscale_id',         'tipo di fattura'),
                       (5, 'valuta_id',                   'valuta'),
                       (6, 'reseller_id',                 'reseller')) AS d(ord, chiave, nome)
         WHERE (v_r.chiave ->> d.chiave) IS DISTINCT FROM (v_attesa ->> d.chiave);

        -- Una fattura sola non porta due scadenzari.
        IF v_pagamento IS NOT NULL
           AND v_pagamento IS DISTINCT FROM jsonb_build_object(
                   'termine',  v_r.chiave -> 'termine_pagamento_id',
                   'modalita', v_r.chiave -> 'modalita_pagamento_id') THEN
            v_diverse := array_append(COALESCE(v_diverse, ARRAY[]::text[]), 'condizioni di pagamento'::text);
        END IF;

        IF v_diverse IS NULL AND (v_r.riservata OR v_r.in_competenza) THEN
            v_prese := v_prese || v_r.id;
            v_pagamento := COALESCE(v_pagamento, jsonb_build_object(
                'termine',  v_r.chiave -> 'termine_pagamento_id',
                'modalita', v_r.chiave -> 'modalita_pagamento_id'));
        ELSIF v_r.riservata THEN
            EXIT;
        ELSE
            v_lasciate := v_lasciate || v_r.id;
            v_diverse := NULL;
        END IF;
    END LOOP;

    -- ══ 3. Il lucchetto del lotto, e la natura dal segno ═════════
    IF v_diverse IS NULL THEN
        -- Le nuove che non sono di questa fattura tornano libere.
        PERFORM 1 FROM vendite.fn_libera_attivita_fatturabili(v_lasciate);

        UPDATE vendite.attivita_fatturabili af
           SET lock_in_fatturazione = true,
               lock_batch_id        = v_batch,
               stato_esecuzione     = 'PENDING'
         WHERE af.id = ANY (v_prese);

        -- Le nuove entrano nella riserva: da qui la chiusura le cerca sulle
        -- righe, come quelle che c'erano gia'.
        INSERT INTO vendite.correzioni_fatture_attivita
               (correzione_id, commessa_attivita_id, gruppo_key)
        SELECT v_corr.id, ca.id,
               vendite.fn_gruppo_fatturabile_key_di_attivita(
                   ca.sorgente_tipo_id, ca.segment_key, ca.commessa_id)
          FROM vendite.attivita_fatturabili af
          JOIN vendite.commesse_attivita ca ON ca.id = af.commessa_attivita_id
         WHERE af.id = ANY (v_prese)
        ON CONFLICT ON CONSTRAINT uq_correzioni_fatture_attivita_correzione_attivita DO NOTHING;

        PERFORM vendite.fn_lotto_natura_dal_segno(v_corr.lotto_id);

        -- Fattura o nota di credito, e quindi registro e serie: la regola del
        -- segno ha appena deciso, e deve dire cio' che la fattura e'.
        SELECT array_agg(DISTINCT d.nome)
          INTO v_diverse
          FROM unnest(v_prese) AS p(id)
         CROSS JOIN LATERAL vendite.fn_build_fattura_key(p.id) AS k(chiave)
          LEFT JOIN vendite.registri_fatturazione rg ON rg.id = v_fattura.registro_id
         CROSS JOIN LATERAL (VALUES
              ('fattura o nota di credito', k.chiave ->> 'natura_doc_id', v_fattura.natura_doc_id::text),
              ('registro',                  k.chiave ->> 'registro_id',   v_fattura.registro_id::text),
              ('serie',
               COALESCE(NULLIF(k.chiave ->> 'serie', ''), rg.serie_default, ''),
               COALESCE(NULLIF(v_fattura.serie, ''), rg.serie_default, ''))
              ) AS d(nome, nuova, attuale)
         WHERE d.nuova IS DISTINCT FROM d.attuale;
    END IF;

    IF v_diverse IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_correzione_riprendi_attivita', 'E_CORREZIONE_TESTATA_DIVERSA',
            jsonb_build_object(
                'fattura_id',    p_fattura_id,
                'correzione_id', v_corr.id,
                'diverse',       to_jsonb(v_diverse),
                'bersaglio',     jsonb_build_array(
                    jsonb_build_object('tipo', 'FATTURA', 'id', p_fattura_id::text))),
            NULL::uuid,
            v_fattura.numero::text, array_to_string(v_diverse, ', '));
    END IF;

    -- ══ 4. Le condizioni di pagamento seguono la sorgente ════════
    UPDATE vendite.fatture f
       SET termine_pagamento_id  = (v_pagamento ->> 'termine')::bigint,
           modalita_pagamento_id = (v_pagamento ->> 'modalita')::integer
     WHERE f.id = p_fattura_id
       AND v_pagamento IS NOT NULL
       AND (f.termine_pagamento_id  IS DISTINCT FROM (v_pagamento ->> 'termine')::bigint
            OR f.modalita_pagamento_id IS DISTINCT FROM (v_pagamento ->> 'modalita')::integer);

    RETURN QUERY
    SELECT af.id
      FROM vendite.attivita_fatturabili af
     WHERE af.id = ANY (v_prese)
     ORDER BY af.data_attivita, af.id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_correzione_riprendi_attivita(p_fattura_id bigint)
IS 'Verbo SECURITY DEFINER, primo passo della chiusura di una correzione: rimette in carico al lotto della fattura le attivita'' da cui si rigenera, e le rende. Permesso correggi_fattura_numerata, perimetro sulla fattura, correzione aperta (E_CORREZIONE_NON_APERTA). Riemette le attivita'' riservate e quelle dello stesso documento entro la competenza della correzione, le lucchetta, e aggiunge le nuove alla riserva (vendite.correzioni_fatture_attivita). Una riservata non emettibile, o gia'' emessa da un''altra strada, ferma (E_CORREZIONE_ATTIVITA_NON_PRONTE); annullata, rifiutata, sospesa o ancora posticipata resta fuori. Se una riservata porterebbe la fattura a un altro cliente, azienda, utility, tipo, valuta, reseller, registro o serie, o ne cambierebbe il segno fra fattura e nota di credito, ferma con E_CORREZIONE_TESTATA_DIVERSA, che dice che cosa cambia; una nuova che porterebbe altrove torna libera. Termine e modalita'' di pagamento della fattura seguono le attivita''. Va chiamata una volta (la seconda si ferma con E_CORREZIONE_ATTIVITA_NON_PRONTE), nella transazione che rigenera le righe e chiama vendite.fn_chiudi_correzione_fattura: il chiamante scrive le righe di queste sole attivita''.';
```

</div>

---
{% include-markdown "signature-core.md" %}
