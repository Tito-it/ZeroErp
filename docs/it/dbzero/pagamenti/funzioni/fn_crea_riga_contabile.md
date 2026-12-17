{% include-markdown "it/dbzero/pagamenti/manual/fn_crea_riga_contabile.md" %}
# ⚙️ Funzione `fn_crea_riga_contabile`

```sql
CREATE FUNCTION fn_crea_riga_contabile(p_contabile_id bigint, p_dati jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_crea_riga_contabile(p_contabile_id bigint, p_dati jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «aggiungi una riga» dell'operatore. Ritorna l'id.
DECLARE
    v_utente   config.user_emittenti_fiscali.auth_user_id%TYPE;
    -- NUDO di proposito: nomi di colonna, nessuna colonna di cui sia il riflesso.
    v_ammesse  text[] := ARRAY['importo', 'riferimento_ente', 'data_pagamento',
                               'data_valuta', 'data_operazione', 'motivo_sospeso',
                               'fattura_id', 'scadenza_id', 'forzata', 'motivo_forzatura'];
    -- NUDO di proposito: i campi ricevuti, senza quelli vuoti.
    v_dati     jsonb;
    v_codice   pagamenti.vendite_contabili.codice%TYPE;
    v_origine  pagamenti.vendite_contabili.origine%TYPE;
    v_fattura  pagamenti.vendite_contabili_righe.fattura_id%TYPE;
    v_cliente  pagamenti.vendite_contabili_righe.billing_account_id%TYPE;
    v_forzata  pagamenti.vendite_contabili_righe.forzata%TYPE;
    v_stato    pagamenti.vendite_contabili_righe_stati.codice_interno%TYPE;
    v_stato_id pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_trovata  boolean;  -- FOUND: nessuna colonna
BEGIN
    -- 0) Il permesso, lo stesso dei verbi della distinta, e le GUC delle porte
    --    «GUC + proprietario» spente.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_crea_riga_contabile');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    -- 1) I campi: solo quelli che l'operatore compila. Un campo vuoto vale
    --    come un campo non mandato, e cosi' un motivo di soli spazi.
    PERFORM script.fn_guard_campi_ammessi(
        p_dati, v_ammesse,
        'database', 'pagamenti.fn_crea_riga_contabile',
        jsonb_build_object('contabile_id', p_contabile_id));

    v_dati    := script.fn_togli_chiavi_null(
                     p_dati || jsonb_build_object(
                         'motivo_forzatura',
                         NULLIF(btrim(p_dati ->> 'motivo_forzatura'), '')));
    v_fattura := (v_dati ->> 'fattura_id')::bigint;
    v_forzata := COALESCE((v_dati ->> 'forzata')::boolean, false);

    IF NOT v_dati ? 'importo' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_crea_riga_contabile',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'importo'),
            NULL::uuid,
            'pagamenti.fn_crea_riga_contabile',
            'l''importo e'' obbligatorio');
    END IF;

    -- Rata e forzatura parlano della fattura: senza, non hanno niente a cui
    -- riferirsi. E un motivo senza la forzatura spiega un gesto mai fatto.
    IF (v_fattura IS NULL AND (v_dati ? 'scadenza_id' OR v_forzata))
       OR (v_dati ? 'motivo_forzatura' AND v_forzata IS NOT TRUE) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_crea_riga_contabile',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('dati', p_dati),
            NULL::uuid,
            'pagamenti.fn_crea_riga_contabile',
            'la rata e la forzatura vogliono la fattura, il motivo vuole la forzatura');
    END IF;

    -- 2) La distinta, bloccata, nel perimetro di chi agisce: «non esiste» e
    --    «non e' tua» rispondono uguale.
    SELECT c.codice, c.origine
      INTO v_codice, v_origine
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
            'database', 'pagamenti.fn_crea_riga_contabile',
            'E_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_id', p_contabile_id),
            NULL::uuid,
            COALESCE(p_contabile_id::text, '(nessuna)'));
    END IF;

    -- 3) Si digita solo in una distinta compilata a mano. Che sia ancora in
    --    bozza lo dicono i guard della tabella, coi loro codici.
    IF v_origine IS DISTINCT FROM 'MANUALE' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_crea_riga_contabile',
            'E_RIGA_CONTABILE_DISTINTA_NON_MANUALE',
            jsonb_build_object('contabile_id', p_contabile_id,
                               'codice',       v_codice,
                               'origine',      v_origine),
            NULL::uuid,
            v_codice,
            CASE v_origine
                WHEN 'AUTOMATICA' THEN 'arrivata da un file'
                WHEN 'GENERATA'   THEN 'prodotta dal sistema'
                ELSE v_origine
            END);
    END IF;

    -- 4) La destinazione decide lo stato, e il cliente e' quello della fattura.
    IF v_fattura IS NOT NULL THEN
        v_stato   := 'ABBINATA';
        v_cliente := pagamenti.fn_get_cliente_fattura_da_abbinare(
                         v_utente, v_fattura, 'pagamenti.fn_crea_riga_contabile');
        v_dati    := v_dati || jsonb_build_object('billing_account_id', v_cliente);
    ELSE
        v_stato   := 'DA_ABBINARE';
    END IF;

    SELECT s.id INTO v_stato_id
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.codice_interno = v_stato
       AND s.attivo IS TRUE;

    IF v_stato_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_crea_riga_contabile',
            'E_CONTABILE_STATO_NON_CONFIGURATO',
            jsonb_build_object('codice_interno', v_stato,
                               'catalogo', 'vendite_contabili_righe_stati'),
            NULL::uuid,
            v_stato);
    END IF;

    -- 5) La riga. Rata, capienza, distinta ferma e perimetro li giudicano i
    --    trigger della tabella.
    RETURN (script.fn_scrivi_riga_da_jsonb(
                'pagamenti.vendite_contabili_righe'::regclass,
                v_dati || jsonb_build_object('contabile_id', p_contabile_id,
                                             'stato_id',     v_stato_id)) ->> 'id')::bigint;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_crea_riga_contabile(p_contabile_id bigint, p_dati jsonb)
IS 'VERBO: il gesto «aggiungi una riga» a una distinta contabile. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO). In p_dati i campi che l''operatore compila: importo (obbligatorio), riferimento_ente, data_pagamento, data_valuta, data_operazione, motivo_sospeso e, se la sa, la destinazione: fattura_id, scadenza_id, forzata, motivo_forzatura. Un campo diverso e'' E_CAMPO_NON_AMMESSO, uno nullo vale come non mandato, e cosi'' un motivo_forzatura vuoto; la rata o la forzatura senza la fattura, o il motivo senza la forzatura, sono E_PAGAMENTI_CHIAMATA_NON_VALIDA. Lo stato non si riceve: con la fattura la riga nasce ABBINATA, senza nasce DA_ABBINARE. Il cliente non si riceve: e'' quello della fattura, che deve esserci ed essere nel perimetro (E_FATTURA_NON_TROVATA). La distinta inesistente o fuori perimetro risponde E_CONTABILE_NON_TROVATA; una distinta non compilata a mano E_RIGA_CONTABILE_DISTINTA_NON_MANUALE, perche'' le sue righe le scrive chi la produce. Il resto lo dicono i trigger della tabella: distinta validata o finale, rata di un''altra fattura, capienza (forzabile). Ritorna l''id della riga. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
