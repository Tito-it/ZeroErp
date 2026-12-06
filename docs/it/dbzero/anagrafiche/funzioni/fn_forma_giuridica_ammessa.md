{% include-markdown "it/dbzero/anagrafiche/manual/fn_forma_giuridica_ammessa.md" %}
# ⚙️ Funzione `fn_forma_giuridica_ammessa`

```sql
CREATE FUNCTION fn_forma_giuridica_ammessa(p_forma_giuridica_id bigint, p_tipo_soggetto_dettaglio_id bigint, p_oggi date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_forma_giuridica_ammessa(p_forma_giuridica_id bigint, p_tipo_soggetto_dettaglio_id bigint, p_oggi date)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
    -- Riga attiva e valida oggi = ammessa; nessuna riga = no; NULL = no.
    SELECT EXISTS (
        SELECT 1
          FROM config.forme_giuridiche_tipi_soggetto_dettaglio m
         WHERE m.forma_giuridica_id         = p_forma_giuridica_id
           AND m.tipo_soggetto_dettaglio_id = p_tipo_soggetto_dettaglio_id
           AND m.attivo
           AND (m.valido_dal IS NULL OR m.valido_dal <= p_oggi)
           AND (m.valido_al  IS NULL OR m.valido_al  >= p_oggi)
    );
$function$

COMMENT ON FUNCTION anagrafiche.fn_forma_giuridica_ammessa(p_forma_giuridica_id bigint, p_tipo_soggetto_dettaglio_id bigint, p_oggi date)
IS 'La forma giuridica e'' ammessa dalla natura di dettaglio: true se esiste una riga attiva e valida al giorno dato (valido_dal, valido_al) di config.forme_giuridiche_tipi_soggetto_dettaglio per la coppia. Nessuna riga, forma NULL o natura NULL: false. Il giorno lo passa chi chiama (script.fn_giorno_operativo(now())). Sede unica della domanda: la chiamano anagrafiche.trgfn_dati_societari_guard_forma_giuridica e il guard al COMMIT sul cambio di natura, anagrafiche.trgfn_soggetti_guard_forma_giuridica_natura. STABLE, LANGUAGE sql, non STRICT.';
```

</div>

---
{% include-markdown "signature-core.md" %}
