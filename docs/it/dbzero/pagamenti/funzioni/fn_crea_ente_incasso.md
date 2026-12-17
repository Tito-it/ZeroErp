{% include-markdown "it/dbzero/pagamenti/manual/fn_crea_ente_incasso.md" %}
# ⚙️ Funzione `fn_crea_ente_incasso`

```sql
CREATE FUNCTION fn_crea_ente_incasso(p_dati jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_crea_ente_incasso(p_dati jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente config.user_override_aree.auth_user_id%TYPE;
BEGIN
    -- Scopo: il gesto «nuovo canale d'incasso» dell'operatore. Ritorna l'id.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_crea_ente_incasso');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    PERFORM script.fn_guard_campi_ammessi(
        p_dati, pagamenti.fn_enti_incasso_colonne_ammesse('crea'),
        'database', 'pagamenti.fn_crea_ente_incasso',
        '{}'::jsonb);

    -- Una chiave a null prende il DEFAULT, come una chiave assente.
    RETURN (script.fn_scrivi_riga_da_jsonb(
                'pagamenti.enti_incasso'::regclass, script.fn_togli_chiavi_null(p_dati))
            ->> 'id')::bigint;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_crea_ente_incasso(p_dati jsonb)
IS 'VERBO: il gesto «nuovo canale d''incasso» dell''operatore. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO): sotto il livello, o senza utente, E_PERMESSO_NEGATO. p_dati porta le sole chiavi della lista crea di pagamenti.fn_enti_incasso_colonne_ammesse (E_CAMPO_NON_AMMESSO col nome del campo); una chiave assente o a null prende il DEFAULT. L''azienda viene dal conto, e il conto di un''azienda fuori dal perimetro e'' E_SCOPE_EMITTENTE. Conto, centro e prestatore li giudicano i guard della tabella. SECURITY DEFINER del proprietario, search_path bloccato: l''applicazione non scrive pagamenti.enti_incasso da sola. Ritorna l''id.';
```

</div>

---
{% include-markdown "signature-core.md" %}
