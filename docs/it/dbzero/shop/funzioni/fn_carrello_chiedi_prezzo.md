{% include-markdown "it/dbzero/shop/manual/fn_carrello_chiedi_prezzo.md" %}
# ⚙️ Funzione `fn_carrello_chiedi_prezzo`

```sql
CREATE FUNCTION fn_carrello_chiedi_prezzo(p_cliente_id bigint, p_riga_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_carrello_chiedi_prezzo(p_cliente_id bigint, p_riga_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_carrello_chiedi_prezzo';
    v_cli          record;
    v_carrello     shop.carrelli.id%TYPE;
    v_richiedibile boolean;
    v_stato        text;
BEGIN
    -- Scopo: chiede all'azienda il prezzo di una riga che non ne ha, o
    --   la cui risposta e' scaduta. Da qui quantita' e unita' sono ferme.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, c_chi);

    v_carrello := shop.fn_carrello_aperto_blocca(v_cli.cliente_id, false);

    SELECT c.richiedibile, c.stato INTO v_richiedibile, v_stato
      FROM shop.fn_carrello_righe_calcolate(
               v_carrello, v_cli.billing_account_id, v_cli.utility_id,
               v_cli.emittente_soggetto_ruolo_id, v_cli.emittente_fiscale_id,
               v_cli.soggetto_id, script.fn_data_operativa()) c
     WHERE c.riga_id = p_riga_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_RIGA_NON_TROVATA',
            jsonb_build_object('campo', 'riga_id', 'riga_id', p_riga_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF NOT v_richiedibile THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_PREZZO_NON_RICHIEDIBILE',
            jsonb_build_object('riga_id', p_riga_id, 'stato', v_stato),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    UPDATE shop.carrelli_righe r
       SET prezzo_chiesto_at        = clock_timestamp(),
           risposta_prezzo          = NULL,
           risposta_valida_fino     = NULL,
           risposta_at              = NULL,
           rifiuto_motivo           = NULL,
           rifiuto_at               = NULL,
           risposta_da_auth_user_id = NULL,
           avviso_stato             = NULL,
           avviso_email_id          = NULL,
           avviso_tentativi         = 0,
           avviso_ultimo_errore     = NULL
     WHERE r.id = p_riga_id;

    RETURN shop.fn_carrello_componi(p_cliente_id, c_chi);
END;
$function$

COMMENT ON FUNCTION shop.fn_carrello_chiedi_prezzo(p_cliente_id bigint, p_riga_id bigint)
IS 'Verbo del negozio dell''area clienti: chiede all''azienda il prezzo di una riga del carrello. Vale per una riga SENZA_PREZZO e per una SCADUTA («chiedi di nuovo»: la risposta scaduta si cancella), se shop.fn_prezzo dice che il prezzo si chiede. La riga passa IN_ATTESA, e la sua quantita'' e la sua unita'' si fermano. Rende il carrello nella forma di shop.fn_carrello. Errori: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO; E_SHOP_RIGA_NON_TROVATA (non e'' una riga del carrello aperto del cliente); E_SHOP_PREZZO_NON_RICHIEDIBILE (la riga non e'' richiedibile: ha un prezzo, e'' in attesa, rifiutata, non vendibile, senza aliquota, o e'' un kit). SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
