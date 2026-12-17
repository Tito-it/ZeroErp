{% include-markdown "it/dbzero/pagamenti/manual/fn_prendi_riga_contabile.md" %}
# ⚙️ Funzione `fn_prendi_riga_contabile`

```sql
CREATE FUNCTION fn_prendi_riga_contabile(p_utente integer, p_contabile_riga_id bigint, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_prendi_riga_contabile(p_utente integer, p_contabile_riga_id bigint, p_chi text)
 RETURNS pagamenti.vendite_contabili_righe
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: la riga contabile su cui un verbo sta per scrivere, bloccata con la
--   sua distinta e nel perimetro di chi agisce.
-- ⚠️ Prima la testata, poi la riga: l'ordine del nucleo della registrazione
--    (pagamenti.fn_registra_distinta_interna). L'inverso si incrocerebbe con
--    chi sta registrando.
-- ⭐ «Non esiste», «e' stata eliminata» e «non e' tua» rispondono uguale.
DECLARE
    v_contabile_id pagamenti.vendite_contabili_righe.contabile_id%TYPE;
    v_riga         pagamenti.vendite_contabili_righe%ROWTYPE;
BEGIN
    SELECT cr.contabile_id
      INTO v_contabile_id
      FROM pagamenti.vendite_contabili_righe cr
     WHERE cr.id = p_contabile_riga_id;

    PERFORM 1
       FROM pagamenti.vendite_contabili c
      WHERE c.id = v_contabile_id
        FOR UPDATE;

    SELECT cr.*
      INTO v_riga
      FROM pagamenti.vendite_contabili_righe cr
     WHERE cr.id = p_contabile_riga_id
       AND cr.contabile_id = v_contabile_id
       AND cr.attivo IS TRUE
       FOR UPDATE;

    IF v_riga.id IS NULL
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              p_utente,
              script.fn_resolve_emittente_fiscale_id('contabile', v_contabile_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi,
            'E_RIGA_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_riga_id', p_contabile_riga_id),
            NULL::uuid,
            COALESCE(p_contabile_riga_id::text, '(nessuna)'));
    END IF;

    RETURN v_riga;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_prendi_riga_contabile(p_utente integer, p_contabile_riga_id bigint, p_chi text)
IS 'Building block dei verbi che scrivono una riga contabile esistente: la rende bloccata fino alla fine della transazione, dopo aver bloccato la sua distinta (testata, poi riga: l''ordine della registrazione), se e'' attiva e se la distinta e'' nel perimetro di p_utente. Altrimenti E_RIGA_CONTABILE_NON_TROVATA, uguale per la riga inesistente, eliminata o di un''altra azienda; p_chi e'' il verbo che chiama, per il log. La usano pagamenti.fn_modifica_riga_contabile, pagamenti.fn_abbina_riga_contabile, pagamenti.fn_cambia_stato_riga_contabile, pagamenti.fn_elimina_riga_contabile. Se la riga si lavora lo dice script.fn_check_riga_contabile_lavorabile, che il verbo chiama dopo. INVOKER, riservata al proprietario: gira coi diritti del verbo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
