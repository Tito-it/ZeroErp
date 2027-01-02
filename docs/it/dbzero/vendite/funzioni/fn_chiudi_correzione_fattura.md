{% include-markdown "it/dbzero/vendite/manual/fn_chiudi_correzione_fattura.md" %}
# ⚙️ Funzione `fn_chiudi_correzione_fattura`

```sql
CREATE FUNCTION fn_chiudi_correzione_fattura(p_fattura_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_chiudi_correzione_fattura(p_fattura_id bigint)
 RETURNS TABLE(correzione_id bigint, stato_doc_fiscale_id bigint, fattura_sdi_id bigint)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: chiudere la correzione di una fattura rigenerata. Ordine: utente e
--   permesso, perimetro, lucchetti, correzione aperta, controlli, stato,
--   tentativo SDI, chiusura.
#variable_conflict use_column
DECLARE
    v_utente      config.user_override_azioni.auth_user_id%TYPE;
    v_fattura     vendite.fatture%ROWTYPE;
    v_corr        vendite.correzioni_fatture%ROWTYPE;
    v_stato       config.stati_doc_fiscale.codice_interno%TYPE;
    v_definitiva  config.stati_doc_fiscale.id%TYPE;
    v_lotto_stato vendite.fatturazione_lotti.stato_doc_fiscale_id%TYPE;
    v_lotto_cod   config.stati_doc_fiscale.codice_interno%TYPE;
    v_sdi_id      vendite.fatture_sdi.id%TYPE;
    -- le frasi e i valori di vendite.fn_fattura_incoerenze
    v_motivi      text[];
    v_dettaglio   jsonb;
    -- nudo: un conteggio
    v_n           integer;
BEGIN
    v_utente := script.fn_utente_di_sessione('vendite.fn_chiudi_correzione_fattura');

    -- Le GUC che dentro un verbo DEFINER aprirebbero una porta si spengono
    -- all'ingresso: l'app puo' averle accese prima della chiamata.
    PERFORM set_config('zeroerp.correzione_fattura', '', true);
    PERFORM set_config('zeroerp.recupero_numeri_fatture', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);

    PERFORM script.fn_guard_azione(v_utente, 'correggi_fattura_numerata');

    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_chiudi_correzione_fattura', 'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_fattura_id', p_fattura_id),
            NULL::uuid, 'vendite.fn_chiudi_correzione_fattura',
            'p_fattura_id (obbligatorio, maggiore di zero)');
    END IF;

    -- Il perimetro prima di tutto il resto: fuori, la fattura «non c'e'».
    IF NOT script.fn_scope_ef_via(v_utente, 'fattura', p_fattura_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_chiudi_correzione_fattura', 'E_FATTURA_NON_TROVATA',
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
            'vendite', 'fn_chiudi_correzione_fattura', 'E_CORREZIONE_NON_APERTA',
            jsonb_build_object(
                'fattura_id', p_fattura_id,
                'bersaglio',  jsonb_build_array(
                    jsonb_build_object('tipo', 'FATTURA', 'id', p_fattura_id::text))),
            NULL::uuid,
            COALESCE(v_fattura.numero::text, '-'));
    END IF;

    SELECT s.codice_interno
      INTO v_stato
      FROM config.stati_doc_fiscale s
     WHERE s.id = v_fattura.stato_doc_fiscale_id;

    SELECT l.stato_doc_fiscale_id, s.codice_interno
      INTO v_lotto_stato, v_lotto_cod
      FROM vendite.fatturazione_lotti l
      JOIN config.stati_doc_fiscale s ON s.id = l.stato_doc_fiscale_id
     WHERE l.id = v_corr.lotto_id;

    -- ══ 1. La fattura e' rigenerata? ═════════════════════════════
    -- ⚠️ Errore TECNICO: i passi prima li fa il backend, nella stessa
    --   transazione, e l'operatore non ha niente da correggere. La riserva
    --   contiene anche le attivita' nuove che «riprendi» ha preso: una lucchettata
    --   e senza riga resterebbe emessa e mai fatturata.
    SELECT count(*)
      INTO v_n
      FROM vendite.correzioni_fatture_attivita r
      JOIN vendite.attivita_fatturabili af ON af.commessa_attivita_id = r.commessa_attivita_id
      LEFT JOIN vendite.fatture_righe fr ON fr.id = af.fattura_riga_id
     WHERE r.correzione_id = v_corr.id
       AND af.lock_in_fatturazione IS TRUE
       AND fr.fattura_id IS DISTINCT FROM p_fattura_id;

    IF v_stato IS DISTINCT FROM 'EMESSA'
       OR v_lotto_cod IS NULL OR v_lotto_cod NOT IN ('DEFINITIVA', 'INVIATA')
       OR v_n > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_chiudi_correzione_fattura',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'fattura_id',            p_fattura_id,
                'correzione_id',         v_corr.id,
                'stato_fattura',         v_stato,
                'stato_lotto',           v_lotto_cod,
                'attivita_non_agganciate', v_n),
            NULL::uuid,
            'vendite.fn_chiudi_correzione_fattura',
            'una fattura rigenerata, in EMESSA, con tutte le attivita'' riprese sulle sue righe');
    END IF;

    PERFORM 1
       FROM vendite.fatture_righe r
      WHERE r.fattura_id = p_fattura_id
      LIMIT 1;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_chiudi_correzione_fattura', 'E_FATTURA_SENZA_RIGHE',
            jsonb_build_object(
                'fattura_id', p_fattura_id,
                'bersaglio',  jsonb_build_array(
                    jsonb_build_object('tipo', 'FATTURA', 'id', p_fattura_id::text))),
            NULL::uuid, p_fattura_id::text);
    END IF;

    -- ══ 2. Le condizioni della numerazione ═══════════════════════
    SELECT i.motivi, i.dettaglio
      INTO v_motivi, v_dettaglio
      FROM vendite.fn_fattura_incoerenze(p_fattura_id) AS i;

    IF cardinality(v_motivi) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_chiudi_correzione_fattura', 'E_CORREZIONE_DOCUMENTO_INCOERENTE',
            jsonb_build_object(
                'fattura_id', p_fattura_id,
                'motivi',     to_jsonb(v_motivi),
                'bersaglio',  jsonb_build_array(
                    jsonb_build_object('tipo', 'FATTURA', 'id', p_fattura_id::text))) || v_dettaglio,
            NULL::uuid,
            v_fattura.numero::text, array_to_string(v_motivi, '; '));
    END IF;

    -- Il legame fra documenti di una nota di credito, tolto dallo svuotamento.
    PERFORM vendite.fn_popola_fatture_rettifiche(p_fattura_id);

    -- ══ 3. La fattura raggiunge il suo lotto ═════════════════════
    SELECT s.id
      INTO v_definitiva
      FROM config.stati_doc_fiscale s
     WHERE s.codice_interno = 'DEFINITIVA';

    PERFORM script.fn_doc_scrivi_stato(
        'vendite.fatture'::regclass, p_fattura_id, v_definitiva);

    IF v_lotto_stato IS DISTINCT FROM v_definitiva THEN
        PERFORM script.fn_doc_scrivi_stato(
            'vendite.fatture'::regclass, p_fattura_id, v_lotto_stato);
    END IF;

    UPDATE vendite.fatturazione_lotti_fatture lf
       SET stato_doc_fiscale_id = v_lotto_stato
     WHERE lf.fattura_id = p_fattura_id;

    -- ══ 4. Il tentativo SDI nuovo, per questa fattura sola ═══════
    IF v_lotto_cod = 'INVIATA' THEN
        INSERT INTO vendite.fatture_sdi AS t (fattura_id, tentativo_num, stato_sdi_id)
        SELECT p_fattura_id,
               (COALESCE((SELECT max(x.tentativo_num)
                            FROM vendite.fatture_sdi x
                           WHERE x.fattura_id = p_fattura_id), 0) + 1)::smallint,
               s.id
          FROM config.stati_sdi s
         WHERE s.codice_interno = 'DA_INVIARE'
        RETURNING t.id INTO v_sdi_id;
    END IF;

    -- ══ 5. La correzione si chiude, e la riserva cade ════════════
    UPDATE vendite.correzioni_fatture c
       SET chiusa_il              = now(),
           chiusa_da_auth_user_id = v_utente
     WHERE c.id = v_corr.id;

    RETURN QUERY SELECT v_corr.id, v_lotto_stato, v_sdi_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_chiudi_correzione_fattura(p_fattura_id bigint)
IS 'Verbo SECURITY DEFINER: chiude la correzione di una fattura numerata, dopo la rigenerazione. Permesso correggi_fattura_numerata, perimetro sulla fattura, correzione aperta (E_CORREZIONE_NON_APERTA). La fattura deve essere rigenerata e in EMESSA, con le attivita'' riprese da vendite.fn_correzione_riprendi_attivita sulle sue righe: altrimenti E_VENDITE_CHIAMATA_NON_VALIDA. Senza righe: E_FATTURA_SENZA_RIGHE. Rilegge le condizioni della numerazione (vendite.fn_fattura_incoerenze): se il documento non torna, E_CORREZIONE_DOCUMENTO_INCOERENTE coi motivi. Poi rifa'' il legame documentale di una nota di credito, riporta la fattura allo stato del suo lotto (DEFINITIVA o INVIATA) col numero che aveva, e se il lotto e'' INVIATA apre un tentativo SDI nuovo per quella fattura sola. Un plafond che non basta non ferma: la parte scoperta e'' gia'' all''aliquota ordinaria. Ritorna la correzione, lo stato raggiunto e il tentativo SDI aperto (NULL se nessuno).';
```

</div>

---
{% include-markdown "signature-core.md" %}
