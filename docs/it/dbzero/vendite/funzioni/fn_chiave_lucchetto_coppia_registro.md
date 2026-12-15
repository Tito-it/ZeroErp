{% include-markdown "it/dbzero/vendite/manual/fn_chiave_lucchetto_coppia_registro.md" %}
# ⚙️ Funzione `fn_chiave_lucchetto_coppia_registro`

```sql
CREATE FUNCTION fn_chiave_lucchetto_coppia_registro(p_emittente_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_chiave_lucchetto_coppia_registro(p_emittente_soggetto_ruolo_id bigint)
 RETURNS bigint
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    SELECT pg_catalog.hashtextextended(
               'vendite.coppia_registro_fattura:' || p_emittente_soggetto_ruolo_id::text, 0);
$function$

COMMENT ON FUNCTION vendite.fn_chiave_lucchetto_coppia_registro(p_emittente_soggetto_ruolo_id bigint)
IS 'La chiave del lucchetto di transazione (pg_advisory_xact_lock) dei registri di un emittente: chi cambia quali
coppie (tipo documento, natura) coprono i suoi registri si mette in fila. Sede unica: lo prendono
vendite.trgfn_tipi_doc_fiscale_registri_guard_coppia_unica e
vendite.trgfn_registri_fatturazione_guard_coppia_unica prima di cercare l''occupante con
vendite.fn_registro_che_copre_coppia. Un emittente NULL da'' NULL (nessun lucchetto). Resta eseguibile dall''app:
e'' un calcolo che non legge tabelle, e lo chiamano guard che girano come chi scrive.';
```

</div>

---
{% include-markdown "signature-core.md" %}
