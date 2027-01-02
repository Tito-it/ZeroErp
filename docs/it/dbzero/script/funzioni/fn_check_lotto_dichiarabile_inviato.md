# ⚙️ Funzione `fn_check_lotto_dichiarabile_inviato`

```sql
CREATE FUNCTION fn_check_lotto_dichiarabile_inviato(p_lotto_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_lotto_dichiarabile_inviato(p_lotto_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: dire che cosa FERMA «dichiara inviate» sul lotto.
--   Funzione PURA: nessuna scrittura. Ritorna [] se il gesto si puo'
--   fare, altrimenti il motivo, {codice, reason, reason_key,
--   dettaglio, valori}. I motivi si escludono: ne esce uno.
-- Regola: il lotto dichiara le fatture ancora dichiarabili e salta
--   quelle gia' inviate. Lo ferma ogni altro motivo di una sua
--   fattura, e lo ferma il non avere niente da dichiarare.
-- ⛔ Il giudizio su una fattura non si riscrive qui: lo da'
--   script.fn_check_fattura_dichiarabile_inviata.
DECLARE
    c_chi CONSTANT text := 'script.fn_check_lotto_dichiarabile_inviato';
    -- nudo: e' un elemento del jsonb reso dalla check della fattura
    v_motivo jsonb;
BEGIN
    IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', c_chi,
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_lotto_id', p_lotto_id),
            NULL::uuid,
            c_chi,
            'p_lotto_id (obbligatorio, maggiore di zero)');
    END IF;

    -- Il lotto che non si legge non e' un motivo: e' un chiamante
    -- che ha sbagliato lotto, come per le check sorelle del lotto.
    IF NOT EXISTS (SELECT 1
                     FROM vendite.fatturazione_lotti l
                    WHERE l.id = p_lotto_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'script', c_chi,
            'E_LOTTO_NON_TROVATO',
            jsonb_build_object('lotto_id', p_lotto_id),
            NULL::uuid,
            p_lotto_id::text);
    END IF;

    -- MOTIVO 1 — una fattura del lotto e' ferma per un motivo che non
    --   e' «gia' inviata». Esce il motivo della fattura com'e', con la
    --   sua frase: la prima in ordine di id.
    SELECT m.motivo
      INTO v_motivo
      FROM vendite.fatturazione_lotti_fatture lf
     CROSS JOIN LATERAL jsonb_array_elements(
               script.fn_check_fattura_dichiarabile_inviata(lf.fattura_id)) AS m(motivo)
     WHERE lf.lotto_id = p_lotto_id
       AND (m.motivo ->> 'reason') IS DISTINCT FROM 'FATTURA_GIA_INVIATA'
     ORDER BY lf.fattura_id
     LIMIT 1;

    IF FOUND THEN
        RETURN jsonb_build_array(v_motivo);
    END IF;

    -- MOTIVO 2 — non resta niente da dichiarare: il lotto non ha
    --   fatture, o sono gia' tutte inviate.
    PERFORM 1
       FROM vendite.fatturazione_lotti_fatture lf
      WHERE lf.lotto_id = p_lotto_id
        AND jsonb_array_length(
                script.fn_check_fattura_dichiarabile_inviata(lf.fattura_id)) = 0
      LIMIT 1;

    IF NOT FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO',
            'reason',     'NIENTE_DA_DICHIARARE',
            'reason_key', 'vendite.lotti.azione_reason.niente_da_dichiarare_inviato',
            'dettaglio',  jsonb_build_object('lotto_id', p_lotto_id),
            'valori',     jsonb_build_array()));
    END IF;

    RETURN jsonb_build_array();
END
$function$

COMMENT ON FUNCTION script.fn_check_lotto_dichiarabile_inviato(p_lotto_id bigint)
IS 'Che cosa ferma «dichiara inviate» sul lotto di fatturazione (vendite.fn_dichiara_lotto_inviato): [] se il gesto si puo'' fare, altrimenti un array con un motivo {codice, reason, reason_key, dettaglio, valori}. Il lotto dichiara le fatture che si possono ancora dichiarare e salta quelle gia'' inviate. I motivi si escludono, in quest''ordine. Primo: una fattura del lotto (vendite.fatturazione_lotti_fatture) e'' ferma per un motivo diverso da FATTURA_GIA_INVIATA; esce il motivo di quella fattura com''e'', reso da script.fn_check_fattura_dichiarabile_inviata (senza numero, in correzione, scartata, invio in corso, non trovata), la prima in ordine di id. Secondo, NIENTE_DA_DICHIARARE (E_LOTTO_NIENTE_DA_DICHIARARE_INVIATO): nessuna fattura del lotto si puo'' dichiarare, perche'' il lotto non ne ha o sono gia'' tutte inviate; senza valori. Il giudizio su una fattura sta nella sola check della fattura, chiamata una volta per fattura e per motivo: il costo cresce con le fatture del lotto. Lotto nullo o non positivo: E_VENDITE_CHIAMATA_NON_VALIDA; lotto che non si legge: E_LOTTO_NON_TROVATO. La leggono il verbo, che solleva il motivo, e script.fn_available_actions_lotto, che spegne l''azione. Funzione pura, STABLE, SECURITY INVOKER: legge sotto la RLS di chi chiama, e dentro il verbo legge da proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
