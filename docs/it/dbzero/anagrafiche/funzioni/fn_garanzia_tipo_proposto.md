{% include-markdown "it/dbzero/anagrafiche/manual/fn_garanzia_tipo_proposto.md" %}
# ⚙️ Funzione `fn_garanzia_tipo_proposto`

```sql
CREATE FUNCTION fn_garanzia_tipo_proposto(p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_garanzia_tipo_proposto(p_chi text DEFAULT NULL::text)
 RETURNS character varying
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_codice  config.parameters.default_value%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il codice_interno del tipo di garanzia che vale alla
    --   nascita del cliente quando chi lo crea non lo dice.
    --   p_chi: chi lo chiede, per il livello «function» della
    --   cascata e per il log.
    --
    -- Regole:
    --   - il tipo proposto e' un DATO (GARANZIA_TIPO_PROPOSTO),
    --     mai una costante nel codice;
    --   - e' una PROPOSTA: cascata degli override col contesto
    --     della SESSIONE;
    --   - fail-loud su due guasti: assente o vuoto (il BB
    --     script.fn_parametro_obbligatorio_di_sessione), codice
    --     senza tipo. Mai un ripiego. Spento o ritirato: lo
    --     giudicano i require della FK di
    --     anagrafiche.clienti.garanzia_tipo.
    -- =========================================================
    -- 1) Assente o vuoto: E_CONFIG_MANCANTE dal BB.
    v_codice := script.fn_parametro_obbligatorio_di_sessione('GARANZIA_TIPO_PROPOSTO', p_chi);

    -- 2) Nessun tipo. ⭐ Rete: il registro
    --    config.parameter_fk_surrogate lo rifiuta gia' alla
    --    scrittura; qui arriva un codice scritto col registro
    --    spento, o un tipo tolto dopo.
    IF NOT EXISTS (SELECT 1
                     FROM config.tipi_garanzia t
                    WHERE t.codice_interno = v_codice) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_garanzia_tipo_proposto', 'E_DEFAULT_ERRATO',
            jsonb_build_object('tabella', 'config.tipi_garanzia',
                               'parametro', 'GARANZIA_TIPO_PROPOSTO',
                               'valore', v_codice,
                               'chi', p_chi),
            NULL::uuid,
            'config.tipi_garanzia', 'GARANZIA_TIPO_PROPOSTO', v_codice);
    END IF;

    RETURN v_codice;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_garanzia_tipo_proposto(p_chi text)
IS 'Il codice_interno di config.tipi_garanzia che vale alla nascita del cliente quando chi lo crea non dice il tipo di garanzia: lo chiama il DEFAULT di anagrafiche.clienti.garanzia_tipo. Legge config.parameters.GARANZIA_TIPO_PROPOSTO da script.fn_parametro_obbligatorio_di_sessione, cioe'' con la cascata degli override e il contesto della SESSIONE: utente, gruppi, emittente attivo, funzione (p_chi), default. E'' una PROPOSTA, l''override e'' legittimo. Valida e non ripiega: assente o vuoto E_CONFIG_MANCANTE (dal BB), codice senza tipo E_DEFAULT_ERRATO; il registro config.parameter_fk_surrogate rifiuta gia'' alla scrittura un codice che non e'' un tipo. Spento o ritirato lo giudicano i require della FK. Gemella di script.fn_tipo_contatto_proposto_id.';
```

</div>

---
{% include-markdown "signature-core.md" %}
