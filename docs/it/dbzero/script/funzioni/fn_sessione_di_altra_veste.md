{% include-markdown "it/dbzero/script/manual/fn_sessione_di_altra_veste.md" %}
# ⚙️ Funzione `fn_sessione_di_altra_veste`

```sql
CREATE FUNCTION fn_sessione_di_altra_veste(p_veste config.ruolo_applicativo, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_sessione_di_altra_veste(p_veste config.ruolo_applicativo, p_chi text DEFAULT NULL::text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_veste anagrafiche.identita_digitali.ruolo_applicativo%TYPE;
BEGIN
    -- Scopo: la sessione dichiara una veste diversa da p_veste?
    --   Senza veste (processi, pgTAP, psql) la risposta e' no: la domanda
    --   esclude le sessioni di un'altra veste, non pretende quella chiesta.
    IF p_veste IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            COALESCE(p_chi, 'script.fn_sessione_di_altra_veste'),
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('campo', 'p_veste'),
            NULL::uuid,
            COALESCE(p_chi, 'script.fn_sessione_di_altra_veste'),
            'la veste da confrontare e'' obbligatoria');
    END IF;

    v_veste := script.fn_ruolo_applicativo_di_sessione(
                   COALESCE(p_chi, 'script.fn_sessione_di_altra_veste'));

    RETURN v_veste IS NOT NULL AND v_veste <> p_veste;
END;
$function$

COMMENT ON FUNCTION script.fn_sessione_di_altra_veste(p_veste config.ruolo_applicativo, p_chi text)
IS 'BB: vero se la sessione dichiara una veste diversa da p_veste; falso se dichiara quella, e falso anche senza veste (processi, pgTAP, psql). È la domanda dei permessi, che ricevono l''utente come parametro e rispondono per la credenziale fuori da una richiesta; non è il cancello delle policy, che pretende la veste e senza veste resta chiuso. La veste si legge da script.fn_ruolo_applicativo_di_sessione: un valore fuori dall''enum dà E_SCRIPT_CHIAMATA_NON_VALIDA, e lo stesso codice un p_veste NULL. p_chi: chi legge, per il log e per la frase. La leggono script.fn_is_super_admin, script.fn_operatore_nel_contesto e i verbi che vogliono una sessione di operatore: pratiche.fn_invia_richiesta_amministratore e pratiche.fn_salva_evento_agenda. plpgsql, STABLE, INVOKER, non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
