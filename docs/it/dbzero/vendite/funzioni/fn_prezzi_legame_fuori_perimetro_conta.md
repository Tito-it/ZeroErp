{% include-markdown "it/dbzero/vendite/manual/fn_prezzi_legame_fuori_perimetro_conta.md" %}
# ⚙️ Funzione `fn_prezzi_legame_fuori_perimetro_conta`

```sql
CREATE FUNCTION fn_prezzi_legame_fuori_perimetro_conta(p_articolo_componente_id uuid, p_valido_al date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_prezzi_legame_fuori_perimetro_conta(p_articolo_componente_id uuid, p_valido_al date)
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: quanti prezzi del legame oltre la data stanno in listini fuori dal
    --   perimetro di chi agisce. Le righe nel perimetro le da'
    --   vendite.fn_prezzi_legame_oltre_la_fine, con la stessa condizione.
    SELECT count(*)::integer
      FROM vendite.listini_righe_componenti lrc
     WHERE lrc.articolo_componente_id = p_articolo_componente_id
       AND p_valido_al IS NOT NULL
       AND COALESCE(lrc.valido_al, 'infinity'::date) > p_valido_al
       AND NOT script.fn_scope_ef_via(
                   script.fn_utente_di_sessione('vendite.fn_prezzi_legame_fuori_perimetro_conta'),
                   'listino_versione', lrc.listino_versione_id)
$function$

COMMENT ON FUNCTION vendite.fn_prezzi_legame_fuori_perimetro_conta(p_articolo_componente_id uuid, p_valido_al date)
IS 'Quanti prezzi bundle del legame di distinta vanno oltre la data p_valido_al in listini fuori dal perimetro di chi agisce (script.fn_scope_ef_via, modo listino_versione). Il complemento di vendite.fn_prezzi_legame_oltre_la_fine, che rende le righe nel perimetro. p_valido_al NULL: 0. ⚠️ Il numero non si mostra a chi agisce: chi lo mette in un motivo lo passa da script.fn_motivo_fuori_perimetro, come fa script.fn_check_legame_distinta_chiudibile. SECURITY DEFINER: la distinta è comune a tutte le aziende, i listini no.';
```

</div>

---
{% include-markdown "signature-core.md" %}
