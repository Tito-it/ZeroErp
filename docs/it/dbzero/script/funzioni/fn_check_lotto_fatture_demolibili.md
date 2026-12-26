{% include-markdown "it/dbzero/script/manual/fn_check_lotto_fatture_demolibili.md" %}
# ⚙️ Funzione `fn_check_lotto_fatture_demolibili`

```sql
CREATE FUNCTION fn_check_lotto_fatture_demolibili(p_lotto_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_lotto_fatture_demolibili(p_lotto_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: elencare i motivi, sul versante FATTURE, che impediscono di
--   demolire il contenuto di un lotto, cioe' di cancellarne le fatture.
--   Le fatture di vendite.fn_fatture_da_conservare non si cancellano, si
--   svuotano: i loro legami non fermano.
--   Funzione PURA (fn_check_*): nessun raise di dominio, nessuna scrittura.
--   Consumatori: script.fn_check_lotto_annullabile,
--   script.fn_check_lotto_riportabile_a_draft e, per loro tramite,
--   i verbi del lotto e script.fn_available_actions_lotto.
-- ⚠️ Non verifica che il lotto esista: lo fanno le due chiamanti, prima,
--   con E_LOTTO_NON_TROVATO. Su un lotto senza fatture ritorna [].
-- Ritorna: [] se nessun motivo; altrimenti array ordinato di
--   {codice, reason, reason_key, dettaglio, valori}.
DECLARE
  v_motivi      jsonb := '[]'::jsonb;
  v_fatture_ids vendite.fatturazione_lotti_fatture.fattura_id%TYPE[];
  v_bad         integer;  -- un conteggio
  v_numerate    integer;  -- un conteggio
BEGIN
  -- Guard parametro (AGENTS.md): id assente o non valido e' un
  -- errore di programmazione, non una condizione di dominio.
  IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'script','fn_check_lotto_fatture_demolibili','E_PARAMETRO_INVALIDO',
      jsonb_build_object('parametro','lotto_id','valore',p_lotto_id),
      NULL::uuid, 'lotto_id obbligatorio (>0)');
  END IF;

  -- Le fatture del lotto, una volta: le leggono le due deleghe.
  v_fatture_ids := ARRAY(SELECT lf.fattura_id
                           FROM vendite.fatturazione_lotti_fatture lf
                          WHERE lf.lotto_id = p_lotto_id);

  -- MOTIVO 1 — almeno una fattura oltre il pre-fiscale.
  -- Pre-fiscale = in uno stato che non congela
  --   (config.stati_doc_fiscale.congela_fiscale = false): lo snapshot
  --   fiscale non e' preso, la fattura non e' numerata. La soglia si legge
  --   dal vocabolario, non da un elenco di codici.
  -- NOT EXISTS e non un JOIN: una fattura il cui stato non si trova conta
  --   come NON pre-fiscale (fail-closed).
  SELECT count(*)
    INTO v_bad
    FROM vendite.fatture f
   WHERE f.id = ANY(v_fatture_ids)
     AND NOT EXISTS (SELECT 1
                       FROM config.stati_doc_fiscale s
                      WHERE s.id = f.stato_doc_fiscale_id
                        AND s.congela_fiscale IS FALSE);

  IF v_bad > 0 THEN
    v_motivi := v_motivi || jsonb_build_object(
      'codice',     'E_LOTTO_FATTURE_NON_PRE_FISCALI',
      'reason',     'FATTURE_NON_PRE_FISCALI',
      'reason_key', 'vendite.lotti.azione_reason.fatture_non_pre_fiscali',
      'dettaglio',  v_bad,
      'valori',     jsonb_build_array(v_bad::text));
  END IF;

  -- MOTIVO 2 — fatture gia' NUMERATE.
  -- ⚠️ DELIBERATAMENTE RIDONDANTE rispetto all'1, e da NON semplificare
  --   via: l'1 si affida allo stato, che pre-fiscale IMPLICA non numerata;
  --   qui si guarda il FATTO, perche' cancellare una fattura numerata apre
  --   un buco nella numerazione fiscale e il danno non si ripara.
  SELECT count(*)
    INTO v_numerate
    FROM vendite.fatture f
   WHERE f.id = ANY(v_fatture_ids)
     AND f.numero IS NOT NULL;

  IF v_numerate > 0 THEN
    v_motivi := v_motivi || jsonb_build_object(
      'codice',     'E_LOTTO_FATTURE_NUMERATE',
      'reason',     'FATTURE_NUMERATE',
      'reason_key', 'vendite.lotti.azione_reason.fatture_numerate',
      'dettaglio',  v_numerate,
      'valori',     jsonb_build_array(v_numerate::text));
  END IF;

  -- MOTIVI 3 e 4 — righe gia' RETTIFICATE, e fatture che hanno gia'
  --   CONSUMATO plafond. Delegati: la domanda vive in un posto solo,
  --   condiviso dalle tre porte di reset, e legge i legami della fattura
  --   (vendite.fn_fatture_legami). Escono in quest'ordine.
  -- ⚠️ Il 2 non li copre. L'accredito si registra PRIMA della numerazione
  --   (e' ancorato alla coda dei resi, non al numero): senza, il reset passa
  --   il gate e poi esplode con una violazione di chiave esterna grezza
  --   dentro vendite.fn_cleanup_fatture_by_ids. E il plafond si consuma
  --   PRIMA della numerazione (consuma_plafond_lotto precede
  --   numera_fatture): una fattura puo' avere consumato senza avere ancora
  --   il numero.
  v_motivi := v_motivi
            || script.fn_check_fatture_legami_fermano_pulizia(
                   v_fatture_ids,
                   vendite.fn_fatture_da_conservare(v_fatture_ids));

  RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_lotto_fatture_demolibili(p_lotto_id bigint)
IS 'Funzione pura (fn_check_*): i motivi, sul versante delle fatture, che impediscono di demolire il contenuto di un lotto, cioe'' di cancellarne le fatture. Ritorna [] oppure l''array ordinato di {codice, reason, reason_key, dettaglio, valori}, in quest''ordine: 1) fatture oltre il pre-fiscale, in uno stato che congela (config.stati_doc_fiscale.congela_fiscale; uno stato che non si trova conta come congelato) -> E_LOTTO_FATTURE_NON_PRE_FISCALI; 2) fatture gia'' numerate -> E_LOTTO_FATTURE_NUMERATE, ridondante col primo e tenuto di proposito: guarda il numero e non lo stato che dovrebbe implicarlo, perche'' una fattura numerata cancellata apre un buco nella numerazione fiscale; 3) righe gia'' rettificate, 4) plafond IVA gia'' consumato e 5) gli altri legami che fermano (E_FATTURE_LEGAMI_FERMANO, con la chiave legami), tutti e tre da script.fn_check_fatture_legami_fermano_pulizia, che legge i legami della fattura. Il terzo e il quarto il numero non li copre: accredito e consumo avvengono prima della numerazione. Nei primi due dettaglio e l''unico valore sono il conteggio delle fatture. La chiamano script.fn_check_lotto_annullabile e script.fn_check_lotto_riportabile_a_draft, che vi premettono il motivo sullo stato del lotto e ne verificano l''esistenza; per loro tramite i verbi e le capability del lotto. Non fermano i legami delle fatture di vendite.fn_fatture_da_conservare (liberate da un recupero dei numeri, con soli PDF superati): i verbi le svuotano e non le cancellano. Errore: E_PARAMETRO_INVALIDO su un id assente o non positivo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
