{% include-markdown "it/dbzero/script/manual/fn_check_ente_incasso_ritirabile.md" %}
# ⚙️ Funzione `fn_check_ente_incasso_ritirabile`

```sql
CREATE FUNCTION fn_check_ente_incasso_ritirabile(p_ente_incasso_id bigint, p_dal date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_ente_incasso_ritirabile(p_ente_incasso_id bigint, p_dal date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: i motivi per cui il canale non si ritira dalla data p_dal. Funzione
--   PURA: non scrive, non solleva (tranne il guard di parametro).
-- Consumatore: pagamenti.trgfn_enti_incasso_guard_ritiro, che solleva il primo.
-- Ritorna: [] se si ritira, altrimenti TUTTI i motivi, nell'ordine data >
--   distinte aperte: {codice, reason, reason_key, dettaglio, valori}.
DECLARE
    v_motivi   jsonb := '[]'::jsonb;
    v_codice   pagamenti.enti_incasso.codice%TYPE;
    v_contesto jsonb;
    v_ultima   pagamenti.vendite_contabili.data_contabile%TYPE;
    v_n        bigint;  -- un conteggio
    v_distinta pagamenti.vendite_contabili.codice%TYPE;
BEGIN
    IF num_nulls(p_ente_incasso_id, p_dal) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_ente_incasso_ritirabile',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_ente_incasso_id', p_ente_incasso_id, 'p_dal', p_dal),
            NULL::uuid,
            'script.fn_check_ente_incasso_ritirabile',
            'p_ente_incasso_id, p_dal (tutti e due obbligatori)');
    END IF;

    -- Il codice per la frase, non per decidere.
    SELECT e.codice INTO v_codice FROM pagamenti.enti_incasso e WHERE e.id = p_ente_incasso_id;
    v_codice   := COALESCE(v_codice, p_ente_incasso_id::text);
    v_contesto := jsonb_build_object('campo', 'obsoleto_dal', 'ente_incasso_id', p_ente_incasso_id);

    -- 1) La data: non futura, e non prima dell'ultima distinta.
    IF p_dal > script.fn_data_operativa() THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_ENTE_INCASSO_RITIRO_DATA_FUTURA',
            'reason',     'RITIRO_DATA_FUTURA',
            'reason_key', 'pagamenti.canali.ritiro.blocco.data_futura',
            'dettaglio',  v_contesto || jsonb_build_object('obsoleto_dal', p_dal),
            -- «Il canale %s non si puo' ritirare dal %s: ...»
            'valori',     jsonb_build_array(v_codice, to_char(p_dal, 'DD/MM/YYYY')));
    END IF;

    -- Un'annullata (finale, mai registrata) non ha mosso denaro; una distinta
    -- che corregge un incasso nasce anche su un canale ritirato: e' la stessa
    -- condizione del trigger a10_ente_incasso_non_ritirato delle distinte.
    SELECT max(c.data_contabile)
      INTO v_ultima
      FROM pagamenti.vendite_contabili c
      JOIN pagamenti.vendite_contabili_stati s ON s.id = c.stato_id
     WHERE c.ente_incasso_id = p_ente_incasso_id
       AND NOT (s.is_final AND NOT s.is_registrata)
       AND NOT (c.origine = 'GENERATA'
                AND COALESCE(c.meta ->> 'origine', '') = 'RIPENSAMENTO');
    IF v_ultima > p_dal THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_ENTE_INCASSO_RITIRO_PRIMA_DI_UNA_DISTINTA',
            'reason',     'RITIRO_PRIMA_DI_UNA_DISTINTA',
            'reason_key', 'pagamenti.canali.ritiro.blocco.prima_di_una_distinta',
            'dettaglio',  v_contesto || jsonb_build_object('obsoleto_dal', p_dal,
                                                           'ultima_distinta_il', v_ultima),
            -- «Il canale %s non si puo' ritirare dal %s: l'ultima distinta e' del %s.»
            'valori',     jsonb_build_array(v_codice, to_char(p_dal, 'DD/MM/YYYY'),
                                            to_char(v_ultima, 'DD/MM/YYYY')));
    END IF;

    -- 2) Le distinte ancora aperte, di qualunque origine.
    SELECT count(*), min(c.codice)
      INTO v_n, v_distinta
      FROM pagamenti.vendite_contabili c
      JOIN pagamenti.vendite_contabili_stati s ON s.id = c.stato_id
     WHERE c.ente_incasso_id = p_ente_incasso_id
       AND NOT s.is_final;
    IF v_n > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE',
            'reason',     'RITIRO_CON_DISTINTE_APERTE',
            'reason_key', 'pagamenti.canali.ritiro.blocco.con_distinte_aperte',
            'dettaglio',  v_contesto || jsonb_build_object('distinte', v_n),
            -- «Il canale %s non si puo' ritirare: ha distinte ancora aperte (%s), a partire da %s.»
            'valori',     jsonb_build_array(v_codice, v_n::text, v_distinta));
    END IF;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_ente_incasso_ritirabile(p_ente_incasso_id bigint, p_dal date)
IS 'I motivi per cui un canale d''incasso non si ritira dalla data p_dal. Pura, STABLE, INVOKER: [] se si ritira, altrimenti TUTTI i motivi {codice, reason, reason_key, dettaglio, valori}, in ordine: data futura (E_ENTE_INCASSO_RITIRO_DATA_FUTURA) o prima dell''ultima distinta (E_ENTE_INCASSO_RITIRO_PRIMA_DI_UNA_DISTINTA: non contano le annullate ne'' quelle che correggono un incasso, origine GENERATA e meta.origine RIPENSAMENTO); distinte ancora aperte, di qualunque origine (E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE). La legge il guard del ritiro, che solleva il primo. Le reason_key pagamenti.canali.ritiro.blocco.* sono chiavi i18n del frontend.';
```

</div>

---
{% include-markdown "signature-core.md" %}
