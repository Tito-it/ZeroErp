# ⚙️ Funzione `fn_check_ordine_vendita_confermabile`

```sql
CREATE FUNCTION fn_check_ordine_vendita_confermabile(p_ordine_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_check_ordine_vendita_confermabile(p_ordine_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'vendite.fn_check_ordine_vendita_confermabile';
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE := script.fn_utente_di_sessione(c_chi);
    v_at     vendite.ordini.vendita_confermata_at%TYPE;
    v_annullato config.stati_doc_ordini.is_abortito%TYPE;
BEGIN
    -- Scopo: l'operatore di sessione puo' confermare la vendita di questo
    --   ordine? jsonb_build_array() se si', altrimenti il motivo.
    SELECT o.vendita_confermata_at, s.is_abortito
      INTO v_at, v_annullato
      FROM vendite.ordini o
      JOIN config.stati_doc_ordini s ON s.id = o.stato_doc_ordine_id
     WHERE o.id = p_ordine_id
       AND script.fn_check_user_emittente_scope(v_utente, o.emittente_fiscale_id);

    -- L'ordine che non c'e' e quello di un'altra azienda rispondono uguale.
    IF NOT FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_ORD_NOT_FOUND',
            'reason',     'ORDINE_NON_TROVATO',
            'reason_key', 'vendite.ordini.azione_reason.ordine_non_trovato',
            'dettaglio',  jsonb_build_object('campo', 'ordine_id', 'ordine_id', p_ordine_id),
            'valori',     jsonb_build_array()));
    END IF;

    IF v_at IS NOT NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_ORDINE_VENDITA_GIA_CONFERMATA',
            'reason',     'VENDITA_GIA_CONFERMATA',
            'reason_key', 'vendite.ordini.azione_reason.vendita_gia_confermata',
            'dettaglio',  jsonb_build_object('ordine_id', p_ordine_id, 'vendita_confermata_at', v_at),
            'valori',     jsonb_build_array()));
    END IF;

    -- Un ordine annullato non ha piu' bolle da sbloccare.
    IF v_annullato THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_ORDINE_VENDITA_ORDINE_ANNULLATO',
            'reason',     'ORDINE_ANNULLATO',
            'reason_key', 'vendite.ordini.azione_reason.ordine_annullato',
            'dettaglio',  jsonb_build_object('ordine_id', p_ordine_id),
            'valori',     jsonb_build_array()));
    END IF;

    RETURN jsonb_build_array();
END;
$function$

COMMENT ON FUNCTION vendite.fn_check_ordine_vendita_confermabile(p_ordine_id bigint)
IS 'L''operatore di sessione puo'' confermare la vendita di questo ordine? Un array vuoto se si'', altrimenti il motivo, nella forma delle azioni di riga (codice, reason, reason_key, dettaglio, valori). ORDINE_NON_TROVATO (E_ORD_NOT_FOUND): l''ordine non c''e'' o e'' di un''azienda fuori dal suo perimetro. VENDITA_GIA_CONFERMATA (E_ORDINE_VENDITA_GIA_CONFERMATA): il segno c''e'' gia''. ORDINE_ANNULLATO (E_ORDINE_VENDITA_ORDINE_ANNULLATO): lo stato e'' di quelli che abortiscono il documento (config.stati_doc_ordini.is_abortito), e la conferma non sbloccherebbe niente. La chiamano il verbo vendite.fn_ordine_conferma_vendita, che ne solleva il primo motivo, e la vista vendite.vw_ordini_vendita_azioni. Il permesso (emetti_ordine) non e'' un motivo: chi non lo ha non vede il gesto. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
