# ⚙️ Funzione `fn_check_ddt_vendita_confermabile`

```sql
CREATE FUNCTION fn_check_ddt_vendita_confermabile(p_ddt_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_check_ddt_vendita_confermabile(p_ddt_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'vendite.fn_check_ddt_vendita_confermabile';
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE := script.fn_utente_di_sessione(c_chi);
    v_at     vendite.ddt.vendita_confermata_at%TYPE;
BEGIN
    -- Scopo: l'operatore di sessione puo' confermare la vendita di questa
    --   bolla? jsonb_build_array() se si', altrimenti il motivo.
    SELECT d.vendita_confermata_at INTO v_at
      FROM vendite.ddt d
     WHERE d.id = p_ddt_id
       AND script.fn_check_user_emittente_scope(v_utente, d.emittente_fiscale_id);

    -- La bolla che non c'e' e quella di un'altra azienda rispondono uguale.
    IF NOT FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_DDT_NOT_FOUND',
            'reason',     'DDT_NON_TROVATO',
            'reason_key', 'vendite.ddt.azione_reason.ddt_non_trovato',
            'dettaglio',  jsonb_build_object('campo', 'ddt_id', 'ddt_id', p_ddt_id),
            'valori',     jsonb_build_array()));
    END IF;

    PERFORM 1
       FROM vendite.ddt_righe dr
       JOIN vendite.ordini_righe_fulfillment f ON f.ddt_riga_id = dr.id
      WHERE dr.ddt_id = p_ddt_id;

    IF FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_DDT_VENDITA_SI_CONFERMA_SULL_ORDINE',
            'reason',     'SI_CONFERMA_SULL_ORDINE',
            'reason_key', 'vendite.ddt.azione_reason.vendita_si_conferma_sull_ordine',
            'dettaglio',  jsonb_build_object('ddt_id', p_ddt_id),
            'valori',     jsonb_build_array()));
    END IF;

    IF v_at IS NOT NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_ORDINE_VENDITA_GIA_CONFERMATA',
            'reason',     'VENDITA_GIA_CONFERMATA',
            'reason_key', 'vendite.ddt.azione_reason.vendita_gia_confermata',
            'dettaglio',  jsonb_build_object('ddt_id', p_ddt_id, 'vendita_confermata_at', v_at),
            'valori',     jsonb_build_array()));
    END IF;

    RETURN jsonb_build_array();
END;
$function$

COMMENT ON FUNCTION vendite.fn_check_ddt_vendita_confermabile(p_ddt_id bigint)
IS 'L''operatore di sessione puo'' confermare la vendita di questa bolla? Un array vuoto se si'', altrimenti il motivo, nella forma delle azioni di riga. DDT_NON_TROVATO (E_DDT_NOT_FOUND): la bolla non c''e'' o e'' di un''azienda fuori dal suo perimetro. SI_CONFERMA_SULL_ORDINE (E_DDT_VENDITA_SI_CONFERMA_SULL_ORDINE): le righe della bolla evadono righe d''ordine, e il segno che vale e'' quello dell''ordine. VENDITA_GIA_CONFERMATA (E_ORDINE_VENDITA_GIA_CONFERMATA): il segno c''e'' gia''. La chiamano il verbo vendite.fn_ddt_conferma_vendita, che ne solleva il primo motivo, e la vista vendite.vw_ddt_vendita_azioni. Il permesso (emetti_ordine) non e'' un motivo. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
