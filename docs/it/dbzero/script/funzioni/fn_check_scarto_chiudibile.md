{% include-markdown "it/dbzero/script/manual/fn_check_scarto_chiudibile.md" %}
# ⚙️ Funzione `fn_check_scarto_chiudibile`

```sql
CREATE FUNCTION fn_check_scarto_chiudibile(p_contabile_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_scarto_chiudibile(p_contabile_riga_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: si puo' chiudere lo scarto di questa riga? '[]' se si',
--   altrimenti il motivo. La chiamano pagamenti.fn_chiudi_scartata
--   (che ne solleva il motivo), il guard
--   pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo, la
--   superficie vw_vendite_contabili_righe_azioni e l'elenco
--   vw_incassi_da_risolvere.
-- ⭐ Lo scarto si riconosce dal catalogo: stato lavorato, senza
--    movimento e senza esito alla registrazione (la SCARTATA).
DECLARE
    v_chi          text := 'script.fn_check_scarto_chiudibile';  -- un nome: nessuna colonna
    v_attivo       pagamenti.vendite_contabili_righe.attivo%TYPE;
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

    SELECT cr.attivo, cr.esito_scarto, cs.is_registrata,
           st.ha_movimento, st.lavorata, st.codice_interno_alla_registrazione,
           st.codice_interno
      INTO v_attivo, v_esito, v_registrata,
           v_ha_movimento, v_lavorata, v_alla_reg, v_stato_riga
      FROM pagamenti.vendite_contabili_righe cr
      JOIN pagamenti.vendite_contabili c          ON c.id  = cr.contabile_id
      JOIN pagamenti.vendite_contabili_stati cs   ON cs.id = c.stato_id
      JOIN pagamenti.vendite_contabili_righe_stati st ON st.id = cr.stato_id
     WHERE cr.id = p_contabile_riga_id;

    IF NOT FOUND THEN
        RETURN '[]'::jsonb;   -- riga inesistente o invisibile: decide il chiamante
    END IF;

    -- La distinta e' registrata: prima, lo scarto si lavora li'.
    IF v_registrata IS NOT TRUE THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE',
            'reason',     'DISTINTA_NON_REGISTRATA',
            'reason_key', 'pagamenti.righe.chiudi_scarto_reason.distinta_non_registrata',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'la distinta non e'' registrata, e la riga si lavora li''')));
    END IF;

    -- La riga e' attiva.
    IF v_attivo IS NOT TRUE THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE',
            'reason',     'NON_ATTIVA',
            'reason_key', 'pagamenti.righe.chiudi_scarto_reason.non_attiva',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'la riga e'' stata eliminata')));
    END IF;

    -- La riga e' scartata.
    IF v_lavorata IS NOT TRUE OR v_ha_movimento IS NOT FALSE OR v_alla_reg IS NOT NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE',
            'reason',     'NON_SCARTATA',
            'reason_key', 'pagamenti.righe.chiudi_scarto_reason.non_scartata',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'la riga non e'' scartata')));
    END IF;

    -- Lo scarto si chiude una volta.
    IF v_esito IS NOT NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE',
            'reason',     'GIA_CHIUSA',
            'reason_key', 'pagamenti.righe.chiudi_scarto_reason.gia_chiusa',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga,
                                             'esito_scarto', v_esito),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'lo scarto e'' gia'' stato chiuso')));
    END IF;

    -- Una riga ripensata ha gia' avuto il suo seguito.
    PERFORM 1
       FROM pagamenti.vendite_contabili_righe x
      WHERE x.ripensa_riga_id = p_contabile_riga_id;
    IF FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE',
            'reason',     'RIPENSATA',
            'reason_key', 'pagamenti.righe.chiudi_scarto_reason.ripensata',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'stato_riga', v_stato_riga),
            'valori',     jsonb_build_array(p_contabile_riga_id::text,
                              'la riga e'' stata ripensata')));
    END IF;

    RETURN '[]'::jsonb;
END;
$function$

COMMENT ON FUNCTION script.fn_check_scarto_chiudibile(p_contabile_riga_id bigint)
IS 'Si puo'' chiudere lo scarto di questa riga contabile (dire che il denaro che non era nostro e'' stato restituito o spiegato)? Ritorna ''[]'' se si'', altrimenti un motivo {codice E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE, reason, reason_key pagamenti.righe.chiudi_scarto_reason.*, dettaglio, valori: l''id della riga e la frase del motivo}. Si chiude lo scarto di una riga attiva di una distinta registrata (is_registrata), scartata (stato lavorato, senza movimento e senza esito alla registrazione), senza esito e non ripensata. I motivi, in quest''ordine: DISTINTA_NON_REGISTRATA, NON_ATTIVA, NON_SCARTATA, GIA_CHIUSA, RIPENSATA. Una riga inesistente o invisibile risponde ''[]'': decide il chiamante. La chiamano pagamenti.fn_chiudi_scartata, che ne solleva il primo motivo, il guard pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo (l''esito si scrive solo dove lo scarto e'' chiudibile), la superficie pagamenti.vw_vendite_contabili_righe_azioni (azione CHIUDI_SCARTO_RIGA_CONTABILE del registro config.azioni_riga) e l''elenco pagamenti.vw_incassi_da_risolvere. INVOKER, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
