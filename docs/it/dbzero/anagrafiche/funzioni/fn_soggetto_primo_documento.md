{% include-markdown "it/dbzero/anagrafiche/manual/fn_soggetto_primo_documento.md" %}
# ⚙️ Funzione `fn_soggetto_primo_documento`

```sql
CREATE FUNCTION fn_soggetto_primo_documento(p_soggetto_id uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_soggetto_primo_documento(p_soggetto_id uuid)
 RETURNS character varying
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
    -- Scopo: il primo tipo di documento in cui il soggetto compare, in ogni
    --   azienda: la stessa ricerca della gemella, sopra la row security.
    SELECT anagrafiche.fn_soggetto_primo_documento_visibile(p_soggetto_id)
$function$

COMMENT ON FUNCTION anagrafiche.fn_soggetto_primo_documento(p_soggetto_id uuid)
IS 'Il codice (config.sorgenti.codice_interno) del primo tipo di documento in cui il soggetto compare, in qualunque ruolo e in ogni azienda, o NULL se non compare in nessuno. La ricerca è quella di anagrafiche.fn_soggetto_primo_documento_visibile, letta da SECURITY DEFINER sopra la row security: riceve solo il soggetto e risponde solo il codice di un tipo, mai un id. ⚠️ Il tipo può essere di un documento che chi agisce non vede: chi lo mette in un motivo lo passa da script.fn_motivo_fuori_perimetro, come fa anagrafiche.fn_check_cambio_natura_soggetto. Soggetto NULL: E_PARAMETRO_INVALIDO.';
```

</div>

---
{% include-markdown "signature-core.md" %}
