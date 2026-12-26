{% include-markdown "it/dbzero/script/manual/fn_check_fatture_recuperabili.md" %}
# ⚙️ Funzione `fn_check_fatture_recuperabili`

```sql
CREATE FUNCTION fn_check_fatture_recuperabili(p_fatture_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_fatture_recuperabili(p_fatture_ids bigint[])
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: dire che cosa FERMA il recupero di queste fatture, liberate
--   insieme. Funzione PURA (fn_check_*): nessun raise di dominio,
--   nessuna scrittura. Consumatore: vendite.fn_recupero_fatture_insieme.
-- Ritorna: [] se niente ferma; altrimenti un array ordinato di
--   {codice, reason, reason_key, dettaglio, valori}, piu' `fatture`
--   (gli id) dove il motivo e' di alcune fatture, `fondi` per i
--   fondi e `legami` per il motivo generico.
DECLARE
    v_motivi   jsonb := '[]'::jsonb;
    -- Il gruppo ripulito: senza NULL e senza doppioni.
    v_ids      vendite.fatture.id%TYPE[];
    -- ⚠️ `integer` esplicito: e' un conteggio, non il valore di una colonna.
    v_quante   integer;
    -- Tipo esplicito: un elenco composto qui per la frase; nessuna
    -- colonna dietro.
    v_elenco   text;
    -- Tipo esplicito: gli id o i dettagli del motivo, composti qui.
    v_dettagli jsonb;
    -- Tipo esplicito: il motivo generico come lo compone la sua sede, o NULL.
    v_generico jsonb;
BEGIN
    SELECT array_agg(DISTINCT u.id)
      INTO v_ids
      FROM unnest(p_fatture_ids) AS u(id)
     WHERE u.id IS NOT NULL;

    -- Insieme vuoto: non c'e' niente da controllare, e non e' un errore.
    IF v_ids IS NULL THEN
        RETURN v_motivi;
    END IF;

    -- MOTIVO 1 — una fattura che NON SI LEGGE.
    -- ⛔ Per primo, ed e' la difesa di tutti gli altri: i motivi qui
    --   sotto cercano righe, e di una fattura che la RLS non mostra
    --   non ne trovano. Senza questo, «non la vedo» diventerebbe
    --   «si puo' liberare».
    SELECT count(*), string_agg(u.id::text, ', ' ORDER BY u.id)
      INTO v_quante, v_elenco
      FROM unnest(v_ids) AS u(id)
     WHERE NOT EXISTS (SELECT 1 FROM vendite.fatture f WHERE f.id = u.id);

    IF v_quante > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_FATTURA_NON_TROVATA',
            'reason',     'FATTURA_NON_TROVATA',
            'reason_key', 'vendite.fatture.recupero_reason.fattura_non_trovata',
            'dettaglio',  v_quante,
            'valori',     jsonb_build_array(v_elenco));
    END IF;

    -- MOTIVO 2 — una fattura PARTITA per lo SDI.
    -- La regola sta nel suo predicato: un tentativo in uno stato
    -- diverso da «da inviare».
    SELECT count(*), jsonb_agg(f.id ORDER BY f.id)
      INTO v_quante, v_dettagli
      FROM vendite.fatture f
     WHERE f.id = ANY (v_ids)
       AND vendite.fn_fattura_partita_sdi(f.id);

    IF v_quante > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_RECUPERO_FATTURA_PARTITA_SDI',
            'reason',     'FATTURA_PARTITA_SDI',
            'reason_key', 'vendite.fatture.recupero_reason.fattura_partita_sdi',
            'dettaglio',  v_quante,
            'valori',     jsonb_build_array(v_quante::text),
            'fatture',    v_dettagli);
    END IF;

    -- MOTIVO 3 — una fattura FUORI DAL CICLO DEL LOTTO.
    -- ⭐ La soglia e' un dato del vocabolario (applica_lotto), non un
    --   elenco di stati: la fattura in uno stato che il lotto non
    --   puo' avere ha proseguito da sola, e il lotto che torna in
    --   bozza non la puo' riportare con se'.
    -- ⚠️ Fail-closed: uno stato che non si risolve conta come fuori.
    SELECT count(*),
           string_agg(DISTINCT COALESCE(s.descrizione, '-'), ', '),
           jsonb_agg(f.id ORDER BY f.id)
      INTO v_quante, v_elenco, v_dettagli
      FROM vendite.fatture f
      LEFT JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id
     WHERE f.id = ANY (v_ids)
       AND s.applica_lotto IS NOT TRUE;

    IF v_quante > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_RECUPERO_FATTURA_FUORI_DAL_LOTTO',
            'reason',     'FATTURA_FUORI_DAL_LOTTO',
            'reason_key', 'vendite.fatture.recupero_reason.fattura_fuori_dal_lotto',
            'dettaglio',  v_quante,
            'valori',     jsonb_build_array(v_quante::text, v_elenco),
            'fatture',    v_dettagli);
    END IF;

    -- MOTIVO 3-bis — una fattura IN CORREZIONE: e' vuota, in bozza e col suo
    -- numero. Liberarla lascerebbe la correzione aperta su un numero che non
    -- c'e' piu'.
    SELECT count(*), jsonb_agg(c.fattura_id ORDER BY c.fattura_id)
      INTO v_quante, v_dettagli
      FROM vendite.correzioni_fatture c
     WHERE c.fattura_id = ANY (v_ids)
       AND c.chiusa_il IS NULL;

    IF v_quante > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_RECUPERO_CORREZIONE_APERTA',
            'reason',     'CORREZIONE_APERTA',
            'reason_key', 'vendite.fatture.recupero_reason.correzione_aperta',
            'dettaglio',  v_quante,
            'valori',     jsonb_build_array(v_quante::text),
            'fatture',    v_dettagli);
    END IF;

    -- MOTIVO 4 — un fondo ricevuto gia' CONTABILIZZATO.
    -- Il giudizio sul singolo atto resta della sua funzione di
    -- criterio. Due delle sue risposte qui non fermano:
    --   · FIGLIA_CONGELATA: la fattura liberata torna in bozza prima
    --     della pulizia, e il fondo si resetta con la regola di sempre;
    --   · SISTEMAZIONE_ATTIVA: e' il legame «riporto su fondo», che
    --     ha gia' il suo posto nel motivo generico qui sotto.
    -- ⛔ Ogni altra risposta ferma, anche una che nascesse domani.
    -- ⚠️ Si contano gli ATTI di fondo, non le fatture: la frase del
    --   catalogo dice «N fondo/i».
    SELECT count(*),
           jsonb_agg(jsonb_build_object(
                         'fondo_source_id', x.id,
                         'fattura_id',      x.fattura_id,
                         'motivo',          x.motivo)
                     ORDER BY x.fattura_id, x.id)
      INTO v_quante, v_dettagli
      FROM (SELECT s.id,
                   s.fattura_figlia_id AS fattura_id,
                   vendite.fn_check_fondo_cancellabile(s.id) AS motivo
              FROM vendite.fatture_fondi_fattura_source s
             WHERE s.fattura_figlia_id = ANY (v_ids)) x
     WHERE x.motivo IS NOT NULL
       AND x.motivo NOT IN ('FIGLIA_CONGELATA', 'SISTEMAZIONE_ATTIVA');

    IF v_quante > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_RECUPERO_FONDO_CONTABILIZZATO',
            'reason',     'FONDO_CONTABILIZZATO',
            'reason_key', 'vendite.fatture.recupero_reason.fondo_contabilizzato',
            'dettaglio',  v_quante,
            'valori',     jsonb_build_array(v_quante::text),
            'fondi',      v_dettagli);
    END IF;

    -- MOTIVO 5 — i LEGAMI che fermano il recupero.
    -- ⭐ Vale la mappa: chi ferma lo dice chi_disfa del vocabolario
    --   (nessuno lo disfa, o lo disfa una fattura che sta fuori dal
    --   gruppo). Nessun tipo escluso e nessuna eccezione scritta qui.
    v_generico := script.fn_motivo_fatture_legami_fermano(
        v_ids, 'RECUPERO', NULL::text[],
        'vendite.fatture.recupero_reason.legami_fermano');

    IF v_generico IS NOT NULL THEN
        v_motivi := v_motivi || v_generico;
    END IF;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_fatture_recuperabili(p_fatture_ids bigint[])
IS 'Funzione pura (fn_check_*): che cosa ferma il recupero di un gruppo di fatture, cioe'' impedisce di togliere loro il numero e riportarle in bozza col loro lotto. Il gruppo e'' quello delle fatture che si libererebbero insieme: un legame con una fattura dentro il gruppo non ferma. Ritorna [] oppure un array ordinato di {codice, reason, reason_key, dettaglio, valori}. Cinque motivi, in quest''ordine: E_FATTURA_NON_TROVATA, una fattura che non esiste o che chi chiama non vede (valore: gli id); E_RECUPERO_FATTURA_PARTITA_SDI, una fattura partita per lo SDI secondo vendite.fn_fattura_partita_sdi (chiave fatture: gli id); E_RECUPERO_FATTURA_FUORI_DAL_LOTTO, una fattura in uno stato che il lotto non puo'' avere (config.stati_doc_fiscale.applica_lotto falso, o stato che non si risolve), con gli stati nel secondo valore; E_RECUPERO_FONDO_CONTABILIZZATO, un fondo ricevuto che vendite.fn_check_fondo_cancellabile non lascia cancellare per una ragione diversa dalla fattura congelata e dalla sistemazione attiva (conta gli atti; chiave fondi: atto, fattura e motivo); E_FATTURE_LEGAMI_FERMANO, i legami che fermano il recupero secondo il vocabolario vendite.tipi_legami_fattura, composto da script.fn_motivo_fatture_legami_fermano sulla regola RECUPERO (chiave legami, col come si disfa). Non guarda numero, seme e lotti: il gruppo lo compone vendite.fn_recupero_fatture_insieme. Gli avvisi che non fermano sono di script.fn_check_fatture_recupero_avvisi. Array nullo, vuoto o di soli NULL: []. SECURITY INVOKER: legge sotto la RLS di chi chiama. Ferma anche una fattura con una correzione aperta in vendite.correzioni_fatture (E_RECUPERO_CORREZIONE_APERTA).';
```

</div>

---
{% include-markdown "signature-core.md" %}
