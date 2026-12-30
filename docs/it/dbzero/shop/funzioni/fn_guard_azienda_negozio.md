# ⚙️ Funzione `fn_guard_azienda_negozio`

```sql
CREATE FUNCTION fn_guard_azienda_negozio(p_utente integer, p_emittente_soggetto_ruolo_id bigint, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_guard_azienda_negozio(p_utente integer, p_emittente_soggetto_ruolo_id bigint, p_chi text)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- Scopo: la riga del negozio che l'operatore scrive e' di una sua
    --   azienda. La riga comune a tutte (azienda vuota) la scrive il solo
    --   super admin.
    IF p_emittente_soggetto_ruolo_id IS NULL THEN
        IF NOT script.fn_is_super_admin(p_utente) THEN
            PERFORM script.fn_log_and_raise_error(
                'shop', p_chi, 'E_MODIFICA_RISERVATA_AMMINISTRATORE',
                jsonb_build_object('campo', 'emittente_soggetto_ruolo_id',
                                   'detail', 'riga comune a tutte le aziende'),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;
    ELSIF NOT script.fn_scope_ef_perimetro(
                  script.fn_get_emittenti_scope_sr_ids(p_utente),
                  p_emittente_soggetto_ruolo_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', p_chi, 'E_SCOPE_EMITTENTE',
            jsonb_build_object('campo', 'emittente_soggetto_ruolo_id',
                               'auth_user_id', p_utente,
                               'emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id),
            NULL::uuid,
            format('utente %s, azienda %s', p_utente, p_emittente_soggetto_ruolo_id));
    END IF;
END;
$function$

COMMENT ON FUNCTION shop.fn_guard_azienda_negozio(p_utente integer, p_emittente_soggetto_ruolo_id bigint, p_chi text)
IS 'Guard dei verbi con cui un operatore scrive il negozio: l''azienda della riga e'' nel suo perimetro (script.fn_get_emittenti_scope_sr_ids, script.fn_scope_ef_perimetro, le stesse della lettura), altrimenti E_SCOPE_EMITTENTE. La riga comune a tutte le aziende (azienda vuota) la scrive il solo super admin (script.fn_is_super_admin): altrimenti E_MODIFICA_RISERVATA_AMMINISTRATORE. INVOKER: gira dentro i verbi SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
