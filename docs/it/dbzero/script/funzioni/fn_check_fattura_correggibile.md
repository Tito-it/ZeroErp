{% include-markdown "it/dbzero/script/manual/fn_check_fattura_correggibile.md" %}
# ⚙️ Funzione `fn_check_fattura_correggibile`

```sql
CREATE FUNCTION fn_check_fattura_correggibile(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_fattura_correggibile(p_fattura_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: dire che cosa FERMA l'apertura di una correzione. Funzione PURA:
--   nessuna scrittura. Ritorna [] se la fattura si puo' correggere, altrimenti
--   i motivi, ciascuno {codice, reason, reason_key, dettaglio, valori}.
DECLARE
    v_motivi     jsonb := '[]'::jsonb;
    v_numero     vendite.fatture.numero%TYPE;
    v_congela    config.stati_doc_fiscale.congela_fiscale%TYPE;
    v_del_lotto  config.stati_doc_fiscale.applica_lotto%TYPE;
    v_stato      config.stati_doc_fiscale.descrizione%TYPE;
    v_lotto_id   vendite.fatturazione_lotti_fatture.lotto_id%TYPE;
    v_sdi        config.stati_sdi.codice_interno%TYPE;
    v_sdi_descr  config.stati_sdi.descrizione%TYPE;
    v_sdi_partito config.stati_sdi.codice_interno%TYPE;
    v_successiva vendite.fatture.numero%TYPE;
    -- nudo: un conteggio
    v_quanti     integer;
    -- il motivo generico come lo compone la sua sede, o NULL
    v_generico   jsonb;
BEGIN
    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_fattura_correggibile',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_fattura_id', p_fattura_id),
            NULL::uuid,
            'script.fn_check_fattura_correggibile',
            'p_fattura_id (obbligatorio, maggiore di zero)');
    END IF;

    SELECT f.numero, s.congela_fiscale, s.applica_lotto, s.descrizione, lf.lotto_id
      INTO v_numero, v_congela, v_del_lotto, v_stato, v_lotto_id
      FROM vendite.fatture f
      JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id
      LEFT JOIN vendite.fatturazione_lotti_fatture lf ON lf.fattura_id = f.id
     WHERE f.id = p_fattura_id;

    -- MOTIVO 1 — una fattura che non si legge: gli altri motivi cercano
    -- righe, e di una fattura invisibile non ne troverebbero.
    IF NOT FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_FATTURA_NON_TROVATA',
            'reason',     'FATTURA_NON_TROVATA',
            'reason_key', 'vendite.fatture.correzione_reason.fattura_non_trovata',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id),
            'valori',     jsonb_build_array(p_fattura_id::text)));
    END IF;

    -- MOTIVO 2 — senza numero non c'e' niente da tenere: e' una bozza.
    IF v_numero IS NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_CORREZIONE_FATTURA_SENZA_NUMERO',
            'reason',     'FATTURA_SENZA_NUMERO',
            'reason_key', 'vendite.fatture.correzione_reason.fattura_senza_numero',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id),
            'valori',     jsonb_build_array()));
    END IF;

    -- MOTIVO 3 — una correzione e' gia' aperta.
    SELECT count(*)
      INTO v_quanti
      FROM vendite.correzioni_fatture c
     WHERE c.fattura_id = p_fattura_id
       AND c.chiusa_il IS NULL;

    IF v_quanti > 0 THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_CORREZIONE_GIA_APERTA',
            'reason',     'CORREZIONE_GIA_APERTA',
            'reason_key', 'vendite.fatture.correzione_reason.correzione_gia_aperta',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id),
            'valori',     jsonb_build_array(v_numero::text)));
    END IF;

    -- MOTIVO 4 — lo stato: congelato, e uno di quelli che il lotto governa.
    -- Fuori restano la fattura numerata a meta' step e quella registrata.
    IF v_congela IS NOT TRUE OR v_del_lotto IS NOT TRUE OR v_lotto_id IS NULL THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_CORREZIONE_STATO_NON_AMMESSO',
            'reason',     'STATO_NON_AMMESSO',
            'reason_key', 'vendite.fatture.correzione_reason.stato_non_ammesso',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id, 'lotto_id', v_lotto_id),
            'valori',     jsonb_build_array(v_numero::text, v_stato));
    END IF;

    -- MOTIVO 5 — l'ultimo tentativo SDI e' in viaggio o arrivato.
    -- ⛔ Per esclusione: solo «da inviare» e «scartata» lasciano correggere.
    --   Uno stato aggiunto al vocabolario ferma finche' qualcuno non lo guarda.
    SELECT COALESCE(s.codice_interno, '?'), COALESCE(s.descrizione, '?')
      INTO v_sdi, v_sdi_descr
      FROM vendite.fatture_sdi t
      LEFT JOIN config.stati_sdi s ON s.id = t.stato_sdi_id
     WHERE t.fattura_id = p_fattura_id
     ORDER BY t.tentativo_num DESC
     LIMIT 1;

    IF v_sdi IS NOT NULL AND v_sdi NOT IN ('DA_INVIARE', 'SCARTATA') THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_CORREZIONE_FATTURA_INVIATA_SDI',
            'reason',     'FATTURA_INVIATA_SDI',
            'reason_key', 'vendite.fatture.correzione_reason.fattura_inviata_sdi',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id, 'stato_sdi', v_sdi),
            'valori',     jsonb_build_array(v_numero::text, v_sdi_descr));
    END IF;

    -- MOTIVO 5-bis — il cliente ha gia' una fattura numerata successiva, nello
    -- stesso registro: questa e' chiusa, e si rettifica con una nota di credito.
    -- ⭐ La scartata e' la sola eccezione: per lo SDI non e' emessa, e si rimanda
    --   con lo stesso numero. Lo resta finche' il tentativo nuovo non parte: conta
    --   l'ultimo tentativo PARTITO, non quello ancora da inviare.
    SELECT s.codice_interno
      INTO v_sdi_partito
      FROM vendite.fatture_sdi t
      JOIN config.stati_sdi s ON s.id = t.stato_sdi_id
     WHERE t.fattura_id = p_fattura_id
       AND s.codice_interno <> 'DA_INVIARE'
     ORDER BY t.tentativo_num DESC
     LIMIT 1;

    IF v_sdi_partito IS DISTINCT FROM 'SCARTATA' THEN
        SELECT o.numero
          INTO v_successiva
          FROM vendite.fatture f
          JOIN vendite.fatture o
            ON o.billing_account_id = f.billing_account_id
           AND o.registro_id = f.registro_id
           AND o.numero IS NOT NULL
           AND vendite.fn_fattura_precede(f.data, f.serie, f.numero,
                                          o.data, o.serie, o.numero)
         WHERE f.id = p_fattura_id
         ORDER BY o.data, o.numero, o.id
         LIMIT 1;

        IF FOUND THEN
            v_motivi := v_motivi || jsonb_build_object(
                'codice',     'E_CORREZIONE_ESISTE_SUCCESSIVA',
                'reason',     'ESISTE_SUCCESSIVA',
                'reason_key', 'vendite.fatture.correzione_reason.esiste_successiva',
                'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id, 'successiva', v_successiva),
                'valori',     jsonb_build_array(v_numero::text, v_successiva::text));
        END IF;
    END IF;

    -- MOTIVO 6 — un fondo ricevuto gia' contabilizzato: il reset dei fondi non
    -- lo toglierebbe. Le due risposte escluse sono quelle del recupero.
    SELECT count(*)
      INTO v_quanti
      FROM (SELECT vendite.fn_check_fondo_cancellabile(s.id) AS motivo
              FROM vendite.fatture_fondi_fattura_source s
             WHERE s.fattura_figlia_id = p_fattura_id) x
     WHERE x.motivo IS NOT NULL
       AND x.motivo NOT IN ('FIGLIA_CONGELATA', 'SISTEMAZIONE_ATTIVA');

    IF v_quanti > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_CORREZIONE_FONDO_CONTABILIZZATO',
            'reason',     'FONDO_CONTABILIZZATO',
            'reason_key', 'vendite.fatture.correzione_reason.fondo_contabilizzato',
            'dettaglio',  jsonb_build_object('fattura_id', p_fattura_id, 'fondi', v_quanti),
            'valori',     jsonb_build_array(v_numero::text, v_quanti::text));
    END IF;

    -- MOTIVO 7 — i legami, dal vocabolario: incasso, distinta, riporto, nota di
    -- credito, fondo dato a un'altra fattura.
    v_generico := script.fn_motivo_fatture_legami_fermano(
        ARRAY[p_fattura_id]::bigint[], 'RECUPERO', NULL::text[],
        'vendite.fatture.correzione_reason.legami_fermano');

    IF v_generico IS NOT NULL THEN
        v_motivi := v_motivi || v_generico;
    END IF;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_fattura_correggibile(p_fattura_id bigint)
IS 'I motivi per cui una fattura numerata non si puo'' correggere tenendo numero e data; [] se si puo''. Ferma: la fattura che non si legge (E_FATTURA_NON_TROVATA), senza numero (E_CORREZIONE_FATTURA_SENZA_NUMERO) o con una correzione gia'' aperta (E_CORREZIONE_GIA_APERTA), e in questi casi il motivo e'' uno solo; uno stato non congelato o fuori dal ciclo del lotto (E_CORREZIONE_STATO_NON_AMMESSO); l''ultimo tentativo SDI in uno stato diverso da DA_INVIARE e SCARTATA (E_CORREZIONE_FATTURA_INVIATA_SDI); una fattura numerata successiva dello stesso cliente nello stesso registro (E_CORREZIONE_ESISTE_SUCCESSIVA, secondo vendite.fn_fattura_precede), tranne che per una scartata non ancora rispedita (l''ultimo tentativo partito e'' SCARTATA); un fondo ricevuto gia'' contabilizzato (E_CORREZIONE_FONDO_CONTABILIZZATO); un legame che il recupero dei numeri non scioglie, dal vocabolario vendite.tipi_legami_fattura: incasso, distinta, riporto, nota di credito, fondo dato (E_FATTURE_LEGAMI_FERMANO). La legge vendite.fn_apri_correzione_fattura, che solleva il primo motivo, e chi mostra il pulsante. Parametro assente o non positivo: E_VENDITE_CHIAMATA_NON_VALIDA. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
