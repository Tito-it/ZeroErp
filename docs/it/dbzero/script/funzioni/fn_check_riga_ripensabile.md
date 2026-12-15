{% include-markdown "it/dbzero/script/manual/fn_check_riga_ripensabile.md" %}
# ⚙️ Funzione `fn_check_riga_ripensabile`

```sql
CREATE FUNCTION fn_check_riga_ripensabile(p_contabile_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_riga_ripensabile(p_contabile_riga_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: si puo' ripensare questa riga? '[]' se si', altrimenti il
--   motivo. La chiamano pagamenti.fn_ripensa_righe (che ne solleva il
--   motivo), la superficie vw_vendite_contabili_righe_azioni e
--   l'elenco vw_incassi_da_risolvere.
-- ⭐ Si ripensa una riga che ha avuto il suo esito alla registrazione:
--    uno stato con movimento (POSTATA, DA_ATTRIBUIRE), o lo scarto
--    (stato lavorato, senza movimento e senza esito alla
--    registrazione: la SCARTATA) ancora aperto. Lo dice il catalogo,
--    non il nome dello stato.
DECLARE
    v_chi          text := 'script.fn_check_riga_ripensabile';  -- un nome: nessuna colonna
    v_attivo       pagamenti.vendite_contabili_righe.attivo%TYPE;
    v_ruolo        pagamenti.vendite_contabili_righe.ruolo_ripensamento%TYPE;
    v_esito        pagamenti.vendite_contabili_righe.esito_scarto%TYPE;
    v_registrata   pagamenti.vendite_contabili_stati.is_registrata%TYPE;
    v_ha_movimento pagamenti.vendite_contabili_righe_stati.ha_movimento%TYPE;
    v_lavorata     pagamenti.vendite_contabili_righe_stati.lavorata%TYPE;
    v_alla_reg     pagamenti.vendite_contabili_righe_stati.codice_interno_alla_registrazione%TYPE;
    v_stato_riga   pagamenti.vendite_contabili_righe_stati.codice_interno%TYPE;
BEGIN
    IF p_contabile_riga_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('contabile_riga_id', p_contabile_riga_id),
            NULL::uuid,
            v_chi,
            'riga mancante');
    END IF;

    SELECT cr.attivo, cr.ruolo_ripensamento, cr.esito_scarto, cs.is_registrata,
           st.ha_movimento, st.lavorata, st.codice_interno_alla_registrazione,
           st.codice_interno
      INTO v_attivo, v_ruolo, v_esito, v_registrata,
           v_ha_movimento, v_lavorata, v_alla_reg, v_stato_riga
      FROM pagamenti.vendite_contabili_righe cr
      JOIN pagamenti.vendite_contabili c          ON c.id  = cr.contabile_id
      JOIN pagamenti.vendite_contabili_stati cs   ON cs.id = c.stato_id
      JOIN pagamenti.vendite_contabili_righe_stati st ON st.id = cr.stato_id
     WHERE cr.id = p_contabile_riga_id;

    IF NOT FOUND THEN
        RETURN '[]'::jsonb;   -- riga inesistente o invisibile: decide il chiamante
    END IF;

    -- La distinta e' registrata: prima, la riga si lavora li'.
    IF v_registrata IS NOT TRUE THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_NON_RIPENSABILE',
            'reason',     'DISTINTA_NON_REGISTRATA',
            'reason_key', 'pagamenti.righe.ripensa_reason.distinta_non_registrata',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'la distinta non e'' registrata, e la riga si lavora li''')));
    END IF;

    -- La riga e' attiva.
    IF v_attivo IS NOT TRUE THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_NON_RIPENSABILE',
            'reason',     'NON_ATTIVA',
            'reason_key', 'pagamenti.righe.ripensa_reason.non_attiva',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'la riga e'' stata eliminata')));
    END IF;

    -- Uno storno toglie il movimento di un'altra riga: non si ripensa
    -- (il valore e' del CHECK di ruolo_ripensamento).
    IF v_ruolo = 'STORNO' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_NON_RIPENSABILE',
            'reason',     'STORNO',
            'reason_key', 'pagamenti.righe.ripensa_reason.storno',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'e'' lo storno di un altro ripensamento')));
    END IF;

    -- Una riga si ripensa una volta: dopo, si ripensano le sue
    -- destinazioni.
    PERFORM 1
       FROM pagamenti.vendite_contabili_righe x
      WHERE x.ripensa_riga_id = p_contabile_riga_id;
    IF FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_NON_RIPENSABILE',
            'reason',     'GIA_RIPENSATA',
            'reason_key', 'pagamenti.righe.ripensa_reason.gia_ripensata',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'e'' gia'' stata ripensata')));
    END IF;

    -- Uno stato con movimento: si ripensa.
    IF v_ha_movimento IS TRUE THEN
        RETURN '[]'::jsonb;
    END IF;

    -- Lo scarto gia' chiuso (restituito o spiegato) non si ripensa.
    IF v_lavorata IS TRUE AND v_ha_movimento IS FALSE AND v_alla_reg IS NULL
       AND v_esito IS NOT NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_NON_RIPENSABILE',
            'reason',     'SCARTO_CHIUSO',
            'reason_key', 'pagamenti.righe.ripensa_reason.scarto_chiuso',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga,
                                             'esito_scarto', v_esito),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'lo scarto e'' gia'' stato chiuso')));
    END IF;

    -- Lo scarto aperto: si ripensa.
    IF v_lavorata IS TRUE AND v_ha_movimento IS FALSE AND v_alla_reg IS NULL THEN
        RETURN '[]'::jsonb;
    END IF;

    -- Ogni altro stato non ha un esito da ripensare.
    RETURN jsonb_build_array(jsonb_build_object(
        'codice',     'E_RIGA_CONTABILE_NON_RIPENSABILE',
        'reason',     'STATO',
        'reason_key', 'pagamenti.righe.ripensa_reason.stato',
        'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                         'stato_riga', v_stato_riga),
        'valori',     jsonb_build_array(p_contabile_riga_id::text,
                          'nel suo stato non ha un esito da ripensare')));
END;
$function$

COMMENT ON FUNCTION script.fn_check_riga_ripensabile(p_contabile_riga_id bigint)
IS 'Si puo'' ripensare questa riga contabile? Ritorna ''[]'' se si'', altrimenti un motivo {codice E_RIGA_CONTABILE_NON_RIPENSABILE, reason, reason_key pagamenti.righe.ripensa_reason.*, dettaglio, valori: l''id della riga e la frase del motivo}. Si ripensa una riga attiva di una distinta registrata (is_registrata), che non sia uno storno, non gia'' ripensata, in uno stato con movimento (ha_movimento: POSTATA, DA_ATTRIBUIRE) o scartata con lo scarto ancora aperto (stato lavorato, senza movimento e senza esito alla registrazione, esito_scarto vuoto). I motivi, in quest''ordine: DISTINTA_NON_REGISTRATA, NON_ATTIVA, STORNO, GIA_RIPENSATA, SCARTO_CHIUSO, STATO. Una riga inesistente o invisibile risponde ''[]'': decide il chiamante. La chiamano pagamenti.fn_ripensa_righe, che ne solleva il primo motivo, la superficie pagamenti.vw_vendite_contabili_righe_azioni (azione RIPENSA_RIGA_CONTABILE del registro config.azioni_riga) e l''elenco pagamenti.vw_incassi_da_risolvere. INVOKER, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
