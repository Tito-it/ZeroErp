{% include-markdown "it/dbzero/script/manual/fn_tipo_contatto_proposto_id.md" %}
# ⚙️ Funzione `fn_tipo_contatto_proposto_id`

```sql
CREATE FUNCTION fn_tipo_contatto_proposto_id(p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_tipo_contatto_proposto_id(p_chi text DEFAULT NULL::text)
 RETURNS integer
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_codice  config.parameters.default_value%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   L'id del tipo di contatto che si propone quando chi crea un
    --   soggetto non lo dice. p_chi: chi lo chiede (il nome della
    --   funzione), per il livello «function» della cascata e per il log.
    --
    -- Regole:
    --   - il tipo proposto e' un DATO (TIPO_CONTATTO_PROPOSTO, il
    --     codice_interno del tipo), mai una costante nel codice ne'
    --     «il primo per id»;
    --   - e' una PROPOSTA, letta con la cascata degli override col
    --     contesto della SESSIONE;
    --   - fail-loud su due guasti: assente o vuoto (il BB
    --     script.fn_parametro_obbligatorio_di_sessione), codice
    --     senza tipo (il BB script.fn_parametro_riga_proposta_id).
    --     Mai un ripiego.
    -- =========================================================
    -- 1) Assente o vuoto: E_CONFIG_MANCANTE dal BB.
    v_codice := script.fn_parametro_obbligatorio_di_sessione('TIPO_CONTATTO_PROPOSTO', p_chi);

    -- 2) Nessun tipo: E_DEFAULT_ERRATO dal BB, sulla tabella che il
    --    registro dichiara.
    RETURN script.fn_parametro_riga_proposta_id(
               'TIPO_CONTATTO_PROPOSTO', v_codice, 'script.fn_tipo_contatto_proposto_id',
               jsonb_build_object('chi', p_chi));
END;
$function$

COMMENT ON FUNCTION script.fn_tipo_contatto_proposto_id(p_chi text)
IS 'BB: l''id di config.tipi_contatti che si propone quando chi crea un soggetto non dice il tipo del contatto di default. Legge config.parameters.TIPO_CONTATTO_PROPOSTO (il codice_interno del tipo) da script.fn_parametro_obbligatorio_di_sessione, cioe'' con la cascata degli override e il contesto della SESSIONE: utente, gruppi, emittente attivo, funzione (p_chi), default. E'' una PROPOSTA, l''override e'' legittimo. Valida e non ripiega: assente o vuoto E_CONFIG_MANCANTE, codice senza tipo E_DEFAULT_ERRATO da script.fn_parametro_riga_proposta_id, che cerca la riga dove il registro config.parameter_fk_surrogate dichiara; lo stesso registro rifiuta gia'' alla scrittura un codice che non e'' un tipo. Lettori: anagrafiche.fn_crea_soggetto_pf e _pg (col proprio nome come p_chi), script.fn_applica_crea_utente_tecnico. Gemello di script.fn_stato_proposto_id.';
```

</div>

---
{% include-markdown "signature-core.md" %}
