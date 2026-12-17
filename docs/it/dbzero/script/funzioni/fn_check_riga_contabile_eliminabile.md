{% include-markdown "it/dbzero/script/manual/fn_check_riga_contabile_eliminabile.md" %}
# ⚙️ Funzione `fn_check_riga_contabile_eliminabile`

```sql
CREATE FUNCTION fn_check_riga_contabile_eliminabile(p_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_riga_contabile_eliminabile(p_riga_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: elencare i motivi che impediscono di ELIMINARE una riga
--        contabile — cioe' portarla ad attivo = false, o cancellarla.
--        Funzione PURA (fn_check_*): nessuna scrittura, nessun raise
--        di dominio (salvo i due guard di chiamata).
-- Consumatori: pagamenti.trgfn_vendite_contabili_righe_guard_contenuto
--        (solleva il codice del PRIMO motivo, su UPDATE OF attivo e su
--        DELETE) e il backend sul dettaglio di una riga.
-- Ritorna: [] se la riga si puo' eliminare — la distinta e' MANUALE e
--        in BOZZA — altrimenti array ORDINATO di
--        {codice, reason, reason_key, dettaglio, valori}.
-- ⭐ Rev 2026-10-21: i MOTIVI stanno in
--    script.fn_check_riga_contabile_eliminabile_su_distinta, che li
--    giudica sulla testata. Qui resta la LETTURA sotto row security e
--    i due guard di chiamata. Le LISTE chiamano direttamente la meta'
--    con la testata che hanno gia' letto: chiamare questa per riga
--    ricalcolerebbe il perimetro per riga (linee-guida-sql §13.2).
DECLARE
    -- NUDO di proposito: l'array dei motivi non riflette nessuna colonna.
    v_motivi    jsonb := '[]'::jsonb;
    v_contabile pagamenti.vendite_contabili%ROWTYPE;
BEGIN
    -- ⛔ Guard di PARAMETRO, e solleva: un id assente o <= 0 non lo
    --    produce nessuna interfaccia — e' il chiamante a essere rotto.
    --    TECNICO, e non E_PARAMETRO_INVALIDO, che e' un debito e non
    --    una sede (AGENTS.md).
    IF p_riga_id IS NULL OR p_riga_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_check_riga_contabile_eliminabile',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_riga_id',
                               'valore',    p_riga_id),
            NULL::uuid,
            'script.fn_check_riga_contabile_eliminabile',
            'identificativo della riga contabile non valido');
    END IF;

    -- La testata della riga, in una lettura sola. ⚠️ Sotto la row
    -- security: una riga si vede anche dalla sua fattura, e chi la
    -- vede cosi' non vede la testata. «Non trovata» qui vuol dire
    -- «non esiste», «non e' tua» oppure «la distinta non e' tua», e
    -- le risposte devono restare indistinguibili.
    SELECT c.*
      INTO v_contabile
      FROM pagamenti.vendite_contabili_righe r
      JOIN pagamenti.vendite_contabili c ON c.id = r.contabile_id
     WHERE r.id = p_riga_id;

    -- ⛔ Non si risponde [] su una riga che non si legge: sarebbe
    --    «si puo' eliminare» detto di una cosa che non si vede, cioe'
    --    un fail-open silenzioso. Stesso codice del mirror del
    --    movimento, stessa frase, classe NON_TROVATO.
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_check_riga_contabile_eliminabile',
            'E_RIGA_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_riga_id', p_riga_id),
            NULL::uuid,
            p_riga_id::text);
    END IF;

    v_motivi := script.fn_check_riga_contabile_eliminabile_su_distinta(v_contabile);

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_riga_contabile_eliminabile(p_riga_id bigint)
IS 'Pure check: i motivi che impediscono di eliminare una riga contabile, cioe'' portarla ad attivo = false o cancellarla. Ritorna [] se si puo'' (la distinta e'' MANUALE e in BOZZA), altrimenti un array ORDINATO di {codice, reason, reason_key, dettaglio, valori}; l''ordine e'' il contratto. Legge la riga e la sua distinta e delega: i motivi, tutti sulla distinta, stanno in script.fn_check_riga_contabile_eliminabile_su_distinta. La chiamano pagamenti.trgfn_vendite_contabili_righe_guard_contenuto, che solleva il primo motivo, e il backend sul dettaglio di una riga. Le liste chiamano la seconda, con la distinta che hanno gia'' letto: questa, riga per riga, ricalcolerebbe ogni volta il perimetro. INVOKER, legge sotto la row security di chi chiama: se la riga o la sua distinta non si leggono solleva E_RIGA_CONTABILE_NON_TROVATA, perche'' rispondere [] vorrebbe dire «si puo'' eliminare». Vale anche per chi vede la riga solo dalla fattura, e quindi non ne vede la distinta. Un id nullo o non positivo e'' E_PAGAMENTI_CHIAMATA_NON_VALIDA (TECNICO).';
```

</div>

---
{% include-markdown "signature-core.md" %}
