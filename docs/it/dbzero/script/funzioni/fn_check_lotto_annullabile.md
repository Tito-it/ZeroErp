{% include-markdown "it/dbzero/script/manual/fn_check_lotto_annullabile.md" %}
# ⚙️ Funzione `fn_check_lotto_annullabile`

```sql
CREATE FUNCTION fn_check_lotto_annullabile(p_lotto_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_lotto_annullabile(p_lotto_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: elencare i motivi che impediscono l'ANNULLAMENTO di un
--   lotto. Funzione PURA (fn_check_*): nessun raise di dominio,
--   nessuna scrittura. Consumatori: vendite.fn_annulla_lotto_da_draft
--   (che solleva il codice del primo motivo) e
--   script.fn_available_actions_lotto (che espone enabled + reasons).
-- Ritorna: [] se annullabile; altrimenti array ordinato di
--   {codice, reason, reason_key, dettaglio, valori}.
DECLARE
  v_motivi    jsonb := '[]'::jsonb;
  v_stato_cod vendite.vw_lotti_fase.stato_codice_interno%TYPE;
  v_trovato   boolean;
BEGIN
  -- Guard parametro (AGENTS.md).
  IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'script','fn_check_lotto_annullabile','E_PARAMETRO_INVALIDO',
      jsonb_build_object('parametro','lotto_id','valore',p_lotto_id),
      NULL::uuid, 'lotto_id obbligatorio (>0)');
  END IF;

  -- Stato corrente per CODICE: il codice_interno e' la chiave
  -- stabile, l'id no (lezione B-4).
  -- ⭐ rev 2026-09-09 — SI LEGGE DALLA SEDE UNICA, vendite.vw_lotti_fase.
  --   La vista fa la stessa LEFT JOIN che stava qui: un lotto senza stato
  --   risolvibile ha comunque la sua riga e arriva al confronto, quindi NON
  --   cambia nessuna decisione — cambia da dove si legge il fatto. Erano
  --   CINQUE letture uguali, e la quinta aveva scritto «vivo» come «non
  --   annullato».
  SELECT true, f.stato_codice_interno
    INTO v_trovato, v_stato_cod
    FROM vendite.vw_lotti_fase f
   WHERE f.lotto_id = p_lotto_id;

  IF NOT COALESCE(v_trovato, false) THEN
    PERFORM script.fn_log_and_raise_error(
      'script','fn_check_lotto_annullabile','E_LOTTO_NON_TROVATO',
      jsonb_build_object('lotto_id',p_lotto_id),
      NULL::uuid, p_lotto_id::text);
  END IF;

  -- MOTIVO 1 — il lotto non e' in bozza.
  -- L'annullamento e' terminale (ANNULLATA chiude il lotto e non
  -- si riapre): si concede solo prima che il lotto abbia
  -- prodotto qualcosa. Da EMESSA la strada e' «riporta in bozza».
  IF COALESCE(v_stato_cod, '') <> 'DRAFT' THEN
    v_motivi := v_motivi || jsonb_build_object(
      'codice',     'E_LOTTO_NON_ANNULLABILE',
      'reason',     'STATO_NON_DRAFT',
      'reason_key', 'vendite.lotti.azione_reason.stato_non_draft',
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

COMMENT ON FUNCTION script.fn_check_lotto_annullabile(p_lotto_id bigint)
IS 'Funzione pura (fn_check_*): i motivi che impediscono l''annullamento di un lotto. Ritorna [] se annullabile, altrimenti l''array ordinato di {codice, reason, reason_key, dettaglio, valori}. Motivo 1: il lotto non e'' in DRAFT (E_LOTTO_NON_ANNULLABILE, dettaglio e valore lo stato): ANNULLATA e'' terminale e non si riapre, e da EMESSA la via d''uscita e'' vendite.fn_riporta_lotto_a_draft. Seguono i motivi sulle fatture del lotto, da script.fn_check_lotto_fatture_demolibili: oltre il pre-fiscale, numerate, righe rettificate, plafond consumato, altri legami che fermano (non quelli delle fatture di vendite.fn_fatture_da_conservare, che si svuotano e non si cancellano). Il tipo di lotto non e'' un motivo: vale per MASSIVO e GIORNALIERO. Lo stato del lotto si legge da vendite.vw_lotti_fase. La leggono vendite.fn_annulla_lotto_da_draft, che solleva il primo motivo con script.fn_raise_primo_motivo_se_presente, e script.fn_available_actions_lotto, che espone enabled e reasons. Errori: E_PARAMETRO_INVALIDO su un id assente o non positivo, E_LOTTO_NON_TROVATO.';
```

</div>

---
{% include-markdown "signature-core.md" %}
