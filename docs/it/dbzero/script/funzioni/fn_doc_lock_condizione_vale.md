{% include-markdown "it/dbzero/script/manual/fn_doc_lock_condizione_vale.md" %}
# ⚙️ Funzione `fn_doc_lock_condizione_vale`

```sql
CREATE FUNCTION fn_doc_lock_condizione_vale(p_colonna text, p_vecchia jsonb, p_nuova jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_doc_lock_condizione_vale(p_colonna text, p_vecchia jsonb, p_nuova jsonb)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    -- Scopo: la regola di un lucchetto con condizione vale per questa
    --   scrittura? Si' se la colonna della condizione e' vera nella riga
    --   di prima o in quella dopo: chi la rende vera e chi la toglie
    --   passano dalla regola. Senza condizione (p_colonna NULL) la regola
    --   vale sempre.
    SELECT p_colonna IS NULL
        OR COALESCE((p_vecchia ->> p_colonna)::boolean, false)
        OR COALESCE((p_nuova   ->> p_colonna)::boolean, false);
$function$

COMMENT ON FUNCTION script.fn_doc_lock_condizione_vale(p_colonna text, p_vecchia jsonb, p_nuova jsonb)
IS 'La condizione di un lucchetto «si tocca solo in bozza» montato con una colonna booleana di condizione: la regola vale per la scrittura se la colonna è vera nella riga di prima (p_vecchia, NULL su INSERT) o in quella dopo (p_nuova, la riga che resta o che si toglie). Così una riga con la colonna falsa passa, ma non diventa vera e non si toglie quando è vera. p_colonna NULL: la regola vale sempre. La leggono i due lucchetti con condizione, vendite.trgfn_doc_righe_lock_fuori_bozza (argomento [7], dalla grammatica di script.fn_doc_lock_regola) e vendite.trgfn_fattura_satellite_guard_congelamento (argomento [2]), che controllano prima che la colonna esista sulla riga. Oggi la condizione è in_stampa delle note: fuori bozza (e sulla fattura congelata) le note da stampare sono ferme, quelle interne no.';
```

</div>

---
{% include-markdown "signature-core.md" %}
