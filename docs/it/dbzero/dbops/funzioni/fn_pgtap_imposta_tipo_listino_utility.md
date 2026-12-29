{% include-markdown "it/dbzero/dbops/manual/fn_pgtap_imposta_tipo_listino_utility.md" %}
# ⚙️ Funzione `fn_pgtap_imposta_tipo_listino_utility`

```sql
CREATE FUNCTION fn_pgtap_imposta_tipo_listino_utility(p_utility_id integer, p_tipologia_id smallint, p_attivo boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_imposta_tipo_listino_utility(p_utility_id integer, p_tipologia_id smallint, p_attivo boolean DEFAULT true)
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
-- Scopo: in un pgTAP, ammette (o spegne) un tipo di listino per un'utility dal verbo
--   config.fn_imposta_tipo_listino_utility, da un SUPER_ADMIN di fixture.
--   Restituisce il risultato del verbo; un rifiuto arriva al test com'e'.
--   Il contesto di prima si rimette, anche in errore.
DECLARE
    v_prima jsonb;  -- il contesto di prima, dalla fixture: nessuna colonna
    v_esito config.listini_tipologie_utilities.id%TYPE;
BEGIN
    v_prima := dbops.fn_pgtap_entra_come_super_admin('tipo-listino-utility');

    BEGIN
        v_esito := config.fn_imposta_tipo_listino_utility(p_utility_id, p_tipologia_id, p_attivo);
    EXCEPTION
        WHEN OTHERS THEN
            PERFORM dbops.fn_pgtap_rimetti_contesto(v_prima);
            RAISE;
    END;

    PERFORM dbops.fn_pgtap_rimetti_contesto(v_prima);

    RETURN v_esito;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_imposta_tipo_listino_utility(p_utility_id integer, p_tipologia_id smallint, p_attivo boolean)
IS 'Builder dei pgTAP: ammette (p_attivo true, il default) o spegne un tipo di listino per un''utility dal verbo config.fn_imposta_tipo_listino_utility, da un SUPER_ADMIN di fixture (dbops.fn_pgtap_entra_come_super_admin), e rimette il contesto di prima, anche in errore (dbops.fn_pgtap_rimetti_contesto). Risultato quello del verbo, l''id della riga di config.listini_tipologie_utilities; un rifiuto del verbo arriva al test com''è. Il primo ingresso da SUPER_ADMIN della transazione crea una persona e rimette i vincoli IMMEDIATE: un test con dei differiti aperti e un SUPER_ADMIN suo chiama il verbo dal suo contesto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
