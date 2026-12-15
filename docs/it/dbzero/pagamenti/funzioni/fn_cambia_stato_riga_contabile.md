{% include-markdown "it/dbzero/pagamenti/manual/fn_cambia_stato_riga_contabile.md" %}
# ⚙️ Funzione `fn_cambia_stato_riga_contabile`

```sql
CREATE FUNCTION fn_cambia_stato_riga_contabile(p_contabile_riga_id bigint, p_stato text, p_motivo text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_cambia_stato_riga_contabile(p_contabile_riga_id bigint, p_stato text, p_motivo text DEFAULT NULL::text)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: i gesti «sospendi», «scarta», «riprendi», «riporta da abbinare».
--   Lo stato voluto arriva per codice_interno. Ritorna l'id.
DECLARE
    v_utente      config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_riga        pagamenti.vendite_contabili_righe%ROWTYPE;
    v_stato_id    pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_abbinamento pagamenti.vendite_contabili_righe_stati.richiede_abbinamento%TYPE;
    v_movimento   pagamenti.vendite_contabili_righe_stati.ha_movimento%TYPE;
    -- NUDO di proposito: i motivi della check, non una colonna.
    v_motivi      jsonb;
BEGIN
    -- 0) Il permesso, lo stesso dei verbi della distinta, e le GUC delle porte
    --    «GUC + proprietario» spente.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_cambia_stato_riga_contabile');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    -- 1) Lo stato voluto. Uno che il catalogo non ha, o spento, lo produce
    --    solo un chiamante rotto; cosi' uno che non si chiede da qui.
    SELECT s.id, s.richiede_abbinamento, s.ha_movimento
      INTO v_stato_id, v_abbinamento, v_movimento
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.codice_interno = p_stato
       AND s.attivo IS TRUE;

    IF v_stato_id IS NULL OR v_abbinamento IS TRUE OR v_movimento IS TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_cambia_stato_riga_contabile',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                               'parametro', 'p_stato', 'valore', p_stato),
            NULL::uuid,
            'pagamenti.fn_cambia_stato_riga_contabile',
            'p_stato: si abbina con pagamenti.fn_abbina_riga_contabile, gli stati col movimento li scrive la registrazione');
    END IF;

    -- 2) La riga, bloccata e nel perimetro, e se si lavora.
    v_riga := pagamenti.fn_prendi_riga_contabile(
                  v_utente, p_contabile_riga_id, 'pagamenti.fn_cambia_stato_riga_contabile');

    v_motivi := script.fn_check_riga_contabile_lavorabile(v_riga.id);
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'database', 'pagamenti.fn_cambia_stato_riga_contabile',
        v_motivi,
        NULL,
        NULL::uuid,
        jsonb_build_object(
            'contabile_id', v_riga.contabile_id,
            'reason',       v_motivi -> 0 ->> 'reason'));

    -- 3) Il passaggio lo giudica la matrice. Fuori da ABBINATA non c'e' una
    --    forzatura; il cliente e' quello che la fattura ha adesso.
    UPDATE pagamenti.vendite_contabili_righe cr
       SET stato_id           = v_stato_id,
           motivo_sospeso     = COALESCE(NULLIF(btrim(p_motivo), ''), cr.motivo_sospeso),
           forzata            = false,
           motivo_forzatura   = NULL,
           billing_account_id = CASE
               WHEN cr.fattura_id IS NULL THEN cr.billing_account_id
               ELSE (SELECT f.billing_account_id
                       FROM vendite.fatture f
                      WHERE f.id = cr.fattura_id)
           END
     WHERE cr.id = v_riga.id;

    RETURN v_riga.id;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_cambia_stato_riga_contabile(p_contabile_riga_id bigint, p_stato text, p_motivo text)
IS 'VERBO: le decisioni su una riga contabile che non sono l''abbinamento: sospendi, scarta, riprendi, riporta da abbinare. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO). p_stato e'' il codice_interno dello stato voluto. Non si chiedono qui uno stato che pretende l''abbinamento (ABBINATA: pagamenti.fn_abbina_riga_contabile) ne'' uno stato con movimento (POSTATA, DA_ATTRIBUIRE: li scrive la registrazione), ne'' uno che il catalogo non ha: E_PAGAMENTI_CHIAMATA_NON_VALIDA. p_motivo, se c''e'', si scrive in motivo_sospeso insieme allo stato; se manca, quello di prima resta. La forzatura cade. La fattura resta come proposta, e il cliente si rilegge da lei. Se il passaggio e'' ammesso lo dice la matrice (E_RIGA_CONTABILE_TRANSIZIONE_NON_AMMESSA). La riga inesistente, eliminata o fuori perimetro risponde E_RIGA_CONTABILE_NON_TROVATA; se non si lavora il verbo solleva il primo motivo di script.fn_check_riga_contabile_lavorabile. Vale anche sotto una distinta validata. Ritorna l''id. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
