# ⚙️ Funzione `fn_prenota_fatture_distinta`

```sql
CREATE FUNCTION fn_prenota_fatture_distinta(p_contabile_id bigint, p_fattura_ids bigint[])
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_prenota_fatture_distinta(p_contabile_id bigint, p_fattura_ids bigint[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: mettere in fila, prima di un giro di righe sulla stessa distinta,
--   tutte le fatture che il giro tocchera'. Non scrive niente.
-- ⚠️ Vale nella transazione del giro: chiamata fuori, i lucchetti si
--   rilasciano subito e non protegge nessuno.
DECLARE
    v_utente  config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_trovata boolean;  -- FOUND: nessuna colonna
BEGIN
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_prenota_fatture_distinta');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    -- 1) La distinta per prima, come i verbi della riga: distinta, poi
    --    fatture. «Non esiste» e «non e' tua» rispondono uguale.
    PERFORM 1
       FROM pagamenti.vendite_contabili c
      WHERE c.id = p_contabile_id
        FOR UPDATE;
    v_trovata := FOUND;

    IF NOT v_trovata
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              v_utente,
              script.fn_resolve_emittente_fiscale_id('contabile', p_contabile_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_prenota_fatture_distinta',
            'E_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_id', p_contabile_id),
            NULL::uuid,
            COALESCE(p_contabile_id::text, '(nessuna)'));
    END IF;

    -- 2) Le fatture, tutte insieme. Una fuori perimetro si salta in
    --    silenzio: il rifiuto lo da' il verbo della sua riga, e bloccare
    --    il documento di un altro non e' un diritto di chi chiama.
    PERFORM pagamenti.fn_prendi_lucchetti_fatture(ARRAY(
        SELECT f.id
          FROM vendite.fatture f
         WHERE f.id = ANY (p_fattura_ids)
           AND script.fn_check_user_emittente_scope(
                   v_utente,
                   script.fn_resolve_emittente_fiscale_id('fattura', f.id)) IS TRUE));
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_prenota_fatture_distinta(p_contabile_id bigint, p_fattura_ids bigint[])
IS 'Prende, fino alla fine della transazione, la distinta e i lucchetti di tutte le fatture che un giro di righe tocchera'': si chiama una volta, prima del giro e nella stessa transazione. Serve a chi crea piu'' righe insieme: i verbi della riga prendono un lucchetto alla volta, e due giri con le stesse fatture in ordine diverso si fermerebbero a vicenda. Non scrive niente e non giudica le righe. In prima riga script.fn_guard_livello_area con TUTTO sull''area pagamenti (E_PERMESSO_NEGATO); la distinta inesistente o fuori perimetro e'' E_CONTABILE_NON_TROVATA. Prende prima la distinta e poi le fatture, l''ordine di pagamenti.fn_crea_riga_contabile. Una fattura inesistente o fuori perimetro si salta in silenzio: il rifiuto lo da'' il verbo della sua riga. Elenco vuoto o NULL: blocca la sola distinta. SECURITY DEFINER: e'' la porta dell''app su pagamenti.fn_prendi_lucchetti_fatture, che e'' riservata.';
```

</div>

---
{% include-markdown "signature-core.md" %}
