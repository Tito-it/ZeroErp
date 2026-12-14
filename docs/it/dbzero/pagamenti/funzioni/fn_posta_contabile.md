{% include-markdown "it/dbzero/pagamenti/manual/fn_posta_contabile.md" %}
# ⚙️ Funzione `fn_posta_contabile`

```sql
CREATE FUNCTION fn_posta_contabile(p_contabile_id bigint, p_righe_abbinate integer, p_totale_abbinate numeric, p_righe_sospese integer, p_totale_sospese numeric)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_posta_contabile(p_contabile_id bigint, p_righe_abbinate integer, p_totale_abbinate numeric, p_righe_sospese integer, p_totale_sospese numeric)
 RETURNS TABLE(movimenti_creati integer, righe_postate integer, righe_da_attribuire integer, righe_scartate integer, totale_postato numeric, totale_da_attribuire numeric, esito text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il VERBO della registrazione di una distinta contabile.
--   Fa la porta — permesso, GUC, dichiarazione, perimetro — e affida
--   il lavoro al nucleo pagamenti.fn_registra_distinta_interna.
DECLARE
    v_utente  config.user_emittenti_fiscali.auth_user_id%TYPE;
    -- NUDO di proposito: l'esito di un EXISTS, non una colonna.
    v_trovata boolean;
BEGIN
    -- =========================================================
    -- 0) IL PERMESSO, prima di ogni altra cosa
    --    Registrare crea i movimenti, ed e' irreversibile.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_posta_contabile');
    PERFORM script.fn_guard_azione(v_utente, 'registra_distinta');

    -- Le GUC che dentro un verbo DEFINER aprirebbero una porta «GUC +
    -- proprietario» si spengono all'ingresso: il DELETE delle righe
    -- contabili, il reset del lotto.
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    -- =========================================================
    -- 1) GUARD DI PARAMETRO
    --    La dichiarazione e' obbligatoria (Q13 (a)): chi registra
    --    dice che cosa ha visto — righe e totale delle abbinate,
    --    righe e totale delle sospese (Q26 (a)). Con la quadratura
    --    del totale, le due coppie fissano dove va tutto il denaro.
    --    Un valore mancante lo produce solo un chiamante rotto.
    -- =========================================================
    IF p_contabile_id IS NULL OR p_contabile_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_posta_contabile',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_contabile_id', 'valore', p_contabile_id),
            NULL::uuid,
            'pagamenti.fn_posta_contabile',
            'p_contabile_id obbligatorio e maggiore di zero');
    END IF;

    IF num_nulls(p_righe_abbinate, p_totale_abbinate,
                 p_righe_sospese, p_totale_sospese) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_posta_contabile',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'p_righe_abbinate',  p_righe_abbinate,
                'p_totale_abbinate', p_totale_abbinate,
                'p_righe_sospese',   p_righe_sospese,
                'p_totale_sospese',  p_totale_sospese),
            NULL::uuid,
            'pagamenti.fn_posta_contabile',
            'la dichiarazione e'' obbligatoria: righe e totale delle abbinate, righe e totale delle sospese');
    END IF;

    -- =========================================================
    -- 2) IL PERIMETRO, sulla distinta
    --    Fuori dal perimetro la distinta «non c'e'», come
    --    un'inesistente. Il lucchetto lo prende il nucleo.
    -- =========================================================
    v_trovata := EXISTS (SELECT 1 FROM pagamenti.vendite_contabili c
                          WHERE c.id = p_contabile_id);

    IF NOT v_trovata
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              v_utente,
              script.fn_resolve_emittente_fiscale_id('contabile', p_contabile_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_posta_contabile',
            'E_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_id', p_contabile_id),
            NULL::uuid,
            p_contabile_id::text);
    END IF;

    -- =========================================================
    -- 3) IL LAVORO: il nucleo, con la dichiarazione
    -- =========================================================
    RETURN QUERY
    SELECT r.movimenti_creati, r.righe_postate, r.righe_da_attribuire,
           r.righe_scartate, r.totale_postato, r.totale_da_attribuire, r.esito
      FROM pagamenti.fn_registra_distinta_interna(
               p_contabile_id,
               p_righe_abbinate, p_totale_abbinate,
               p_righe_sospese,  p_totale_sospese) r;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_posta_contabile(p_contabile_id bigint, p_righe_abbinate integer, p_totale_abbinate numeric, p_righe_sospese integer, p_totale_sospese numeric)
IS 'VERBO della registrazione di una distinta contabile. Prima riga script.fn_guard_azione(utente, registra_distinta): senza, o senza utente, E_PERMESSO_NEGATO. Poi le GUC delle porte «GUC + proprietario» spente, la dichiarazione e il perimetro sulla distinta: fuori perimetro risponde come inesistente (E_CONTABILE_NON_TROVATA). La dichiarazione di chi registra e'' obbligatoria e sono due coppie: righe e totale delle abbinate (vanno alla fattura), righe e totale delle sospese (diventano denaro da attribuire); un valore mancante e'' E_PAGAMENTI_CHIAMATA_NON_VALIDA. Il lavoro lo fa il nucleo pagamenti.fn_registra_distinta_interna: lucchetto su testata e righe, stato is_registrabile, righe tutte lavorate e quadratura, confronto con la dichiarazione prima di scrivere (E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE), un movimento per ogni riga abbinata o sospesa, ogni riga nel suo stato alla registrazione (POSTATA, DA_ATTRIBUIRE), e la chiusura della distinta, sempre, anche a zero movimenti. Ritorna movimenti_creati, righe_postate, righe_da_attribuire, righe_scartate, totale_postato, totale_da_attribuire, esito (POSTATA o NULLA_DA_POSTARE). SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
