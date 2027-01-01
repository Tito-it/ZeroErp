# ⚙️ Funzione `fn_check_fattura_dichiarabile_inviata`

```sql
CREATE FUNCTION fn_check_fattura_dichiarabile_inviata(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_fattura_dichiarabile_inviata(p_fattura_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: dire che cosa FERMA la dichiarazione «questa fattura e' inviata».
--   Funzione PURA: nessuna scrittura. Ritorna [] se si puo' dichiarare,
--   altrimenti il motivo, {codice, reason, reason_key, dettaglio, valori}.
--   I motivi si escludono: ne esce uno.
DECLARE
    c_chi CONSTANT text := 'script.fn_check_fattura_dichiarabile_inviata';
    v_numero    vendite.fatture.numero%TYPE;
    v_sdi       config.stati_sdi.codice_interno%TYPE;
    v_sdi_descr config.stati_sdi.descrizione%TYPE;
BEGIN
    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', c_chi,
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_fattura_id', p_fattura_id),
            NULL::uuid,
            c_chi,
            'p_fattura_id (obbligatorio, maggiore di zero)');
    END IF;

    SELECT f.numero
      INTO v_numero
      FROM vendite.fatture f
     WHERE f.id = p_fattura_id;

    -- MOTIVO 1 — una fattura che non si legge: di lei non si dice altro.
    IF NOT FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_FATTURA_NON_TROVATA',
            'reason',     'FATTURA_NON_TROVATA',
            'reason_key', 'vendite.fatture.dichiara_inviata_reason.fattura_non_trovata',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id),
            'valori',     jsonb_build_array(p_fattura_id::text)));
    END IF;

    -- MOTIVO 2 — senza numero non c'e' un documento da dichiarare uscito.
    IF v_numero IS NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_DICHIARA_INVIATA_SENZA_NUMERO',
            'reason',     'FATTURA_SENZA_NUMERO',
            'reason_key', 'vendite.fatture.dichiara_inviata_reason.fattura_senza_numero',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id),
            'valori',     jsonb_build_array()));
    END IF;

    -- MOTIVO 3 — in correzione la fattura e' vuota: non esce.
    IF EXISTS (SELECT 1
                 FROM vendite.correzioni_fatture c
                WHERE c.fattura_id = p_fattura_id
                  AND c.chiusa_il IS NULL) THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_DICHIARA_INVIATA_IN_CORREZIONE',
            'reason',     'FATTURA_IN_CORREZIONE',
            'reason_key', 'vendite.fatture.dichiara_inviata_reason.fattura_in_correzione',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id),
            'valori',     jsonb_build_array(v_numero::text)));
    END IF;

    -- MOTIVO 4 — l'ultimo tentativo di invio.
    -- ⛔ Per esclusione: si dichiara solo la fattura senza tentativi, o
    --   col tentativo ancora «da inviare». Uno stato aggiunto al
    --   vocabolario ferma finche' qualcuno non lo guarda.
    SELECT COALESCE(s.codice_interno, '?'), COALESCE(s.descrizione, '?')
      INTO v_sdi, v_sdi_descr
      FROM vendite.fatture_sdi t
      LEFT JOIN config.stati_sdi s ON s.id = t.stato_sdi_id
     WHERE t.fattura_id = p_fattura_id
     ORDER BY t.tentativo_num DESC
     LIMIT 1;

    IF FOUND AND v_sdi <> 'DA_INVIARE' THEN
        IF vendite.fn_fattura_inviata_sdi(p_fattura_id) THEN
            RETURN jsonb_build_array(jsonb_build_object(
                'codice',     'E_DICHIARA_INVIATA_GIA_INVIATA',
                'reason',     'FATTURA_GIA_INVIATA',
                'reason_key', 'vendite.fatture.dichiara_inviata_reason.fattura_gia_inviata',
                'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id, 'stato_sdi', v_sdi),
                'valori',     jsonb_build_array(v_numero::text)));
        ELSIF v_sdi = 'SCARTATA' THEN
            RETURN jsonb_build_array(jsonb_build_object(
                'codice',     'E_DICHIARA_INVIATA_SCARTATA',
                'reason',     'FATTURA_SCARTATA',
                'reason_key', 'vendite.fatture.dichiara_inviata_reason.fattura_scartata',
                'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id, 'stato_sdi', v_sdi),
                'valori',     jsonb_build_array(v_numero::text)));
        ELSE
            RETURN jsonb_build_array(jsonb_build_object(
                'codice',     'E_DICHIARA_INVIATA_INVIO_IN_CORSO',
                'reason',     'INVIO_IN_CORSO',
                'reason_key', 'vendite.fatture.dichiara_inviata_reason.invio_in_corso',
                'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id, 'stato_sdi', v_sdi),
                'valori',     jsonb_build_array(v_numero::text, v_sdi_descr)));
        END IF;
    END IF;

    RETURN jsonb_build_array();
END
$function$

COMMENT ON FUNCTION script.fn_check_fattura_dichiarabile_inviata(p_fattura_id bigint)
IS 'Che cosa ferma la dichiarazione «questa fattura e'' inviata» (vendite.fn_dichiara_fatture_inviate): [] se si puo'' dichiarare, altrimenti un array con un motivo {codice, reason, reason_key, dettaglio, valori}. I motivi si escludono, in quest''ordine. FATTURA_NON_TROVATA (E_FATTURA_NON_TROVATA): la fattura non esiste o chi chiede non la legge; valore, l''id. FATTURA_SENZA_NUMERO (E_DICHIARA_INVIATA_SENZA_NUMERO): senza numero non e'' un documento uscito. FATTURA_IN_CORREZIONE (E_DICHIARA_INVIATA_IN_CORREZIONE): ha una correzione aperta (vendite.correzioni_fatture); valore, il numero. Poi l''ultimo tentativo di invio (vendite.fatture_sdi), per esclusione: passa la fattura senza tentativi o col tentativo da inviare. FATTURA_GIA_INVIATA (E_DICHIARA_INVIATA_GIA_INVIATA): e'' gia'' inviata o consegnata (vendite.fn_fattura_inviata_sdi); valore, il numero. FATTURA_SCARTATA (E_DICHIARA_INVIATA_SCARTATA): l''ultimo invio e'' stato scartato, e la fattura si corregge prima; valore, il numero. INVIO_IN_CORSO (E_DICHIARA_INVIATA_INVIO_IN_CORSO): ogni altro stato, a partire da «in invio»; valori, il numero e la descrizione dello stato. Fattura nulla o non positiva: E_VENDITE_CHIAMATA_NON_VALIDA. La leggono il verbo, che solleva il motivo, e chi propone il gesto a video. Funzione pura, STABLE, SECURITY INVOKER: legge sotto la RLS di chi chiama, e dentro il verbo legge da proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
