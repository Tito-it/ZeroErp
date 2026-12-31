{% include-markdown "it/dbzero/shop/manual/fn_richiesta_prezzo_rispondi.md" %}
# ⚙️ Funzione `fn_richiesta_prezzo_rispondi`

```sql
CREATE FUNCTION fn_richiesta_prezzo_rispondi(p_riga_id bigint, p_prezzo numeric, p_valido_fino date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_richiesta_prezzo_rispondi(p_riga_id bigint, p_prezzo numeric, p_valido_fino date)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_richiesta_prezzo_rispondi';
    v_utente integer := script.fn_utente_di_sessione(c_chi);
BEGIN
    -- Scopo: l'operatore da' il prezzo chiesto dal cliente, per la
    --   quantita' e l'unita' della riga, con la sua scadenza.
    PERFORM script.fn_guard_azione(v_utente, 'rispondi_prezzo_negozio');
    PERFORM shop.fn_richiesta_prezzo_blocca(p_riga_id);
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'shop', c_chi,
        shop.fn_check_richiesta_prezzo_decidibile(p_riga_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('riga_id', p_riga_id));

    IF p_prezzo IS NULL OR p_prezzo <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_PREZZO_RISPOSTA_NON_VALIDO',
            jsonb_build_object('campo', 'prezzo', 'prezzo', p_prezzo),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF p_valido_fino IS NULL OR p_valido_fino < script.fn_data_operativa() THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_SCADENZA_NON_VALIDA',
            jsonb_build_object('campo', 'valido_fino', 'valido_fino', p_valido_fino),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    UPDATE shop.carrelli_righe r
       SET risposta_prezzo          = p_prezzo,
           risposta_valida_fino     = p_valido_fino,
           risposta_at              = clock_timestamp(),
           risposta_da_auth_user_id = v_utente,
           avviso_stato             = 'DA_FARE',
           avviso_email_id          = NULL,
           avviso_tentativi         = 0,
           avviso_ultimo_errore     = NULL
     WHERE r.id = p_riga_id;

    RETURN p_riga_id;
END;
$function$

COMMENT ON FUNCTION shop.fn_richiesta_prezzo_rispondi(p_riga_id bigint, p_prezzo numeric, p_valido_fino date)
IS 'Verbo dell''operatore sul negozio: risponde a una richiesta di prezzo. p_prezzo e'' il prezzo senza IVA di una unita'' della riga, per la quantita'' e l''unita'' che la riga ha, che sono ferme; p_valido_fino e'' l''ultimo giorno in cui vale. La riga passa a RISPOSTA, col suo autore, e l''avviso al cliente resta da fare. Rende l''id della riga. Permesso: l''azione rispondi_prezzo_negozio (script.fn_guard_azione, E_PERMESSO_NEGATO). Errori, nell''ordine: E_SHOP_RIGA_NON_TROVATA, E_SHOP_RICHIESTA_NON_APERTA (il primo motivo di shop.fn_check_richiesta_prezzo_decidibile, letta dopo il lucchetto di shop.fn_richiesta_prezzo_blocca); E_SHOP_PREZZO_RISPOSTA_NON_VALIDO (vuoto o non maggiore di zero); E_SHOP_SCADENZA_NON_VALIDA (vuota o gia'' passata alla data operativa). SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
