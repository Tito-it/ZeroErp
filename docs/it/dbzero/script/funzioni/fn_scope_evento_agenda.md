{% include-markdown "it/dbzero/script/manual/fn_scope_evento_agenda.md" %}
# ⚙️ Funzione `fn_scope_evento_agenda`

```sql
CREATE FUNCTION fn_scope_evento_agenda(p_proprietario_id integer, p_visibilita text, p_emittente_soggetto_ruolo_id bigint, p_unita_organizzativa_id integer, p_auth_user_id integer, p_uo_ids integer[], p_perimetro bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_evento_agenda(p_proprietario_id integer, p_visibilita text, p_emittente_soggetto_ruolo_id bigint, p_unita_organizzativa_id integer, p_auth_user_id integer, p_uo_ids integer[], p_perimetro bigint[])
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- Scopo: chi guarda puo' leggere l'evento? Il proprietario sempre, con
    --   ogni azienda scelta; gli altri solo se e' di REPARTO, di un reparto
    --   loro o sopra il loro, e di un'azienda del loro perimetro. Mai NULL.
    SELECT coalesce(p_proprietario_id = p_auth_user_id, false)
        OR (coalesce(p_visibilita = 'REPARTO', false)
            AND coalesce(p_unita_organizzativa_id = ANY (p_uo_ids), false)
            AND script.fn_scope_ef_perimetro(p_perimetro, p_emittente_soggetto_ruolo_id))
$function$

COMMENT ON FUNCTION script.fn_scope_evento_agenda(p_proprietario_id integer, p_visibilita text, p_emittente_soggetto_ruolo_id bigint, p_unita_organizzativa_id integer, p_auth_user_id integer, p_uo_ids integer[], p_perimetro bigint[])
IS 'Funzione di scope della policy di pratiche.eventi_agenda. Passa chi ha creato l''evento, qualunque azienda abbia scelto; passa un altro se l''evento e'' REPARTO, il reparto dell''evento e'' fra i suoi (p_uo_ids: il suo e quelli sopra, script.fn_get_uo_superiori_ids_for_user) e l''azienda sta nel suo perimetro (script.fn_scope_ef_perimetro; azienda e perimetro come ruoli, script.fn_get_emittenti_scope_sr_ids). Il SUPER_ADMIN non ha un trattamento suo: un evento PERSONALE di un altro non lo legge. Non risponde mai NULL. Pura: chi guarda lo passa la policy, in sottoquery calcolate una volta per istruzione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
