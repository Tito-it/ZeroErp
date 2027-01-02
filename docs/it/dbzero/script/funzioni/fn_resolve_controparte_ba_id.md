{% include-markdown "it/dbzero/script/manual/fn_resolve_controparte_ba_id.md" %}
# ⚙️ Funzione `fn_resolve_controparte_ba_id`

```sql
CREATE FUNCTION fn_resolve_controparte_ba_id(p_modo text, p_valore bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_resolve_controparte_ba_id(p_modo text, p_valore bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER COST 5000
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
    v_ba_id anagrafiche.billing_account.id%TYPE;
BEGIN
    -- Il conto del documento raggiunto da p_valore secondo p_modo, se il
    --   documento e' fra quelli che la veste CLIENTE legge; altrimenti
    --   NULL, come per il riferimento che non porta a nessuno.
    --   Quali documenti legge il cliente lo dicono
    --   script.fn_scope_fattura_letta_dal_cliente e
    --   script.fn_scope_ordine_letto_dal_cliente: qui non si riscrive.
    --   Di chi e' il conto lo giudica la policy, con
    --   script.fn_scope_ba_perimetro.
    IF p_valore IS NULL THEN
        RETURN NULL;
    END IF;

    IF p_modo = 'fattura' THEN
        SELECT f.billing_account_id
          INTO v_ba_id
          FROM vendite.fatture f
         WHERE f.id = p_valore
           AND script.fn_scope_fattura_letta_dal_cliente(f.id);

    ELSIF p_modo = 'fattura_sdi' THEN
        -- L'invio SDI e' della sua fattura.
        SELECT f.billing_account_id
          INTO v_ba_id
          FROM vendite.fatture_sdi s
          JOIN vendite.fatture f
            ON f.id = s.fattura_id
         WHERE s.id = p_valore
           AND script.fn_scope_fattura_letta_dal_cliente(f.id);

    ELSIF p_modo = 'ordine' THEN
        SELECT o.billing_account_id
          INTO v_ba_id
          FROM vendite.ordini o
         WHERE o.id = p_valore
           AND script.fn_scope_ordine_letto_dal_cliente(o.stato_doc_ordine_id);

    ELSIF p_modo = 'ordine_riga' THEN
        -- La riga e' del suo ordine.
        SELECT o.billing_account_id
          INTO v_ba_id
          FROM vendite.ordini_righe r
          JOIN vendite.ordini o
            ON o.id = r.ordine_id
         WHERE r.id = p_valore
           AND script.fn_scope_ordine_letto_dal_cliente(o.stato_doc_ordine_id);

    ELSE
        -- ⛔ Non si restituisce NULL: un errore di battitura in una
        --    policy la chiuderebbe in silenzio.
        PERFORM script.fn_log_and_raise_error(
            'database',
            'script.fn_resolve_controparte_ba_id',
            'E_PARAMETRO_INVALIDO',
            jsonb_build_object(
                'detail', 'Modo di risoluzione sconosciuto',
                'modo',   p_modo,
                'valore', p_valore
            ),
            NULL::uuid,
            format(
                'il modo di risoluzione del conto «%s» non esiste: '
                'sono ammessi fattura, fattura_sdi, ordine e ordine_riga',
                p_modo
            )
        );
    END IF;

    RETURN v_ba_id;
END
$function$

COMMENT ON FUNCTION script.fn_resolve_controparte_ba_id(p_modo text, p_valore bigint)
IS 'Il conto (anagrafiche.billing_account) di un documento del cliente, raggiunto da p_valore secondo p_modo, se il documento e'' fra quelli che la veste CLIENTE legge; altrimenti NULL, come per il riferimento che non porta a nessuno. Modi: fattura (il conto della fattura), fattura_sdi (quello della sua fattura), ordine (il conto dell''ordine), ordine_riga (quello del suo ordine). Quali documenti il cliente legge lo dicono script.fn_scope_fattura_letta_dal_cliente (la fattura inviata) e script.fn_scope_ordine_letto_dal_cliente (l''ordine fuori dallo stato iniziale): cosi'' ogni policy di una tabella figlia, e lo smistatore delle note, nascondono le righe di un documento che il cliente non legge senza ripetere la regola. Un modo sconosciuto solleva E_PARAMETRO_INVALIDO, non risponde NULL. Le righe che portano il conto in colonna non passano di qui: la policy della testata chiede la regola del documento accanto al perimetro. SECURITY DEFINER del proprietario: le catene passano da tabelle sotto RLS, e lette dalla policy di una figlia rieseguirebbero per ogni riga la policy della testata. Di chi e'' il conto lo giudica la policy, con script.fn_scope_ba_perimetro. search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
