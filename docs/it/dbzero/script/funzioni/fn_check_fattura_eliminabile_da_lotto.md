{% include-markdown "it/dbzero/script/manual/fn_check_fattura_eliminabile_da_lotto.md" %}
# ⚙️ Funzione `fn_check_fattura_eliminabile_da_lotto`

```sql
CREATE FUNCTION fn_check_fattura_eliminabile_da_lotto(p_lotto_id bigint, p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_fattura_eliminabile_da_lotto(p_lotto_id bigint, p_fattura_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: elencare i motivi che impediscono di togliere UNA fattura
--   da un lotto. Togliere = CANCELLARE (RD-7): non esiste piu' il
--   modello «reperto». Funzione PURA (fn_check_*): nessun raise di
--   dominio, nessuna scrittura.
-- Consumatori: vendite.fn_elimina_fattura_da_lotto (solleva il
--   codice del primo motivo) e il BE, per spiegare invece di
--   far fallire.
-- Ritorna: [] se la fattura si puo' togliere; altrimenti array
--   ordinato di {codice, reason, reason_key, dettaglio}.
DECLARE
  v_motivi        jsonb := '[]'::jsonb;
  v_lotto_stato   vendite.vw_lotti_fase.stato_codice_interno%TYPE;
  -- ⭐ rev 2026-09-09: per il LOTTO il derivato gia' fail-closed della sede
  --   unica. ⚠️ Per la FATTURA resta il flag grezzo qui sotto: e' un'altra
  --   entita', e vw_lotti_fase parla solo di lotti.
  v_lotto_pre_fiscale vendite.vw_lotti_fase.pre_fiscale%TYPE;
  v_fatt_stato    config.stati_doc_fiscale.codice_interno%TYPE;
  v_fatt_congela  config.stati_doc_fiscale.congela_fiscale%TYPE;
  v_fatt_numero   vendite.fatture.numero%TYPE;
  v_trovato       boolean;
  v_collegata     boolean;
BEGIN
  -- Guard parametri (AGENTS.md): id assenti o non validi sono
  -- errori di programmazione, non condizioni di dominio.
  IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'script','fn_check_fattura_eliminabile_da_lotto','E_PARAMETRO_INVALIDO',
      jsonb_build_object('parametro','lotto_id','valore',p_lotto_id),
      NULL::uuid, 'lotto_id obbligatorio (>0)');
  END IF;

  IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'script','fn_check_fattura_eliminabile_da_lotto','E_PARAMETRO_INVALIDO',
      jsonb_build_object('parametro','fattura_id','valore',p_fattura_id),
      NULL::uuid, 'fattura_id obbligatorio (>0)');
  END IF;

  -- Stato del LOTTO, per codice: il codice_interno e' la chiave
  -- stabile, l'id no (lezione B-4).
  -- ⭐ rev 2026-09-09 — dalla sede unica vendite.vw_lotti_fase, che fa la
  --   stessa LEFT JOIN di prima: un lotto senza stato risolvibile ha comunque
  --   la sua riga e arriva al confronto.
  SELECT true, f.stato_codice_interno, f.pre_fiscale
    INTO v_trovato, v_lotto_stato, v_lotto_pre_fiscale
    FROM vendite.vw_lotti_fase f
   WHERE f.lotto_id = p_lotto_id;

  IF NOT COALESCE(v_trovato, false) THEN
    PERFORM script.fn_log_and_raise_error(
      'script','fn_check_fattura_eliminabile_da_lotto','E_LOTTO_NON_TROVATO',
      jsonb_build_object('lotto_id',p_lotto_id),
      NULL::uuid, p_lotto_id::text);
  END IF;

  v_trovato := NULL;
  SELECT true, sdf.codice_interno, f.numero, sdf.congela_fiscale
    INTO v_trovato, v_fatt_stato, v_fatt_numero, v_fatt_congela
    FROM vendite.fatture f
    LEFT JOIN config.stati_doc_fiscale sdf
      ON sdf.id = f.stato_doc_fiscale_id
   WHERE f.id = p_fattura_id;

  IF NOT COALESCE(v_trovato, false) THEN
    PERFORM script.fn_log_and_raise_error(
      'script','fn_check_fattura_eliminabile_da_lotto','E_FATTURA_NON_TROVATA',
      jsonb_build_object('fattura_id',p_fattura_id),
      NULL::uuid, p_fattura_id::text);
  END IF;

  -- MOTIVO 1 — il LOTTO e' oltre il pre-fiscale.
  -- ⚠️ Qui sta l'allargamento di RD-7: prima si pretendeva il
  -- lotto in DRAFT. Il confine giusto e' lo stesso delle due
  -- sorelle (non numerato), ed e' anche quello che il FE
  -- applica gia' — il vecchio guard produceva una voce di menu
  -- che falliva sui lotti EMESSA.
  -- ⚠️ `COALESCE(..., true)` tiene il comportamento di prima: con lo stato
  --    non risolvibile la vecchia forma confrontava '' contro la lista e
  --    quindi BLOCCAVA. Qui resta fail-closed, come era.
  -- ⚠️ Il fail-closed non e' sparito: sta dentro `pre_fiscale`, che su uno
  --    stato non risolvibile vale FALSE. Stesso esito di prima.
  IF NOT v_lotto_pre_fiscale THEN
    v_motivi := v_motivi || jsonb_build_object(
      'codice',     'E_LOTTO_NON_PRE_FISCALE',
      'reason',     'STATO_LOTTO_NON_PRE_FISCALE',
      'reason_key', 'vendite.lotti.azione_reason.lotto_non_pre_fiscale',
      'dettaglio',  COALESCE(v_lotto_stato, '-'),
      'valori',     jsonb_build_array(COALESCE(v_lotto_stato, '-')));
  END IF;

  -- MOTIVO 2 — la fattura non e' collegata a QUESTO lotto.
  SELECT EXISTS (
    SELECT 1
      FROM vendite.fatturazione_lotti_fatture lf
     WHERE lf.lotto_id = p_lotto_id
       AND lf.fattura_id = p_fattura_id
  ) INTO v_collegata;

  IF NOT COALESCE(v_collegata, false) THEN
    v_motivi := v_motivi || jsonb_build_object(
      'codice',     'E_FATTURA_NON_COLLEGATA_AL_LOTTO',
      'reason',     'FATTURA_NON_COLLEGATA',
      'reason_key', 'vendite.lotti.azione_reason.fattura_non_collegata',
      'dettaglio',  p_fattura_id,
      'valori',     jsonb_build_array(p_fattura_id::text));
  END IF;

  -- MOTIVO 3 — la FATTURA e' oltre il pre-fiscale.
  -- Gate fiscale, non un'asimmetria: le DEFINITIVA+ restano
  -- rifiutate anche se il lotto che le contiene sarebbe aperto.
  -- ⚠️ `COALESCE(..., true)` tiene il comportamento di prima: con lo stato
  --    non risolvibile la vecchia forma confrontava '' contro la lista e
  --    quindi BLOCCAVA. Qui resta fail-closed, come era.
  IF COALESCE(v_fatt_congela, true) THEN
    v_motivi := v_motivi || jsonb_build_object(
      'codice',     'E_FATTURA_GIA_FISCALE',
      'reason',     'FATTURA_NON_PRE_FISCALE',
      'reason_key', 'vendite.lotti.azione_reason.fattura_non_pre_fiscale',
      'dettaglio',  COALESCE(v_fatt_stato, '-'),
      'valori',     jsonb_build_array(COALESCE(v_fatt_stato, '-')));
  END IF;

  -- MOTIVO 4 — la fattura ha gia' un numero.
  -- ⚠️ Ridondante per costruzione rispetto al 3 (a EMESSA la
  -- fattura non e' numerata, C-19) e va tenuto lo stesso: il
  -- danno sarebbe irreversibile, quindi si guarda il FATTO e
  -- non lo stato che dovrebbe implicarlo. Stesso principio di
  -- script.fn_check_lotto_riportabile_a_draft.
  IF v_fatt_numero IS NOT NULL THEN
    v_motivi := v_motivi || jsonb_build_object(
      'codice',     'E_FATTURA_GIA_NUMERATA',
      'reason',     'FATTURA_NUMERATA',
      'reason_key', 'vendite.lotti.azione_reason.fattura_numerata',
      'dettaglio',  v_fatt_numero,
      'valori',     jsonb_build_array(v_fatt_numero::text));
  END IF;

  -- ⭐ MOTIVO 5 (2026-08-22) — righe gia' RETTIFICATE.
  -- ⚠️ Questa e' la porta piu' esposta delle tre: lavora su UNA
  -- fattura e la ammette anche a lotto EMESSA (motivo 1), cioe'
  -- proprio lo stato in cui vive un accredito registrato prima
  -- della numerazione. Il motivo 4 non lo copre: l'accredito e'
  -- ancorato alla coda dei resi, non al numero.
  --
  -- ⭐ MOTIVO 6 (2026-10-04) — la fattura ha gia' CONSUMATO plafond.
  -- ⚠️ Come per il 5, questa porta e' la piu' esposta: ammette la fattura
  -- anche a lotto EMESSA, e il consumo avviene PRIMA della numerazione,
  -- quindi il motivo 4 non lo copre. Delegato alla sede unica.
  -- Brief: brief-db-bom-flag-quantita-e-kit-in-fattura §14 (strada A).
  -- ⭐ I due motivi escono da una chiamata sola, in quest'ordine: la sede
  --   unica legge i legami della fattura (vendite.fn_fatture_legami).
  -- ⭐ rev 2026-10-04 bis (R-DB-A2, §15.4, scelta A di Tid): la DOMANDA resta
  --   della sede unica, la FRASE no. La sede unica parla al plurale per le
  --   due porte del lotto («il lotto contiene fatture…»); qui si elimina UNA
  --   fattura, e il tooltip parla di quella. Si sostituisce solo la
  --   reason_key: codice, reason e dettaglio restano quelli della sede.
  --   Il motivo del plafond e quello generico dei legami si riconoscono
  --   dal codice; quello delle rettifiche passa com'e'.
  -- ⭐ MOTIVO 7 — gli altri legami che fermano (E_FATTURE_LEGAMI_FERMANO):
  --   incasso, distinta, riporto, atto di fondo dato a un'altra fattura.
  --   Esce dalla stessa chiamata, per ultimo.
  --   Stessa coppia che i motivi 3 e 4 hanno gia' con le porte del lotto
  --   (fattura_non_pre_fiscale / fatture_non_pre_fiscali, fattura_numerata /
  --   fatture_numerate).
  v_motivi := v_motivi
            || COALESCE(
                 (SELECT jsonb_agg(
                           -- ⚠️ `||` e non jsonb_set: a parita' di chiave vince la
                           --   destra, e in questa forma scripts/check_i18n_keys.py
                           --   (controllo 4) vede la chiave e la cerca nei locales.
                           CASE WHEN m.motivo ->> 'codice' = 'E_FATTURE_PLAFOND_CONSUMATO'
                                THEN m.motivo || jsonb_build_object(
                                       'reason_key', 'vendite.lotti.azione_reason.fattura_plafond_consumato')
                                WHEN m.motivo ->> 'codice' = 'E_FATTURE_LEGAMI_FERMANO'
                                THEN m.motivo || jsonb_build_object(
                                       'reason_key', 'vendite.lotti.azione_reason.fattura_legami_fermano')
                                ELSE m.motivo
                           END
                           ORDER BY m.ord)
                    FROM jsonb_array_elements(
                           script.fn_check_fatture_legami_fermano_pulizia(
                             ARRAY[p_fattura_id],
                             -- ⭐ Il gruppo e' la fattura sola: una nota di
                             --   credito nello stesso lotto continua a fermare.
                             vendite.fn_fatture_da_conservare(ARRAY[p_fattura_id])))
                         WITH ORDINALITY AS m(motivo, ord)),
                 '[]'::jsonb);

  RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_fattura_eliminabile_da_lotto(p_lotto_id bigint, p_fattura_id bigint)
IS 'Funzione pura (fn_check_*): i motivi che impediscono di togliere UNA fattura da un lotto, cioe'' di cancellarla. Ritorna [] oppure l''array ordinato di {codice, reason, reason_key, dettaglio, valori}. I motivi, in quest''ordine: 1) il lotto e'' oltre il pre-fiscale (E_LOTTO_NON_PRE_FISCALE); 2) la fattura non e'' collegata a questo lotto (E_FATTURA_NON_COLLEGATA_AL_LOTTO); 3) la fattura e'' oltre il pre-fiscale (E_FATTURA_GIA_FISCALE; uno stato che non si trova conta come congelato); 4) la fattura e'' gia'' numerata (E_FATTURA_GIA_NUMERATA), ridondante col terzo e tenuto di proposito: guarda il numero e non lo stato; 5) righe gia'' rettificate e 6) plafond IVA gia'' consumato, tutti e due da script.fn_check_fatture_legami_fermano_pulizia, che legge i legami della fattura; il 6 con la reason_key singolare vendite.lotti.azione_reason.fattura_plafond_consumato (il tooltip parla di questa fattura, non del lotto; codice, reason, dettaglio e valori restano quelli della sede). 7) gli altri legami che fermano (E_FATTURE_LEGAMI_FERMANO), dalla stessa chiamata, con la reason_key singolare vendite.lotti.azione_reason.fattura_legami_fermano e la chiave legami della sede. Se la fattura e'' fra quelle di vendite.fn_fatture_da_conservare (liberata da un recupero dei numeri, con soli PDF superati) i legami non fermano: esce dal lotto vuota e non si cancella. Il 5 e il 6 il numero non li copre: accredito e consumo avvengono prima della numerazione, e questa porta ammette anche il lotto EMESSA. La leggono vendite.fn_elimina_fattura_da_lotto, che solleva il primo motivo con script.fn_raise_primo_motivo_se_presente, e la lista delle fatture del lotto, che ne mostra il primo. Errori: E_PARAMETRO_INVALIDO su un id assente o non positivo, E_LOTTO_NON_TROVATO, E_FATTURA_NON_TROVATA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
