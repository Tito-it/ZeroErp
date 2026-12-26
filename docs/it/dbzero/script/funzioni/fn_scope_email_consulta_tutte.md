{% include-markdown "it/dbzero/script/manual/fn_scope_email_consulta_tutte.md" %}
# ⚙️ Funzione `fn_scope_email_consulta_tutte`

```sql
CREATE FUNCTION fn_scope_email_consulta_tutte(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_email_consulta_tutte(p_auth_user_id integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: chi guarda ha l'azione consulta_email_tutte? Una risposta
    --   su CHI guarda, che le policy calcolano una volta per istruzione
    --   in una sottoquery non correlata. La regola dell'azione (profili,
    --   override, tetto d'area) e' di script.fn_check_azione_processo.
    -- ⚠️ COST 5000: legge le tabelle dei permessi.
    SELECT COALESCE(
        script.fn_check_azione_processo(p_auth_user_id, 'consulta_email_tutte'),
        false)
$function$

COMMENT ON FUNCTION script.fn_scope_email_consulta_tutte(p_auth_user_id integer)
IS 'Chi guarda ha l''azione consulta_email_tutte, cioe'' legge le mail di reparto e personali dei colleghi nella sua azienda? La regola dell''azione e'' di script.fn_check_azione_processo (profili, override, tetto d''area); questa e'' la sede del nome dell''azione per la posta. Una risposta su chi guarda: le policy di lettura la calcolano una volta per istruzione e la passano a script.fn_scope_email_consulta_perimetro. Utente NULL: false. COST 5000: legge le tabelle dei permessi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
