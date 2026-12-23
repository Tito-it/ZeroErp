{% include-markdown "it/dbzero/script/manual/fn_motivo_delegato.md" %}
# ⚙️ Funzione `fn_motivo_delegato`

```sql
CREATE FUNCTION fn_motivo_delegato(p_motivo jsonb, p_etichetta jsonb, p_dettaglio jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_motivo_delegato(p_motivo jsonb, p_etichetta jsonb, p_dettaglio jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT
         CASE
             WHEN (p_motivo IS NOT NULL) THEN jsonb_build_object('codice', COALESCE((p_etichetta ->> 'codice'::text), (p_motivo ->> 'codice'::text)), 'reason', (p_etichetta ->> 'reason'::text), 'reason_key', (p_etichetta ->> 'reason_key'::text), 'dettaglio', ((COALESCE((p_motivo -> 'dettaglio'::text), '{}'::jsonb) || COALESCE(p_dettaglio, '{}'::jsonb)) || jsonb_build_object('riga_reason', (p_motivo ->> 'reason'::text), 'riga_reason_key', (p_motivo ->> 'reason_key'::text))), 'valori', COALESCE((p_motivo -> 'valori'::text), '[]'::jsonb))
             ELSE NULL::jsonb
         END AS "case";
END

COMMENT ON FUNCTION script.fn_motivo_delegato(p_motivo jsonb, p_etichetta jsonb, p_dettaglio jsonb)
IS 'Building block: il motivo di una check primitiva (p_motivo, un elemento dell''array di una fn_check_*) vestito da motivo del documento che la chiama. Il codice e i valori restano della primitiva, cosi'' la frase dell''errore e'' quella che darebbe lei; reason e reason_key vengono dall''etichetta (p_etichetta, un jsonb {reason, reason_key}), perche'' il pulsante parla del documento. Il dettaglio e'' quello della primitiva, poi le chiavi del documento (p_dettaglio), poi riga_reason e riga_reason_key, la reason e la chiave della primitiva: la traccia del motivo di partenza c''e'' sempre. Se l''etichetta porta un codice, vince sul codice della primitiva: e'' il motivo che ha una frase sua e tiene i valori della primitiva. Un motivo NULL torna NULL: il chiamante decide che cosa fare senza motivo. L''etichetta si scrive con jsonb_build_object(''reason'', ..., ''reason_key'', ...) e la chiave letterale, che scripts/check_i18n_keys.py ritrova nei locales. La chiamano script.fn_check_ddt_merce, fn_check_reso_merce, fn_check_reso_annullabile e fn_check_documento_interno_registrabile. SECURITY INVOKER, IMMUTABLE, BEGIN ATOMIC.';
```

</div>

---
{% include-markdown "signature-core.md" %}
