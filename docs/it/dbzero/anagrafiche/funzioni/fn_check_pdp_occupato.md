{% include-markdown "it/dbzero/anagrafiche/manual/fn_check_pdp_occupato.md" %}
# ⚙️ Funzione `fn_check_pdp_occupato`

```sql
CREATE FUNCTION fn_check_pdp_occupato(p_pdp_id bigint, p_data date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_check_pdp_occupato(p_pdp_id bigint, p_data date)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
    -- Scopo: un cliente occupa il PDP nel giorno dato? La
    --   misura e' il periodo (C-8), la stessa di
    --   ex_clienti_no_overlap_stesso_pdp.
    -- ⚠️ SECURITY DEFINER: clienti e' in RLS, e il cliente di
    --   un'altra azienda sullo stesso PDP sarebbe invisibile.
    SELECT EXISTS (
        SELECT 1
          FROM anagrafiche.clienti c
         WHERE c.pdp_id = p_pdp_id
           AND c.periodo @> p_data);
$function$

COMMENT ON FUNCTION anagrafiche.fn_check_pdp_occupato(p_pdp_id bigint, p_data date)
IS 'Check: un cliente occupa il punto di prelievo nel giorno dato, cioe'' il suo periodo
[data_attivazione, data_chiusura] lo contiene. E'' la misura di ex_clienti_no_overlap_stesso_pdp.
Annullati e pre-contrattuali non hanno periodo; un sospeso occupa. SECURITY DEFINER: il PDP e''
fisico, e lo occupa anche il cliente di un''altra azienda, che la RLS nasconderebbe. Quale
cliente lo dice anagrafiche.fn_cliente_del_pdp. Se il cliente è di un''altra azienda, che il punto sia occupato è riservato: chi lo porta in un motivo passa da script.fn_motivo_fuori_perimetro, come anagrafiche.fn_guard_pdp_libero_nel_periodo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
