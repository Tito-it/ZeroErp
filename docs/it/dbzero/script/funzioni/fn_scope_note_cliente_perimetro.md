{% include-markdown "it/dbzero/script/manual/fn_scope_note_cliente_perimetro.md" %}
# ⚙️ Funzione `fn_scope_note_cliente_perimetro`

```sql
CREATE FUNCTION fn_scope_note_cliente_perimetro(p_perimetro bigint[], p_target_tipo character varying, p_target_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_note_cliente_perimetro(p_perimetro bigint[], p_target_tipo character varying, p_target_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- La nota e' di un conto della veste CLIENTE che guarda? Smista su
    --   target_tipo per il padre partizionato vendite.note. Il perimetro
    --   (i conti della veste) lo passa la policy, calcolato una volta per
    --   istruzione; per riga resta il conto della testata.
    -- ⛔ L'ELSE false e' la riga che conta: un target_tipo senza ramo
    --   rende quelle note INVISIBILI al cliente, non visibili.
    SELECT CASE p_target_tipo
        WHEN 'FATTURA'        THEN script.fn_scope_ba_perimetro(p_perimetro, script.fn_resolve_controparte_ba_id('fattura', p_target_id))
        WHEN 'ORDINE_VENDITA' THEN script.fn_scope_ba_perimetro(p_perimetro, script.fn_resolve_controparte_ba_id('ordine', p_target_id))
        ELSE false
    END
$function$

COMMENT ON FUNCTION script.fn_scope_note_cliente_perimetro(p_perimetro bigint[], p_target_tipo character varying, p_target_id bigint)
IS 'Smistatore di scope per il padre partizionato vendite.note, veste CLIENTE: la nota e'' di un conto della veste che guarda? Il perimetro (i conti della veste) lo passa la policy, calcolato una volta per istruzione da script.fn_get_identita_ba_perimetro; per riga resta il conto della testata, da script.fn_resolve_controparte_ba_id (FATTURA: modo fattura; ORDINE_VENDITA: modo ordine, gli stessi delle partizioni), confrontato da script.fn_scope_ba_perimetro. ELSE false: un target_tipo senza ramo rende quelle note invisibili al cliente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
