{% include-markdown "it/dbzero/script/manual/fn_guard_azienda_di_lavoro.md" %}
# ⚙️ Funzione `fn_guard_azienda_di_lavoro`

```sql
CREATE FUNCTION fn_guard_azienda_di_lavoro(p_porta text, p_tabella text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_guard_azienda_di_lavoro(p_porta text, p_tabella text)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_auth_user_id anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_azienda      anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: l'azienda per cui nasce una riga che e' di
    --   un'azienda: quella di lavoro di chi agisce.
    -- Regole:
    --   - la dice script.fn_resolve_emittente_for_user;
    --   - nessuna sessione, o nessuna azienda di lavoro:
    --     E_EMITTENTE_NON_RISOLTO. La predefinita
    --     dell'installazione non e' l'azienda di nessuno.
    -- p_porta e p_tabella (schema.tabella) sono nomi per il
    --   log: nessuna colonna dietro.
    -- =========================================================
    v_auth_user_id := script.fn_utente_di_sessione(p_porta);
    IF v_auth_user_id IS NOT NULL THEN
        SELECT ef.soggetto_ruolo_id
          INTO v_azienda
          FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.id = script.fn_resolve_emittente_for_user(v_auth_user_id);
    END IF;

    IF v_azienda IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            split_part(p_tabella, '.', 1), p_porta,
            'E_EMITTENTE_NON_RISOLTO',
            jsonb_build_object(
                'detail',       'chi crea la riga non ha un''azienda di lavoro: la riga e'' di un''azienda',
                'campo',        'emittente_soggetto_ruolo_id',
                'tabella',      p_tabella,
                'auth_user_id', v_auth_user_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN v_azienda;
END;
$function$

COMMENT ON FUNCTION script.fn_guard_azienda_di_lavoro(p_porta text, p_tabella text)
IS 'Building block dei verbi che creano una riga di un''azienda: rende l''azienda di lavoro di chi agisce (script.fn_resolve_emittente_for_user) come soggetto_ruolo_id dell''emittente. Nessuna sessione, o un utente senza azienda di lavoro (il super admin che non l''ha scelta): E_EMITTENTE_NON_RISOLTO, campo emittente_soggetto_ruolo_id. La predefinita dell''installazione non e'' un ripiego: per il billing account, che ce l''ha, c''e'' script.fn_get_ba_nuovo_emittente_sr_id. p_porta: il verbo che chiama, per il log. p_tabella: schema.tabella della riga che nasce. La chiamano anagrafiche.fn_crea_fornitore, anagrafiche.fn_crea_reseller, pratiche.fn_invia_richiesta_amministratore e pratiche.fn_salva_evento_agenda. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
