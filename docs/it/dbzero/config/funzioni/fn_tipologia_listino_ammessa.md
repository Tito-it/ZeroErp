# ⚙️ Funzione `fn_tipologia_listino_ammessa`

```sql
CREATE FUNCTION fn_tipologia_listino_ammessa(p_utility_id integer, p_tipologia_id smallint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_tipologia_listino_ammessa(p_utility_id integer, p_tipologia_id smallint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
    -- Riga accesa = ammessa; nessuna riga = no; NULL = no.
    SELECT EXISTS (
        SELECT 1
          FROM config.listini_tipologie_utilities ltu
         WHERE ltu.utility_id   = p_utility_id
           AND ltu.tipologia_id = p_tipologia_id
           AND ltu.attivo
    );
$function$

COMMENT ON FUNCTION config.fn_tipologia_listino_ammessa(p_utility_id integer, p_tipologia_id smallint)
IS 'L''utility ammette il tipo di listino: true se config.listini_tipologie_utilities ha una riga accesa per la coppia. Nessuna riga, riga spenta, utility NULL o tipo NULL: false. Sede unica della domanda: la chiamano il guard dei listini (vendite.trgfn_listini_guard_tipologia_utility), la check delle righe di offerta e contratto (script.fn_check_riga_erogazione) e la lettura anagrafiche.fn_business_pronto. STABLE, LANGUAGE sql, non STRICT.';
```

</div>

---
{% include-markdown "signature-core.md" %}
