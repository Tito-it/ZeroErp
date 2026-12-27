{% include-markdown "it/dbzero/script/manual/fn_guard_ruolo_in_perimetro.md" %}
# ⚙️ Funzione `fn_guard_ruolo_in_perimetro`

```sql
CREATE FUNCTION fn_guard_ruolo_in_perimetro(p_soggetto_ruolo_id bigint, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_guard_ruolo_in_perimetro(p_soggetto_ruolo_id bigint, p_chi text)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- Scopo: fermare chi cerca un dato del ruolo che non puo' vedere, prima
    --   che un ripiego gli dia il dato del soggetto.
    -- Dove la row security non filtra (il proprietario, una SECURITY DEFINER)
    --   i figli del ruolo si leggono tutti: non c'e' niente da confondere.
    IF row_security_active('anagrafiche.indirizzi'::regclass)
       AND NOT script.fn_ruolo_in_perimetro(p_soggetto_ruolo_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'script', p_chi, 'E_SOGGETTO_RUOLO_NON_TROVATO',
            jsonb_build_object('campo', 'soggetto_ruolo_id',
                               'soggetto_ruolo_id', p_soggetto_ruolo_id,
                               'motivo', 'FUORI_PERIMETRO'),
            NULL::uuid,
            p_soggetto_ruolo_id::text);
    END IF;
END;
$function$

COMMENT ON FUNCTION script.fn_guard_ruolo_in_perimetro(p_soggetto_ruolo_id bigint, p_chi text)
IS 'Rifiuta con E_SOGGETTO_RUOLO_NON_TROVATO il soggetto-ruolo che la sessione non vede (script.fn_ruolo_in_perimetro): la stessa risposta di un ruolo che non esiste. La chiamano, prima di cercare, i risolutori che dal ruolo ripiegano sul soggetto (script.fn_trova_indirizzo, script.fn_get_contatti, script.fn_get_conto_bancario_predefinito): senza, un ruolo nascosto sembrerebbe un ruolo senza dati, e il ripiego darebbe quelli del soggetto in silenzio. Tace dove la row security non filtra chi esegue: il proprietario e le SECURITY DEFINER leggono i figli del ruolo per intero. p_chi: il nome di chi chiama, per il diario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
