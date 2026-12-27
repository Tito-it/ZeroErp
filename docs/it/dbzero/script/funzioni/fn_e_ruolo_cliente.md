{% include-markdown "it/dbzero/script/manual/fn_e_ruolo_cliente.md" %}
# ⚙️ Funzione `fn_e_ruolo_cliente`

```sql
CREATE FUNCTION fn_e_ruolo_cliente(p_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_e_ruolo_cliente(p_soggetto_ruolo_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: il soggetto-ruolo e' di tipo cliente? NULL o inesistente: false,
    --   cosi' una policy che lo chiede tace e parla il vincolo (NOT NULL, FK).
    SELECT EXISTS (
        SELECT 1
          FROM anagrafiche.soggetti_ruoli sr
          JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
         WHERE sr.id = p_soggetto_ruolo_id
           AND tr.codice_interno = 'CL')
$function$

COMMENT ON FUNCTION script.fn_e_ruolo_cliente(p_soggetto_ruolo_id bigint)
IS 'Il soggetto-ruolo e'' di tipo cliente (config.tipi_ruoli.codice_interno = CL)? Solo il ruolo cliente e'' di un''azienda, attraverso i suoi billing account; gli altri ruoli si vedono da ogni azienda. NULL o inesistente: false, cosi'' la policy che la chiama lascia parlare il NOT NULL o la chiave esterna. La leggono le policy dei figli del ruolo (anagrafiche.contatti, indirizzi, soggetti_ruoli_conti_bancari) e script.fn_ruolo_in_perimetro. INVOKER: soggetti_ruoli e tipi_ruoli non hanno row security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
