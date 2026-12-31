{% include-markdown "it/dbzero/shop/manual/fn_richiesta_prezzo_stato.md" %}
# ⚙️ Funzione `fn_richiesta_prezzo_stato`

```sql
CREATE FUNCTION fn_richiesta_prezzo_stato(p_riga_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_richiesta_prezzo_stato(p_riga_id bigint)
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_richiesta_prezzo_stato';
    v_utente   config.user_emittenti_fiscali.auth_user_id%TYPE := script.fn_utente_di_sessione(c_chi);
    v_carrello shop.carrelli.id%TYPE;
    v_cli      record;
    v_stato    text;
BEGIN
    -- Scopo: lo stato di una riga di un carrello aperto, per l'operatore di
    --   sessione: quello che legge il cliente (shop.fn_carrello_righe_calcolate).
    --   NULL se la riga non c'e', se il carrello e' chiuso, o se l'azienda del
    --   cliente e' fuori dal perimetro dell'operatore.
    SELECT k.id INTO v_carrello
      FROM shop.carrelli_righe r
      JOIN shop.carrelli k ON k.id = r.carrello_id
     WHERE r.id = p_riga_id
       AND k.stato = 'APERTO';

    IF FOUND THEN
        SELECT x.* INTO v_cli
          FROM shop.carrelli k
         CROSS JOIN LATERAL shop.fn_cliente_contesto(k.cliente_id) x
         WHERE k.id = v_carrello
           AND script.fn_scope_ef_perimetro(
                   script.fn_get_emittenti_scope_sr_ids(v_utente),
                   x.emittente_soggetto_ruolo_id);
    END IF;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    SELECT c.stato INTO v_stato
      FROM shop.fn_carrello_righe_calcolate(
               v_carrello, v_cli.billing_account_id, v_cli.utility_id,
               v_cli.emittente_soggetto_ruolo_id, v_cli.emittente_fiscale_id,
               v_cli.soggetto_id, script.fn_data_operativa()) c
     WHERE c.riga_id = p_riga_id;

    RETURN v_stato;
END;
$function$

COMMENT ON FUNCTION shop.fn_richiesta_prezzo_stato(p_riga_id bigint)
IS 'Lo stato di una riga di un carrello aperto del negozio, per l''operatore di sessione: lo stesso che legge il cliente (shop.fn_carrello_righe_calcolate, alla data operativa), quindi PRONTA quando il listino ha cominciato a dare un prezzo, anche se la riga ha una richiesta. Vuoto se la riga non c''e'', se il carrello e'' gia'' confermato, o se l''azienda del cliente e'' fuori dal perimetro dell''operatore: i tre casi rispondono uguale. La leggono shop.fn_check_richiesta_prezzo_decidibile e la lista delle richieste di prezzo (shop.vw_richieste_prezzo_lista). SECURITY DEFINER: il calcolo passa dalla porta del prezzo, che l''applicazione non chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
