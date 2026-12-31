# ⚙️ Funzione `fn_guard_scrittura_negozio`

```sql
CREATE FUNCTION fn_guard_scrittura_negozio(p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_guard_scrittura_negozio(p_chi text)
 RETURNS integer
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente integer := script.fn_utente_di_sessione(p_chi);
BEGIN
    -- Scopo: chi scrive la vetrina del negozio ha il livello di
    --   scrittura sull'area del negozio. Rende l'utente.
    PERFORM script.fn_guard_livello_area(v_utente, 'shop', 'TUTTO'::config.livello_accesso);
    RETURN v_utente;
END;
$function$

COMMENT ON FUNCTION shop.fn_guard_scrittura_negozio(p_chi text)
IS 'Guard di prima riga dei verbi con cui un operatore scrive il negozio (articoli in vendita, categorie, ripartenza della conferma per mail): il livello di scrittura (TUTTO) sull''area funzionale del negozio (shop), con script.fn_guard_livello_area; altrimenti E_PERMESSO_NEGATO. Rende l''utente della sessione. Sede unica dell''area a cui il negozio risponde. INVOKER: gira dentro i verbi SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
