# ⚙️ Funzione `fn_check_richiesta_prezzo_decidibile`

```sql
CREATE FUNCTION fn_check_richiesta_prezzo_decidibile(p_riga_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_check_richiesta_prezzo_decidibile(p_riga_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_stato text := shop.fn_richiesta_prezzo_stato(p_riga_id);
BEGIN
    -- Scopo: l'operatore di sessione puo' rispondere a questa richiesta di
    --   prezzo, o rifiutarla? jsonb_build_array() se si', altrimenti il motivo.
    -- La riga che non c'e' e quella di un'altra azienda rispondono uguale.
    IF v_stato IS NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_SHOP_RIGA_NON_TROVATA',
            'reason',     'RIGA_NON_TROVATA',
            'reason_key', 'shop.richieste_prezzo.azione_reason.riga_non_trovata',
            'dettaglio',  jsonb_build_object('campo', 'riga_id', 'riga_id', p_riga_id),
            'valori',     jsonb_build_array()));
    END IF;

    IF v_stato <> 'IN_ATTESA' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_SHOP_RICHIESTA_NON_APERTA',
            'reason',     'NON_IN_ATTESA',
            'reason_key', 'shop.richieste_prezzo.azione_reason.non_in_attesa',
            'dettaglio',  jsonb_build_object('riga_id', p_riga_id, 'stato', v_stato),
            'valori',     jsonb_build_array()));
    END IF;

    RETURN jsonb_build_array();
END;
$function$

COMMENT ON FUNCTION shop.fn_check_richiesta_prezzo_decidibile(p_riga_id bigint)
IS 'L''operatore di sessione puo'' rispondere a questa richiesta di prezzo, o rifiutarla? Un array vuoto se si'', altrimenti il motivo, nella forma delle azioni di riga (codice, reason, reason_key, dettaglio, valori). RIGA_NON_TROVATA (E_SHOP_RIGA_NON_TROVATA): la riga non c''e'', il suo carrello non e'' piu'' aperto, o il cliente e'' di un''azienda fuori dal perimetro dell''operatore; i tre casi rispondono uguale. NON_IN_ATTESA (E_SHOP_RICHIESTA_NON_APERTA): la riga non aspetta una risposta, perche'' l''ha gia'' avuta, o perche'' il listino ora da'' un prezzo e la richiesta e'' superata; lo stato e'' quello di shop.fn_carrello_righe_calcolate. La chiamano i due verbi shop.fn_richiesta_prezzo_rispondi e shop.fn_richiesta_prezzo_rifiuta, che ne sollevano il primo motivo, e la vista shop.vw_richieste_prezzo_azioni: il pulsante spento e l''errore dicono la stessa frase. Il permesso (rispondi_prezzo_negozio) non e'' un motivo: chi non lo ha non vede il gesto. SECURITY DEFINER: legge il contesto del cliente e lo stato calcolato, che l''applicazione non raggiunge da sola.';
```

</div>

---
{% include-markdown "signature-core.md" %}
