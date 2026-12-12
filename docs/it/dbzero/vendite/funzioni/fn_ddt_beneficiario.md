{% include-markdown "it/dbzero/vendite/manual/fn_ddt_beneficiario.md" %}
# ⚙️ Funzione `fn_ddt_beneficiario`

```sql
CREATE FUNCTION fn_ddt_beneficiario(p_ddt vendite.ddt)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_ddt_beneficiario(p_ddt vendite.ddt)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: per chi esce la merce di questa bolla, cioe' di chi sono i blocchi
--   che l'uscita puo' attraversare e consumare.
-- Ritorna: il soggetto-ruolo del destinatario; NULL se la bolla trasferisce
--   la merce fra magazzini invece di consegnarla.
BEGIN
    IF vendite.fn_ddt_causale_magazzino(p_ddt) = 'TRASF_OUT' THEN
        RETURN NULL;
    END IF;
    RETURN p_ddt.destinatario_soggetto_ruolo_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_ddt_beneficiario(p_ddt vendite.ddt)
IS 'Per chi esce la merce di una bolla: il suo destinatario, nel suo ruolo. NULL per una bolla di trasferimento, che sposta la merce fra due magazzini e non la consegna. E'' il beneficiario con cui la check della merce (script.fn_check_ddt_merce) e il posting (vendite.fn_posta_ddt) leggono i blocchi: quelli del destinatario non fermano la bolla, e l''uscita li consuma. Prende la RIGA della bolla, non l''id.';
```

</div>

---
{% include-markdown "signature-core.md" %}
