# ⚙️ Funzione `fn_richiesta_prezzo_rifiuta`

```sql
CREATE FUNCTION fn_richiesta_prezzo_rifiuta(p_riga_id bigint, p_motivo text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_richiesta_prezzo_rifiuta(p_riga_id bigint, p_motivo text)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_richiesta_prezzo_rifiuta';
    v_utente integer := script.fn_utente_di_sessione(c_chi);
BEGIN
    -- Scopo: l'operatore rifiuta una richiesta di prezzo, col motivo che
    --   il cliente leggera'.
    PERFORM script.fn_guard_azione(v_utente, 'prezzo_override_manuale');
    PERFORM shop.fn_richiesta_prezzo_blocca(p_riga_id);
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'shop', c_chi,
        shop.fn_check_richiesta_prezzo_decidibile(p_riga_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('riga_id', p_riga_id));

    IF nullif(btrim(p_motivo), '') IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_MOTIVO_OBBLIGATORIO',
            jsonb_build_object('campo', 'motivo'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    UPDATE shop.carrelli_righe r
       SET rifiuto_motivo           = btrim(p_motivo),
           rifiuto_at               = clock_timestamp(),
           risposta_da_auth_user_id = v_utente,
           avviso_stato             = 'DA_FARE',
           avviso_email_id          = NULL,
           avviso_tentativi         = 0,
           avviso_ultimo_errore     = NULL
     WHERE r.id = p_riga_id;

    RETURN p_riga_id;
END;
$function$

COMMENT ON FUNCTION shop.fn_richiesta_prezzo_rifiuta(p_riga_id bigint, p_motivo text)
IS 'Verbo dell''operatore sul negozio: rifiuta una richiesta di prezzo. Il motivo e'' obbligatorio, e il cliente lo legge sulla riga, che passa a RIFIUTATA e si puo'' solo togliere. L''avviso al cliente resta da fare. Rende l''id della riga. Permesso: l''azione prezzo_override_manuale (script.fn_guard_azione, E_PERMESSO_NEGATO). Errori, nell''ordine: E_SHOP_RIGA_NON_TROVATA, E_SHOP_RICHIESTA_NON_APERTA (il primo motivo di shop.fn_check_richiesta_prezzo_decidibile, letta dopo il lucchetto di shop.fn_richiesta_prezzo_blocca); E_SHOP_MOTIVO_OBBLIGATORIO. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
