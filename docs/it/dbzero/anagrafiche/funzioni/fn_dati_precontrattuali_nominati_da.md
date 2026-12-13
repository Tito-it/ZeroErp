{% include-markdown "it/dbzero/anagrafiche/manual/fn_dati_precontrattuali_nominati_da.md" %}
# ⚙️ Funzione `fn_dati_precontrattuali_nominati_da`

```sql
CREATE FUNCTION fn_dati_precontrattuali_nominati_da(p_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_dati_precontrattuali_nominati_da(p_id bigint)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    SELECT CASE
             WHEN EXISTS (SELECT 1 FROM vendite.contratti_utilities cu
                           WHERE cu.istanza_dati_precontrattuali_id = p_id)
               THEN 'CONTRATTO'
             WHEN EXISTS (SELECT 1 FROM vendite.offerte_commerciali_utilities ou
                           WHERE ou.istanza_dati_precontrattuali_id = p_id)
               THEN 'OFFERTA'
           END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_dati_precontrattuali_nominati_da(p_id bigint)
IS 'Chi nomina una riga di anagrafiche.istanze_dati_precontrattuali: CONTRATTO se una riga di
vendite.contratti_utilities, altrimenti OFFERTA se una di vendite.offerte_commerciali_utilities,
altrimenti NULL. SECURITY DEFINER: i documenti sono sotto RLS, e il blocco deve vederli anche
quando sono di un''altra azienda. Risponde solo il tipo, mai il documento.';
```

</div>

---
{% include-markdown "signature-core.md" %}
