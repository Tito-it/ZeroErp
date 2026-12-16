{% include-markdown "it/dbzero/pagamenti/manual/fn_enti_incasso_colonne_ammesse.md" %}
# ⚙️ Funzione `fn_enti_incasso_colonne_ammesse`

```sql
CREATE FUNCTION fn_enti_incasso_colonne_ammesse(p_gesto text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_enti_incasso_colonne_ammesse(p_gesto text)
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- Scopo: le colonne di pagamenti.enti_incasso che una persona compila nel
    --   gesto (crea | modifica).
    CASE p_gesto
        WHEN 'crea' THEN
            RETURN ARRAY['codice', 'descrizione', 'tipo', 'centro_riscossione_id',
                         'soggetto_ruolo_id', 'soggetto_ruolo_conto_bancario_id',
                         'formato_flusso', 'regole_match', 'meta'];
        WHEN 'modifica' THEN
            RETURN ARRAY['codice', 'descrizione', 'tipo', 'centro_riscossione_id',
                         'soggetto_ruolo_id', 'soggetto_ruolo_conto_bancario_id',
                         'formato_flusso', 'regole_match', 'meta',
                         'attivo', 'obsoleto_dal'];
        ELSE
            PERFORM script.fn_log_and_raise_error(
                'database', 'pagamenti.fn_enti_incasso_colonne_ammesse',
                'E_SCRIPT_CHIAMATA_NON_VALIDA',
                jsonb_build_object('gesto', p_gesto),
                NULL::uuid,
                'pagamenti.fn_enti_incasso_colonne_ammesse',
                'il gesto non e'' crea o modifica');
    END CASE;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_enti_incasso_colonne_ammesse(p_gesto text)
IS 'Le colonne di pagamenti.enti_incasso che una persona compila nel gesto p_gesto (crea o modifica). La modifica ha in piu'' attivo e obsoleto_dal: un canale nasce acceso e non ritirato. L''azienda non e'' una colonna del form: viene dal conto. Sede unica della lista: la leggono i due verbi e il backend. Un gesto diverso: E_SCRIPT_CHIAMATA_NON_VALIDA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
