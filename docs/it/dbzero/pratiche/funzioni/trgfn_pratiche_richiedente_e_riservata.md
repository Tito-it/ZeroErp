{% include-markdown "it/dbzero/pratiche/manual/trgfn_pratiche_richiedente_e_riservata.md" %}
# ⚙️ Funzione `trgfn_pratiche_richiedente_e_riservata`

```sql
CREATE FUNCTION trgfn_pratiche_richiedente_e_riservata()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.trgfn_pratiche_richiedente_e_riservata()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- Scopo: il richiedente e' l'utente di sessione, la riservatezza e'
    --   quella del tipo. Un tipo che non c'e' lo rifiuta la chiave esterna.
    NEW.richiedente_auth_user_id := coalesce(
        script.fn_utente_di_sessione('pratiche.trgfn_pratiche_richiedente_e_riservata'),
        NEW.richiedente_auth_user_id);
    NEW.riservata := coalesce(
        (SELECT tp.riservata
           FROM pratiche.tipi_prestazione tp
          WHERE tp.id = NEW.tipo_prestazione_id),
        false);
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pratiche.trgfn_pratiche_richiedente_e_riservata()
IS 'BEFORE INSERT di pratiche.pratiche, fase a01: scrive richiedente_auth_user_id dall''utente di sessione (script.fn_utente_di_sessione) e riservata da pratiche.tipi_prestazione.riservata. Il valore passato da chi scrive non conta; senza utente di sessione il richiedente passato resta. Non solleva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
