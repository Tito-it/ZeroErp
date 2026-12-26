{% include-markdown "it/dbzero/script/manual/fn_check_lotto_riportabile_a_draft.md" %}
# ⚙️ Funzione `fn_check_lotto_riportabile_a_draft`

```sql
CREATE FUNCTION fn_check_lotto_riportabile_a_draft(p_lotto_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_lotto_riportabile_a_draft(p_lotto_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: elencare i motivi che impediscono il RITORNO IN BOZZA di
--   un lotto. Funzione PURA (fn_check_*): nessun raise di dominio,
--   nessuna scrittura. Consumatori: vendite.fn_riporta_lotto_a_draft
--   (che solleva il codice del primo motivo) e
--   script.fn_available_actions_lotto (che espone enabled + reasons).
-- Ritorna: [] se riportabile; altrimenti array ordinato di
--   {codice, reason, reason_key, dettaglio, valori}.
DECLARE
  v_motivi    jsonb := '[]'::jsonb;
  v_stato_cod   vendite.vw_lotti_fase.stato_codice_interno%TYPE;
  -- ⭐ rev 2026-09-09: il DERIVATO gia' fail-closed della sede unica, non piu'
  --   il flag grezzo con la COALESCE ricopiata qui sotto. La difesa e' scritta
  --   in un posto solo, e ha un NOME.
  v_pre_fiscale vendite.vw_lotti_fase.pre_fiscale%TYPE;
  v_trovato   boolean;
BEGIN
  -- Guard parametro (AGENTS.md).
  IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'script','fn_check_lotto_riportabile_a_draft','E_PARAMETRO_INVALIDO',
      jsonb_build_object('parametro','lotto_id','valore',p_lotto_id),
      NULL::uuid, 'lotto_id obbligatorio (>0)');
  END IF;

  -- ⭐ rev 2026-09-09 — SI LEGGE DALLA SEDE UNICA, vendite.vw_lotti_fase, che
  --   fa la stessa LEFT JOIN che stava qui: un lotto senza stato risolvibile
  --   ha comunque la sua riga e arriva al confronto.
  SELECT true, f.stato_codice_interno, f.pre_fiscale
    INTO v_trovato, v_stato_cod, v_pre_fiscale
    FROM vendite.vw_lotti_fase f
   WHERE f.lotto_id = p_lotto_id;

  IF NOT COALESCE(v_trovato, false) THEN
    PERFORM script.fn_log_and_raise_error(
      'script','fn_check_lotto_riportabile_a_draft','E_LOTTO_NON_TROVATO',
      jsonb_build_object('lotto_id',p_lotto_id),
      NULL::uuid, p_lotto_id::text);
  END IF;

  -- MOTIVO 1 — il lotto e' oltre il pre-fiscale.
  -- Oltre EMESSA c'e' la numerazione: il punto di non ritorno
  -- del documento fiscale, non una scelta di questa funzione.
  -- ⭐ LA SOGLIA E' UN DATO, non una lista scritta qui (D33).
  --    Fino al 2026-08-30 questa funzione portava la propria copia di
  --    `NOT IN ('DRAFT','EMESSA')`. Erano OTTO copie della stessa frase,
  --    e `config.stati_doc_fiscale.congela_fiscale` era nata (I10) proprio
  --    per toglierle: era stata collegata a un solo lettore.
  -- ⚠️ Il comportamento NON cambia: verificato che sui sei stati esistenti
  --    colonna e lista dicono la stessa cosa. Cambia la SEDE, cioe' quante
  --    cose vanno toccate il giorno che il confine si sposta - da otto a una.
  -- ⚠️ E il trattamento dello STATO MANCANTE resta identico a prima: e' una
  --    decisione di questa funzione, non della soglia.
  -- ⚠️ Il fail-closed non e' sparito: si e' SPOSTATO dentro `pre_fiscale`,
  --    che su uno stato non risolvibile vale FALSE. Il ritorno a bozza resta
  --    bloccato esattamente come prima — e la stessa decisione non e' piu'
  --    ricopiata in tre funzioni.
  IF NOT v_pre_fiscale THEN
    v_motivi := v_motivi || jsonb_build_object(
      'codice',     'E_LOTTO_NON_RIPORTABILE_A_DRAFT',
      'reason',     'STATO_NON_PRE_FISCALE',
      'reason_key', 'vendite.lotti.azione_reason.stato_non_pre_fiscale',
      'dettaglio',  COALESCE(v_stato_cod, '-'),
      'valori',     jsonb_build_array(COALESCE(v_stato_cod, '-')));
  END IF;

  -- MOTIVI 2-5 — sulle fatture del lotto: oltre il pre-fiscale, numerate,
  --   righe rettificate, plafond consumato. Sede unica, condivisa con la
  --   check sorella: qui resta solo il motivo sullo stato del lotto.
  v_motivi := v_motivi
            || script.fn_check_lotto_fatture_demolibili(p_lotto_id);

  RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_lotto_riportabile_a_draft(p_lotto_id bigint)
IS 'Funzione pura (fn_check_*): i motivi che impediscono il ritorno in bozza di un lotto. Ritorna [] se riportabile, altrimenti l''array ordinato di {codice, reason, reason_key, dettaglio, valori}. Motivo 1: il lotto e'' oltre il pre-fiscale (E_LOTTO_NON_RIPORTABILE_A_DRAFT, dettaglio e valore lo stato): oltre EMESSA c''e'' la numerazione, il punto di non ritorno del documento fiscale. La soglia e'' il derivato pre_fiscale di vendite.vw_lotti_fase, falso su uno stato che non si risolve. Seguono i motivi sulle fatture del lotto, da script.fn_check_lotto_fatture_demolibili: oltre il pre-fiscale, numerate, righe rettificate, plafond consumato, altri legami che fermano (non quelli delle fatture di vendite.fn_fatture_da_conservare, che si svuotano e non si cancellano). La leggono vendite.fn_riporta_lotto_a_draft, che solleva il primo motivo con script.fn_raise_primo_motivo_se_presente, e script.fn_available_actions_lotto, che espone enabled e reasons. Errori: E_PARAMETRO_INVALIDO su un id assente o non positivo, E_LOTTO_NON_TROVATO.';
```

</div>

---
{% include-markdown "signature-core.md" %}
