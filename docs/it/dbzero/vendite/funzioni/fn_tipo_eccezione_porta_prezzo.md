{% include-markdown "it/dbzero/vendite/manual/fn_tipo_eccezione_porta_prezzo.md" %}
# ⚙️ Funzione `fn_tipo_eccezione_porta_prezzo`

```sql
CREATE FUNCTION fn_tipo_eccezione_porta_prezzo(p_tipo_eccezione vendite.tipo_eccezione_contratto)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_tipo_eccezione_porta_prezzo(p_tipo_eccezione vendite.tipo_eccezione_contratto)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- OVERRIDE e AGGIUNTA: il prezzo e' scritto sulla riga.
    -- ADESIONE: lo da' il listino. ESCLUSIONE: l'articolo non si vende.
    SELECT p_tipo_eccezione IN ('OVERRIDE', 'AGGIUNTA');
$function$

COMMENT ON FUNCTION vendite.fn_tipo_eccezione_porta_prezzo(p_tipo_eccezione vendite.tipo_eccezione_contratto)
IS 'Building block: true se il tipo di eccezione di una riga di contratto o di offerta porta un prezzo proprio (OVERRIDE, AGGIUNTA); false se non lo porta (ADESIONE, che lo prende dal listino; ESCLUSIONE, che non si vende; e ogni tipo nuovo finche'' non lo si aggiunge qui); NULL su tipo NULL. Un kit senza prezzo proprio non ha componenti sul documento, perche'' il prezzo del kit e'' la somma dei suoi componenti. Lettori: vendite.trgfn_componenti_guard_riga_con_prezzo, vendite.fn_contratto_riga_componenti_init, vendite.fn_offerta_eccezione_componenti_init, script.fn_check_offerta_kit_con_componenti. I CHECK chk_contrighe_prezzo_per_tipo_eccezione e chk_offerte_eccezioni_prezzo_per_tipo_eccezione tengono lo stesso elenco come rete. IMMUTABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
