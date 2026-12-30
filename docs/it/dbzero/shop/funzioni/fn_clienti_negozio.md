# ⚙️ Funzione `fn_clienti_negozio`

```sql
CREATE FUNCTION fn_clienti_negozio()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_clienti_negozio()
 RETURNS TABLE(cliente_id bigint, utility_id integer, utility_descrizione character varying, fornitura_indirizzo text, prezzi_iva_inclusa boolean, righe_carrello integer)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_clienti_negozio';
    v_identita  anagrafiche.identita_digitali.id%TYPE := script.fn_identita_di_sessione(c_chi);
    v_perimetro bigint[];
BEGIN
    -- Scopo: i clienti della veste per cui il negozio e' aperto. Senza
    --   una veste CLIENTE, o senza clienti: zero righe, non un errore.
    IF v_identita IS NULL
       OR script.fn_ruolo_applicativo_di_sessione(c_chi) IS DISTINCT FROM 'CLIENTE'::config.ruolo_applicativo THEN
        RETURN;
    END IF;
    v_perimetro := script.fn_get_identita_ba_perimetro(v_identita);

    RETURN QUERY
    SELECT c.id, c.utility_id, u.descrizione,
           (SELECT r.snapshot ->> 'display'
              FROM script.fn_resolve_indirizzo_documento(
                       c.soggetto_ruolo_id, c.istanza_utility_id, 'FORNITURA') r),
           anagrafiche.fn_natura_e_privato(s.tipo_soggetto_dettaglio_id),
           (SELECT count(*)::integer
              FROM shop.carrelli k
              JOIN shop.carrelli_righe kr ON kr.carrello_id = k.id
             WHERE k.cliente_id = c.id
               AND k.stato = 'APERTO')
      FROM anagrafiche.clienti c
      JOIN config.utilities u            ON u.id  = c.utility_id
      JOIN anagrafiche.soggetti_ruoli sr ON sr.id = c.soggetto_ruolo_id
      JOIN anagrafiche.soggetti s        ON s.id  = sr.soggetto_id
     WHERE script.fn_scope_ba_perimetro(v_perimetro, c.billing_account_id)
       AND shop.fn_negozio_aperto(c.id)
     ORDER BY u.descrizione, c.id;
END;
$function$

COMMENT ON FUNCTION shop.fn_clienti_negozio()
IS 'Lettura del negozio dell''area clienti: i clienti della veste CLIENTE della sessione per cui il negozio e'' aperto (shop.fn_negozio_aperto), fra cui chi entra sceglie per chi compra. Per ognuno: l''utility con la sua descrizione, l''indirizzo della fornitura gia'' composto (vuoto se la fornitura non ne ha uno), prezzi_iva_inclusa (vero per il privato, secondo anagrafiche.fn_natura_e_privato: il frontend mostra il prezzo con l''IVA), quante righe ha il suo carrello aperto. Zero righe se la sessione non e'' una veste CLIENTE o se nessun cliente ha il negozio: non e'' un errore. Ordine: utility, cliente. SECURITY DEFINER: il cliente non legge le tabelle del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
