{% include-markdown "it/dbzero/script/manual/fn_check_documento_riga_scambiabile.md" %}
# ⚙️ Funzione `fn_check_documento_riga_scambiabile`

```sql
CREATE FUNCTION fn_check_documento_riga_scambiabile(p_documento character varying, p_testata_id bigint, p_riga_nr integer, p_sezione smallint, p_direzione text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_documento_riga_scambiabile(p_documento character varying, p_testata_id bigint, p_riga_nr integer, p_sezione smallint, p_direzione text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_vicina bigint;  -- nudo: l'id di una riga di quattro tabelle diverse
BEGIN
    -- =========================================================
    -- Scopo:
    --   La riga si scambia con la vicina nel verso chiesto?
    --   Funzione PURA (fn_check_*): [] se si', il motivo se no.
    --   La vicina la dice script.fn_documento_riga_vicina, che
    --   valida anche la chiamata (direzione SU o GIU).
    -- Consumatori: vendite.fn_documento_riga_scambia (solleva il
    --   primo motivo) e le colonne sale_blocco_* / scende_blocco_*
    --   di vw_preventivi_righe_dettaglio, vw_ordini_righe_dettaglio,
    --   vw_ddt_righe_dettaglio, vw_resi_righe_dettaglio.
    -- =========================================================
    v_vicina := script.fn_documento_riga_vicina(p_documento, p_testata_id, p_riga_nr,
                                                p_sezione, p_direzione);

    -- 1. SU: la riga e' la prima della sua sezione.
    IF v_vicina IS NULL AND p_direzione = 'SU' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_SPOSTAMENTO_AL_BORDO',
            'reason',     'GIA_IN_CIMA',
            'reason_key', 'vendite.righe.sposta_reason.gia_in_cima',
            'dettaglio',  jsonb_build_object('documento', p_documento,
                                             'testata_id', p_testata_id,
                                             'riga_nr', p_riga_nr,
                                             'sezione', p_sezione,
                                             'direzione', p_direzione),
            'valori',     jsonb_build_array(p_riga_nr::text)));
    END IF;

    -- 2. GIU: la riga e' l'ultima della sua sezione.
    IF v_vicina IS NULL AND p_direzione = 'GIU' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_SPOSTAMENTO_AL_BORDO',
            'reason',     'GIA_IN_FONDO',
            'reason_key', 'vendite.righe.sposta_reason.gia_in_fondo',
            'dettaglio',  jsonb_build_object('documento', p_documento,
                                             'testata_id', p_testata_id,
                                             'riga_nr', p_riga_nr,
                                             'sezione', p_sezione,
                                             'direzione', p_direzione),
            'valori',     jsonb_build_array(p_riga_nr::text)));
    END IF;

    RETURN jsonb_build_array();
END
$function$

COMMENT ON FUNCTION script.fn_check_documento_riga_scambiabile(p_documento character varying, p_testata_id bigint, p_riga_nr integer, p_sezione smallint, p_direzione text)
IS 'Check dell''azione di riga «sposta su / sposta giu''»: la riga di preventivo, ordine, DDT o reso si scambia con la vicina nel verso chiesto? Funzione pura. Riceve il documento (PREVENTIVO, ORDINE_VENDITA, DDT_VENDITA, RESO_VENDITA), la testata, il riga_nr e la sezione della riga (script.fn_riga_sezione_documento) e la direzione (SU, GIU). []: si scambia. Altrimenti un motivo: GIA_IN_CIMA (SU) o GIA_IN_FONDO (GIU), codice E_RIGA_SPOSTAMENTO_AL_BORDO, quando script.fn_documento_riga_vicina non trova una vicina nella stessa sezione; reason_key vendite.righe.sposta_reason.gia_in_cima e vendite.righe.sposta_reason.gia_in_fondo; valori il numero di riga; dettaglio documento, testata_id, riga_nr, sezione, direzione. Il «solo in bozza» non e'' un suo motivo: lo dice il lucchetto delle righe che lo scambio attraversa. Una direzione fuori dominio e'' una chiamata non valida (E_DBOPS_CHIAMATA_NON_VALIDA). SECURITY INVOKER. Consumatori: il verbo vendite.fn_documento_riga_scambia e le colonne sale_blocco_reason, sale_blocco_reason_key, scende_blocco_reason, scende_blocco_reason_key delle viste vendite.vw_preventivi_righe_dettaglio, vw_ordini_righe_dettaglio, vw_ddt_righe_dettaglio, vw_resi_righe_dettaglio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
