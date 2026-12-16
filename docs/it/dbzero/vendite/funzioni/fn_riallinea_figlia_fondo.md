# ⚙️ Funzione `fn_riallinea_figlia_fondo`

```sql
CREATE FUNCTION fn_riallinea_figlia_fondo(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_riallinea_figlia_fondo(p_fattura_id bigint)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
-- Scopo: rimettere d'accordo totali e piano rate di una fattura a cui e'
--   stato appena dato, o tolto, un fondo.
DECLARE
    v_totale     vendite.fatture.totale_a_pagare%TYPE;
    v_termine_id vendite.fatture.termine_pagamento_id%TYPE;
BEGIN
    SELECT f.totale_a_pagare, f.termine_pagamento_id
      INTO v_totale, v_termine_id
      FROM vendite.fatture f
     WHERE f.id = p_fattura_id;

    -- Nessun totale: la fattura deve ancora passare dal lotto, che somma i
    -- fondi per conto suo. Vale anche per una fattura che non c'e'.
    IF v_totale IS NULL THEN
        RETURN;
    END IF;

    PERFORM vendite.fn_ricalcola_totali_fattura(p_fattura_id);

    -- ⭐ Non si chiede «ha gia' delle rate?»: una fattura interamente coperta
    --   dal fondo non ne ha, e quando il fondo cade le servono. Senza
    --   termine il piano non si puo' fare: lo dira' il lotto.
    IF v_termine_id IS NOT NULL THEN
        PERFORM vendite.fn_genera_scadenze_fattura(p_fattura_id);
    END IF;
END;
$function$

COMMENT ON FUNCTION vendite.fn_riallinea_figlia_fondo(p_fattura_id bigint)
IS 'Rimette d''accordo totali e piano rate di una fattura a cui e'' stato dato o tolto un fondo: vendite.fn_ricalcola_totali_fattura, poi vendite.fn_genera_scadenze_fattura se la testata ha un termine di pagamento. Se i totali non sono ancora stati calcolati non fa niente: li fa il lotto, che legge i fondi per conto suo. I rifiuti sono quelli delle due funzioni, per primo E_SCADENZE_RATE_IMPEGNATE se una rata ha gia'' un incasso: l''operazione intera si ferma. La chiamano pagamenti.fn_conferma_sistemazione, pagamenti.fn_annulla_sistemazione e vendite.fn_cancella_fondo_fattura, che hanno gia'' giudicato permesso, perimetro e soglia. Riservata al proprietario: l''app ci arriva dai verbi. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
