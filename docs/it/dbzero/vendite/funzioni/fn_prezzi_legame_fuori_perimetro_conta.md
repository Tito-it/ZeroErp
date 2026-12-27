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
    -- Scopo: quanti prezzi del legame oltre la data chi agisce non legge. Per
    --   differenza: chi legge che cosa lo decide solo
    --   vendite.fn_prezzi_legame_oltre_la_fine.
    SELECT ((SELECT count(*)
               FROM vendite.listini_righe_componenti lrc
              WHERE lrc.articolo_componente_id = p_articolo_componente_id
                AND p_valido_al IS NOT NULL
                AND COALESCE(lrc.valido_al, 'infinity'::date) > p_valido_al)
            - (SELECT count(*)
                 FROM vendite.fn_prezzi_legame_oltre_la_fine(p_articolo_componente_id, p_valido_al)))::integer
$function$

COMMENT ON FUNCTION vendite.fn_prezzi_legame_fuori_perimetro_conta(p_articolo_componente_id uuid, p_valido_al date)
IS 'Quanti prezzi bundle del legame di distinta vanno oltre la data p_valido_al in listini che chi agisce non legge: tutti, meno le righe di vendite.fn_prezzi_legame_oltre_la_fine, che decide chi legge che cosa. Al SUPER_ADMIN risponde 0. p_valido_al NULL: 0. ⚠️ Il numero non si mostra a chi agisce: chi lo mette in un motivo lo passa da script.fn_motivo_fuori_perimetro, come fa script.fn_check_legame_distinta_chiudibile. SECURITY DEFINER: la distinta è comune a tutte le aziende, i listini no.';
```

</div>

---
{% include-markdown "signature-core.md" %}
