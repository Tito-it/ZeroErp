{% include-markdown "it/dbzero/script/manual/fn_documento_riga_vicina.md" %}
# ⚙️ Funzione `fn_documento_riga_vicina`

```sql
CREATE FUNCTION fn_documento_riga_vicina(p_documento character varying, p_testata_id bigint, p_riga_nr integer, p_sezione smallint, p_direzione text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_documento_riga_vicina(p_documento character varying, p_testata_id bigint, p_riga_nr integer, p_sezione smallint, p_direzione text)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_chi CONSTANT dbops.error_log.function_name%TYPE := 'script.fn_documento_riga_vicina';
    v_id  bigint;  -- nudo: come il risultato
BEGIN
    -- =========================================================
    -- Scopo:
    --   La riga vicina di una riga di documento, nell'ordine in
    --   cui il documento si mostra: stessa sezione, riga_nr
    --   precedente (SU) o successivo (GIU). NULL: nessuna, la
    --   riga e' al bordo della sua sezione.
    -- Consumatori: script.fn_check_documento_riga_scambiabile
    --   (la capability) e vendite.fn_documento_riga_scambia (il
    --   verbo).
    -- =========================================================
    IF p_testata_id IS NULL OR p_testata_id <= 0
       OR p_riga_nr IS NULL OR p_sezione IS NULL
       OR p_direzione IS NULL OR p_direzione NOT IN ('SU', 'GIU') THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_DBOPS_CHIAMATA_NON_VALIDA',
            jsonb_build_object('documento', p_documento, 'testata_id', p_testata_id,
                               'riga_nr', p_riga_nr, 'sezione', p_sezione,
                               'direzione', p_direzione),
            NULL::uuid,
            v_chi, 'testata (> 0), riga_nr e sezione obbligatori, direzione SU o GIU');
    END IF;

    -- Per ogni documento due ricerche, una per verso: quella
    -- dell'altro verso si spegne sul parametro, e quella che
    -- resta scende l'indice (testata, riga_nr) fino alla prima
    -- riga della stessa sezione.
    IF p_documento = 'PREVENTIVO' THEN
        SELECT x.id INTO v_id
          FROM ((SELECT r.id FROM vendite.preventivi_righe r
                  WHERE p_direzione = 'SU' AND r.preventivo_id = p_testata_id
                    AND r.riga_nr < p_riga_nr
                    AND script.fn_riga_sezione_documento(r.articolo_id) = p_sezione
                  ORDER BY r.riga_nr DESC LIMIT 1)
                UNION ALL
                (SELECT r.id FROM vendite.preventivi_righe r
                  WHERE p_direzione = 'GIU' AND r.preventivo_id = p_testata_id
                    AND r.riga_nr > p_riga_nr
                    AND script.fn_riga_sezione_documento(r.articolo_id) = p_sezione
                  ORDER BY r.riga_nr LIMIT 1)) x;

    ELSIF p_documento = 'ORDINE_VENDITA' THEN
        SELECT x.id INTO v_id
          FROM ((SELECT r.id FROM vendite.ordini_righe r
                  WHERE p_direzione = 'SU' AND r.ordine_id = p_testata_id
                    AND r.riga_nr < p_riga_nr
                    AND script.fn_riga_sezione_documento(r.articolo_id) = p_sezione
                  ORDER BY r.riga_nr DESC LIMIT 1)
                UNION ALL
                (SELECT r.id FROM vendite.ordini_righe r
                  WHERE p_direzione = 'GIU' AND r.ordine_id = p_testata_id
                    AND r.riga_nr > p_riga_nr
                    AND script.fn_riga_sezione_documento(r.articolo_id) = p_sezione
                  ORDER BY r.riga_nr LIMIT 1)) x;

    ELSIF p_documento = 'DDT_VENDITA' THEN
        SELECT x.id INTO v_id
          FROM ((SELECT r.id FROM vendite.ddt_righe r
                  WHERE p_direzione = 'SU' AND r.ddt_id = p_testata_id
                    AND r.riga_nr < p_riga_nr
                    AND script.fn_riga_sezione_documento(r.articolo_id) = p_sezione
                  ORDER BY r.riga_nr DESC LIMIT 1)
                UNION ALL
                (SELECT r.id FROM vendite.ddt_righe r
                  WHERE p_direzione = 'GIU' AND r.ddt_id = p_testata_id
                    AND r.riga_nr > p_riga_nr
                    AND script.fn_riga_sezione_documento(r.articolo_id) = p_sezione
                  ORDER BY r.riga_nr LIMIT 1)) x;

    ELSIF p_documento = 'RESO_VENDITA' THEN
        SELECT x.id INTO v_id
          FROM ((SELECT r.id FROM vendite.resi_righe r
                  WHERE p_direzione = 'SU' AND r.reso_id = p_testata_id
                    AND r.riga_nr < p_riga_nr
                    AND script.fn_riga_sezione_documento(r.articolo_id) = p_sezione
                  ORDER BY r.riga_nr DESC LIMIT 1)
                UNION ALL
                (SELECT r.id FROM vendite.resi_righe r
                  WHERE p_direzione = 'GIU' AND r.reso_id = p_testata_id
                    AND r.riga_nr > p_riga_nr
                    AND script.fn_riga_sezione_documento(r.articolo_id) = p_sezione
                  ORDER BY r.riga_nr LIMIT 1)) x;

    ELSE
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_DOC_TIPO_NON_GESTITO',
            jsonb_build_object('documento', p_documento, 'testata_id', p_testata_id),
            NULL::uuid,
            COALESCE(p_documento, '<null>'));
    END IF;

    RETURN v_id;
END
$function$

COMMENT ON FUNCTION script.fn_documento_riga_vicina(p_documento character varying, p_testata_id bigint, p_riga_nr integer, p_sezione smallint, p_direzione text)
IS 'Building block: la riga vicina di una riga di documento nell''ordine in cui il documento si mostra e si stampa (sezione, poi posizione). Riceve il documento (PREVENTIVO, ORDINE_VENDITA, DDT_VENDITA, RESO_VENDITA), la testata, il riga_nr e la sezione della riga (script.fn_riga_sezione_documento) e la direzione: SU restituisce l''id della riga della stessa sezione col riga_nr piu'' alto sotto quello dato, GIU col piu'' basso sopra. NULL: nessuna vicina, la riga e'' al bordo della sua sezione. Conta tutte le righe del documento, attive o no; i buchi nella numerazione non contano. Elenco chiuso di tabelle, nessun SQL dinamico; SECURITY INVOKER, legge le righe con la RLS di chi chiede. Solleva E_DOC_TIPO_NON_GESTITO per un documento fuori elenco ed E_DBOPS_CHIAMATA_NON_VALIDA per testata, posizione, sezione o direzione mancanti o fuori dominio. Consumatori: script.fn_check_documento_riga_scambiabile e vendite.fn_documento_riga_scambia.';
```

</div>

---
{% include-markdown "signature-core.md" %}
