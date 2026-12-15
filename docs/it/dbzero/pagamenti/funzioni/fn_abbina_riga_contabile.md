{% include-markdown "it/dbzero/pagamenti/manual/fn_abbina_riga_contabile.md" %}
# ⚙️ Funzione `fn_abbina_riga_contabile`

```sql
CREATE FUNCTION fn_abbina_riga_contabile(p_contabile_riga_id bigint, p_fattura_id bigint, p_scadenza_id bigint, p_forzata boolean, p_motivo_forzatura text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_abbina_riga_contabile(p_contabile_riga_id bigint, p_fattura_id bigint, p_scadenza_id bigint DEFAULT NULL::bigint, p_forzata boolean DEFAULT false, p_motivo_forzatura text DEFAULT NULL::text)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «questa riga e' di questa fattura». Ritorna l'id.
DECLARE
    v_utente   config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_riga     pagamenti.vendite_contabili_righe%ROWTYPE;
    v_cliente  pagamenti.vendite_contabili_righe.billing_account_id%TYPE;
    v_motivo   pagamenti.vendite_contabili_righe.motivo_forzatura%TYPE
                   := NULLIF(btrim(p_motivo_forzatura), '');
    v_stato_id pagamenti.vendite_contabili_righe_stati.id%TYPE;
    -- NUDO di proposito: i motivi della check, non una colonna.
    v_motivi   jsonb;
BEGIN
    -- 0) Il permesso, lo stesso dei verbi della distinta, e le GUC delle porte
    --    «GUC + proprietario» spente.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_abbina_riga_contabile');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    -- 1) Li produce solo un chiamante rotto.
    IF num_nulls(p_fattura_id) = 1
       OR (num_nulls(v_motivo) = 0 AND p_forzata IS NOT TRUE) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_abbina_riga_contabile',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                               'fattura_id',        p_fattura_id,
                               'forzata',           p_forzata),
            NULL::uuid,
            'pagamenti.fn_abbina_riga_contabile',
            'serve la fattura, e il motivo vuole la forzatura');
    END IF;

    -- 2) La riga, bloccata e nel perimetro, e se si lavora.
    v_riga := pagamenti.fn_prendi_riga_contabile(
                  v_utente, p_contabile_riga_id, 'pagamenti.fn_abbina_riga_contabile');

    v_motivi := script.fn_check_riga_contabile_lavorabile(v_riga.id);
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'database', 'pagamenti.fn_abbina_riga_contabile',
        v_motivi,
        NULL,
        NULL::uuid,
        jsonb_build_object(
            'contabile_id', v_riga.contabile_id,
            'reason',       v_motivi -> 0 ->> 'reason'));

    -- 3) La fattura, nel perimetro, e il suo cliente.
    v_cliente := pagamenti.fn_get_cliente_fattura_da_abbinare(
                     v_utente, p_fattura_id, 'pagamenti.fn_abbina_riga_contabile');

    SELECT s.id INTO v_stato_id
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.codice_interno = 'ABBINATA'
       AND s.attivo IS TRUE;

    IF v_stato_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_abbina_riga_contabile',
            'E_CONTABILE_STATO_NON_CONFIGURATO',
            jsonb_build_object('codice_interno', 'ABBINATA',
                               'catalogo', 'vendite_contabili_righe_stati'),
            NULL::uuid,
            'ABBINATA');
    END IF;

    -- 4) Destinazione e stato insieme. Passaggio, rata e capienza li
    --    giudicano i trigger della tabella.
    UPDATE pagamenti.vendite_contabili_righe cr
       SET fattura_id         = p_fattura_id,
           billing_account_id = v_cliente,
           scadenza_id        = p_scadenza_id,
           forzata            = COALESCE(p_forzata, false),
           motivo_forzatura   = v_motivo,
           stato_id           = v_stato_id
     WHERE cr.id = v_riga.id;

    RETURN v_riga.id;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_abbina_riga_contabile(p_contabile_riga_id bigint, p_fattura_id bigint, p_scadenza_id bigint, p_forzata boolean, p_motivo_forzatura text)
IS 'VERBO: il gesto «questa riga e'' di questa fattura», e se serve di una sua rata. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO). Scrive insieme la destinazione e lo stato ABBINATA. Il cliente non si riceve: e'' quello della fattura, che deve esserci ed essere nel perimetro (E_FATTURA_NON_TROVATA); riabbinare lo rilegge. p_forzata e p_motivo_forzatura valgono per questa chiamata: riabbinare senza ridichiarare la forzatura la toglie, e la capienza si chiede di nuovo (E_RIGA_CONTABILE_CAPIENZA_SUPERATA, sulla rata o sul documento). Senza fattura, o con un motivo senza la forzatura, e'' E_PAGAMENTI_CHIAMATA_NON_VALIDA. La riga inesistente, eliminata o fuori perimetro risponde E_RIGA_CONTABILE_NON_TROVATA; se non si lavora il verbo solleva il primo motivo di script.fn_check_riga_contabile_lavorabile: le righe prodotte dal sistema (fondo fattura, rimborso, compensazione) non si abbinano a mano. Vale anche sotto una distinta validata: e'' una decisione, non un cambio del contenuto. Ritorna l''id. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
