{% include-markdown "it/dbzero/vendite/manual/fn_apri_correzione_fattura.md" %}
# ⚙️ Funzione `fn_apri_correzione_fattura`

```sql
CREATE FUNCTION fn_apri_correzione_fattura(p_fattura_id bigint, p_motivo text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_apri_correzione_fattura(p_fattura_id bigint, p_motivo text)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: aprire la correzione di una fattura numerata. Ordine: utente e
--   permesso, perimetro, lucchetti, motivi, traccia a dati intatti, PDF,
--   tentativo SDI, plafond, bozza, svuotamento.
DECLARE
    v_utente     config.user_override_azioni.auth_user_id%TYPE;
    v_fattura    vendite.fatture%ROWTYPE;
    v_lotto_id   vendite.fatturazione_lotti.id%TYPE;
    v_competenza vendite.fatturazione_lotti.competenza_mese%TYPE;
    v_corr_id    vendite.correzioni_fatture.id%TYPE;
    v_id         anagrafiche.soggetti_titoli_iva_movimenti.id%TYPE;
    v_serie      vendite.registri_fatturazione_progressivi.serie%TYPE;
BEGIN
    v_utente := script.fn_utente_di_sessione('vendite.fn_apri_correzione_fattura');

    -- Le GUC che dentro un verbo DEFINER aprirebbero una porta si spengono
    -- all'ingresso: l'app puo' averle accese prima della chiamata.
    PERFORM set_config('zeroerp.correzione_fattura', '', true);
    PERFORM set_config('zeroerp.recupero_numeri_fatture', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);

    PERFORM script.fn_guard_azione(v_utente, 'correggi_fattura_numerata');

    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_apri_correzione_fattura', 'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_fattura_id', p_fattura_id),
            NULL::uuid, 'vendite.fn_apri_correzione_fattura',
            'p_fattura_id (obbligatorio, maggiore di zero)');
    END IF;

    -- Il perimetro prima di tutto il resto: fuori, la fattura «non c'e'».
    IF NOT script.fn_scope_ef_via(v_utente, 'fattura', p_fattura_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_apri_correzione_fattura', 'E_FATTURA_NON_TROVATA',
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

    -- La fila della sequenza, dopo le righe come nella numerazione: chi sta
    -- numerando una successiva dello stesso registro finisce prima, e i motivi
    -- qui sotto la vedono.
    -- ⚠️ La fila e' per serie, la domanda per registro: si prendono le serie di
    --   tutte le fatture del cliente, in ordine fisso come nel recupero. Una senza
    --   numero avra' la serie che le dara' vendite.fn_assign_numero_fattura.
    FOR v_serie IN
        SELECT DISTINCT CASE WHEN o.numero IS NOT NULL THEN COALESCE(o.serie, '')
                             ELSE COALESCE(o.serie, r.serie_default, '') END AS serie
          FROM vendite.fatture o
          JOIN vendite.registri_fatturazione r ON r.id = o.registro_id
         WHERE o.billing_account_id = v_fattura.billing_account_id
           AND o.registro_id = v_fattura.registro_id
         ORDER BY 1
    LOOP
        PERFORM vendite.fn_blocca_sequenza_progressivo(v_fattura.registro_id, v_serie);
    END LOOP;

    IF p_motivo IS NULL OR btrim(p_motivo) = '' THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_apri_correzione_fattura', 'E_CORREZIONE_MOTIVO_OBBLIGATORIO',
            jsonb_build_object('campo', 'motivo'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- I motivi, sotto i lucchetti: sono quelli che chi mostra il pulsante ha
    -- gia' letto, e qui valgono.
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', 'fn_apri_correzione_fattura',
        script.fn_check_fattura_correggibile(p_fattura_id),
        p_context_extra => jsonb_build_object(
            'fattura_id', p_fattura_id,
            'bersaglio',  jsonb_build_array(
                jsonb_build_object('tipo', 'FATTURA', 'id', p_fattura_id::text))));

    SELECT l.id, COALESCE(v_fattura.competenza_mese, l.competenza_mese)
      INTO v_lotto_id, v_competenza
      FROM vendite.fatturazione_lotti_fatture lf
      JOIN vendite.fatturazione_lotti l ON l.id = lf.lotto_id
     WHERE lf.fattura_id = p_fattura_id;

    -- ══ 1. La traccia, a dati intatti ════════════════════════════
    INSERT INTO vendite.correzioni_fatture AS c
           (emittente_soggetto_ruolo_id, fattura_id, lotto_id, competenza_mese,
            anno, serie, numero, motivo, auth_user_id,
            contenuto_prima, plafond_movimenti)
    SELECT v_fattura.emittente_soggetto_ruolo_id, p_fattura_id, v_lotto_id, v_competenza,
           v_fattura.anno, COALESCE(v_fattura.serie, ''), v_fattura.numero,
           btrim(p_motivo), v_utente,
           jsonb_build_object(
               'testata',        to_jsonb(v_fattura),
               'righe',          (SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY x.riga_nr), '[]'::jsonb)
                                    FROM vendite.fatture_righe x WHERE x.fattura_id = p_fattura_id),
               'riepiloghi_iva', (SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY x.id), '[]'::jsonb)
                                    FROM vendite.fatture_riepiloghi_iva x WHERE x.fattura_id = p_fattura_id),
               'scadenze',       (SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY x.numero_rata), '[]'::jsonb)
                                    FROM vendite.fatture_scadenze x WHERE x.fattura_id = p_fattura_id),
               'indirizzi',      (SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY x.id), '[]'::jsonb)
                                    FROM vendite.fatture_indirizzi x WHERE x.fattura_id = p_fattura_id),
               'atti',           (SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY x.id), '[]'::jsonb)
                                    FROM vendite.fatture_atti x WHERE x.fattura_id = p_fattura_id),
               'note',           (SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY x.id), '[]'::jsonb)
                                    FROM vendite.note_fatture x WHERE x.target_id = p_fattura_id),
               'rettifiche',     (SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY x.id), '[]'::jsonb)
                                    FROM vendite.fatture_rettifiche x WHERE x.fattura_id = p_fattura_id),
               'fondi',          (SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY x.id), '[]'::jsonb)
                                    FROM vendite.fatture_fondi_fattura x WHERE x.fattura_id = p_fattura_id)),
           (SELECT COALESCE(jsonb_agg(to_jsonb(m) ORDER BY m.id), '[]'::jsonb)
              FROM anagrafiche.soggetti_titoli_iva_movimenti m
             WHERE m.fattura_id = p_fattura_id)
    RETURNING c.id INTO v_corr_id;

    -- La riserva: le attivita' di commessa che stanno sulla fattura.
    INSERT INTO vendite.correzioni_fatture_attivita
           (correzione_id, commessa_attivita_id, gruppo_key)
    SELECT DISTINCT v_corr_id, ca.id,
           vendite.fn_gruppo_fatturabile_key_di_attivita(
               ca.sorgente_tipo_id, ca.segment_key, ca.commessa_id)
      FROM vendite.fatture_righe r
      JOIN vendite.attivita_fatturabili af ON af.fattura_riga_id = r.id
      JOIN vendite.commesse_attivita ca ON ca.id = af.commessa_attivita_id
     WHERE r.fattura_id = p_fattura_id;

    -- ══ 2. Il PDF resta, e si segna superato ═════════════════════
    -- Porta lo stesso numero della fattura corretta, col contenuto vecchio.
    INSERT INTO documenti.documenti_generati_eventi
           (documento_generato_id, evento_tipo, user_id, esito, detail)
    SELECT d.id, 'SUPERATO', v_utente, 'OK',
           jsonb_build_object('correzione_id', v_corr_id,
                              'fattura_id',    p_fattura_id,
                              'registro_id',   v_fattura.registro_id,
                              'anno',          v_fattura.anno,
                              'serie',         v_fattura.serie,
                              'numero',        v_fattura.numero)
      FROM documenti.documenti_generati d
      JOIN config.sorgenti s
        ON s.id = d.sorgente_tipo_id
       AND s.codice_interno = 'FATTURA'
     WHERE d.sorgente_id = p_fattura_id
       AND NOT documenti.fn_documento_generato_superato(d.id);

    -- ══ 3. Il tentativo SDI ancora da inviare ════════════════════
    -- Porta il contenuto vecchio, e non e' uscito. Prima gli eventi: la chiave
    -- non ha ON DELETE. Il tentativo scartato e' partito, e resta.
    DELETE FROM vendite.fatture_sdi_eventi e
     USING vendite.fatture_sdi t, config.stati_sdi s
     WHERE e.fattura_sdi_id = t.id
       AND s.id = t.stato_sdi_id
       AND s.codice_interno = 'DA_INVIARE'
       AND t.fattura_id = p_fattura_id;

    DELETE FROM vendite.fatture_sdi t
     USING config.stati_sdi s
     WHERE s.id = t.stato_sdi_id
       AND s.codice_interno = 'DA_INVIARE'
       AND t.fattura_id = p_fattura_id;

    -- ══ 4. Il plafond, dalla porta ═══════════════════════════════
    -- Uno per volta e dal piu' negativo: l'accumulatore del titolo rifiuta una
    -- somma negativa a ogni riga.
    PERFORM set_config('zeroerp.correzione_fattura', 'on', true);

    FOR v_id IN
        SELECT m.id
          FROM anagrafiche.soggetti_titoli_iva_movimenti m
         WHERE m.fattura_id = p_fattura_id
         ORDER BY m.imponibile, m.id
    LOOP
        DELETE FROM anagrafiche.soggetti_titoli_iva_movimenti m
         WHERE m.id = v_id;
    END LOOP;

    PERFORM set_config('zeroerp.correzione_fattura', '', true);

    -- ══ 5. In bozza, col suo numero, e vuota ═════════════════════
    -- Prima lo stato: un fondo non si resetta su una fattura congelata.
    PERFORM script.fn_doc_scrivi_stato(
        'vendite.fatture'::regclass, p_fattura_id,
        script.fn_doc_stato_iniziale_id('vendite.fatture'::regclass));

    PERFORM 1
       FROM vendite.fn_svuota_fatture_by_ids(
                ARRAY[p_fattura_id]::bigint[], ARRAY[]::uuid[], 'CORREZIONE');

    UPDATE vendite.fatturazione_lotti_fatture lf
       SET stato_doc_fiscale_id = f.stato_doc_fiscale_id
      FROM vendite.fatture f
     WHERE f.id = lf.fattura_id
       AND lf.fattura_id = p_fattura_id;

    RETURN v_corr_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_apri_correzione_fattura(p_fattura_id bigint, p_motivo text)
IS 'Verbo SECURITY DEFINER: apre la correzione di una fattura numerata, che tiene numero, data, registro e lotto. In prima riga il permesso correggi_fattura_numerata, poi il perimetro (fuori: E_FATTURA_NON_TROVATA). Il motivo e'' obbligatorio (E_CORREZIONE_MOTIVO_OBBLIGATORIO). I rifiuti sono quelli di script.fn_check_fattura_correggibile, riletti a righe bloccate e dentro la fila della sequenza (vendite.fn_blocca_sequenza_progressivo), presa per ogni serie del registro in cui il cliente ha una fattura, cosi'' una successiva che si sta numerando si vede: si solleva il primo. Poi, in una transazione sola: copia il contenuto e i movimenti di plafond in vendite.correzioni_fatture; riserva le attivita'' di commessa della fattura (vendite.correzioni_fatture_attivita); segna SUPERATO il PDF; cancella il tentativo SDI ancora da inviare, non quelli partiti; cancella i movimenti di plafond; porta la fattura in bozza e la svuota (vendite.fn_svuota_fatture_by_ids, regola CORREZIONE), tenendo le note di testata. Le attivita'' tornano correggibili, e nessun altro lotto le prende. Si chiude con vendite.fn_correzione_riprendi_attivita, la rigenerazione e vendite.fn_chiudi_correzione_fattura. Ritorna l''id della correzione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
