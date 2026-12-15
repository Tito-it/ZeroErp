{% include-markdown "it/dbzero/pagamenti/manual/fn_modifica_riga_contabile.md" %}
# ⚙️ Funzione `fn_modifica_riga_contabile`

```sql
CREATE FUNCTION fn_modifica_riga_contabile(p_contabile_riga_id bigint, p_dati jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_modifica_riga_contabile(p_contabile_riga_id bigint, p_dati jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «correggi la riga» dell'operatore: il delta p_dati sui
--   fatti. Ritorna l'id.
DECLARE
    v_utente   config.user_emittenti_fiscali.auth_user_id%TYPE;
    -- NUDO di proposito: nomi di colonna, nessuna colonna di cui sia il riflesso.
    v_ammesse  text[] := ARRAY['importo', 'riferimento_ente', 'data_pagamento',
                               'data_valuta', 'data_operazione', 'motivo_sospeso',
                               'forzata', 'motivo_forzatura'];
    v_riga     pagamenti.vendite_contabili_righe%ROWTYPE;
    v_forzata  pagamenti.vendite_contabili_righe.forzata%TYPE;
    v_abbinata pagamenti.vendite_contabili_righe_stati.richiede_abbinamento%TYPE;
    -- NUDI di proposito: i motivi della check e il delta da scrivere.
    v_motivi   jsonb;
    v_dati     jsonb := p_dati;
BEGIN
    -- 0) Il permesso, lo stesso dei verbi della distinta, e le GUC delle porte
    --    «GUC + proprietario» spente.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_modifica_riga_contabile');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    -- 1) I campi: solo i fatti, e la forzatura di questa scrittura.
    PERFORM script.fn_guard_campi_ammessi(
        p_dati, v_ammesse,
        'database', 'pagamenti.fn_modifica_riga_contabile',
        jsonb_build_object('contabile_riga_id', p_contabile_riga_id));

    -- 2) La riga, bloccata e nel perimetro, e se i suoi fatti si correggono.
    v_riga := pagamenti.fn_prendi_riga_contabile(
                  v_utente, p_contabile_riga_id, 'pagamenti.fn_modifica_riga_contabile');

    v_motivi := script.fn_check_riga_contabile_modificabile(v_riga.id);
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'database', 'pagamenti.fn_modifica_riga_contabile',
        v_motivi,
        NULL,
        NULL::uuid,
        jsonb_build_object(
            'contabile_id', v_riga.contabile_id,
            'reason',       v_motivi -> 0 ->> 'reason'));

    -- 3) La forzatura. Dichiarata, vale per questa scrittura; non dichiarata,
    --    resta solo se l'importo e' quello su cui era stata data.
    v_forzata := COALESCE((p_dati ->> 'forzata')::boolean, false);

    SELECT s.richiede_abbinamento INTO v_abbinata
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.id = v_riga.stato_id;

    IF (v_forzata AND v_abbinata IS NOT TRUE)
       OR (NULLIF(btrim(p_dati ->> 'motivo_forzatura'), '') IS NOT NULL
           AND v_forzata IS NOT TRUE) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_modifica_riga_contabile',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('contabile_riga_id', v_riga.id, 'dati', p_dati),
            NULL::uuid,
            'pagamenti.fn_modifica_riga_contabile',
            'si forza solo una riga abbinata, e il motivo vuole la forzatura');
    END IF;

    IF p_dati ? 'forzata'
       OR (p_dati ? 'importo'
           AND (p_dati ->> 'importo')::numeric IS DISTINCT FROM v_riga.importo) THEN
        v_dati := v_dati || jsonb_build_object(
                      'forzata',          v_forzata,
                      'motivo_forzatura', NULLIF(btrim(p_dati ->> 'motivo_forzatura'), ''));
    ELSE
        v_dati := v_dati - 'motivo_forzatura';
    END IF;

    -- 4) Il delta. La capienza e il perimetro li giudicano i trigger della
    --    tabella.
    PERFORM script.fn_scrivi_riga_da_jsonb(
                'pagamenti.vendite_contabili_righe'::regclass, v_dati,
                jsonb_build_object('id', v_riga.id));

    RETURN v_riga.id;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_modifica_riga_contabile(p_contabile_riga_id bigint, p_dati jsonb)
IS 'VERBO: il gesto «correggi la riga» di una distinta contabile. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO). In p_dati il delta sui fatti: importo, riferimento_ente, data_pagamento, data_valuta, data_operazione, motivo_sospeso; le colonne assenti restano, una diversa e'' E_CAMPO_NON_AMMESSO. La destinazione non si corregge qui: e'' una decisione, pagamenti.fn_abbina_riga_contabile. forzata e motivo_forzatura valgono per questa scrittura: se l''importo cambia e la forzatura non si ridichiara, quella di prima cade e la capienza si chiede di nuovo (E_RIGA_CONTABILE_CAPIENZA_SUPERATA). Forzare una riga non abbinata, o dare un motivo senza la forzatura (uno vuoto vale come non mandato), e'' E_PAGAMENTI_CHIAMATA_NON_VALIDA. La riga inesistente, eliminata o fuori perimetro risponde E_RIGA_CONTABILE_NON_TROVATA; se i fatti non si correggono il verbo solleva il primo motivo di script.fn_check_riga_contabile_modificabile: distinta registrata, annullata, prodotta dal sistema, arrivata da un file (E_RIGA_CONTABILE_DISTINTA_NON_MANUALE) o validata (E_RIGA_CONTABILE_DISTINTA_VALIDATA). Il motivo di una sospensione, dove i fatti sono fermi, si cambia con pagamenti.fn_cambia_stato_riga_contabile. Ritorna l''id. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
