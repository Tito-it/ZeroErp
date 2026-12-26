{% include-markdown "it/dbzero/script/manual/fn_motivo_fatture_legami_fermano.md" %}
# ⚙️ Funzione `fn_motivo_fatture_legami_fermano`

```sql
CREATE FUNCTION fn_motivo_fatture_legami_fermano(p_fatture_ids bigint[], p_regola text, p_tipi_esclusi text[], p_reason_key text, p_fatture_escluse bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_motivo_fatture_legami_fermano(p_fatture_ids bigint[], p_regola text, p_tipi_esclusi text[], p_reason_key text, p_fatture_escluse bigint[] DEFAULT NULL::bigint[])
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: comporre il motivo generico E_FATTURE_LEGAMI_FERMANO per un
--   gruppo di fatture: tutti i legami che fermano secondo la regola
--   chiesta, tolti i tipi che chi chiama ha gia' motivato da se' e le
--   fatture che non cancella (p_fatture_escluse).
--   Funzione PURA: nessun raise di dominio, nessuna scrittura.
-- Ritorna: NULL se niente ferma; altrimenti UN oggetto
--   {codice, reason, reason_key, dettaglio, valori, legami}.
DECLARE
    -- ⚠️ `integer` esplicito: e' un conteggio, non il valore di una colonna.
    v_fatture integer;
    -- Tipo esplicito: l'elenco dei tipi di legame, composto qui;
    -- nessuna colonna dietro.
    v_legami  jsonb;
    -- Tipo esplicito: le descrizioni dei tipi unite in un testo solo,
    -- per la frase; nessuna colonna dietro.
    v_elenco  text;
BEGIN
    -- La regola e' un interruttore di chi chiama: un valore che non
    -- esiste e' un chiamante rotto, e NULL non vuol dire «nessuna».
    IF p_regola IS NULL OR p_regola NOT IN ('PULIZIA', 'RECUPERO')
       OR p_reason_key IS NULL OR btrim(p_reason_key) = '' THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_motivo_fatture_legami_fermano',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_regola',     p_regola,
                               'p_reason_key', p_reason_key),
            NULL::uuid,
            'script.fn_motivo_fatture_legami_fermano',
            'la regola (PULIZIA o RECUPERO) e la chiave del testo, tutte e due obbligatorie');
    END IF;

    -- Insieme vuoto: niente da controllare, e non e' un errore.
    IF p_fatture_ids IS NULL
       OR array_length(p_fatture_ids, 1) IS NULL THEN
        RETURN NULL;
    END IF;

    -- ⭐ Chi ferma lo dice il vocabolario (chi_disfa), e la frase per chi
    --   deve disfarlo e' la sua (come_si_disfa): un tipo nuovo ha il suo
    --   messaggio con la sola riga nel vocabolario.
    -- ⛔ Nessun tipo si esclude QUI: gli esclusi li passa chi chiama, e
    --   sono solo quelli a cui ha gia' dato un motivo suo.
    -- ⚠️ I filtri stanno DENTRO la CTE, dove scendono nei rami della
    --   funzione dei legami.
    -- ⚠️ Si contano le FATTURE fermate; per tipo, quanti legami e su
    --   quante fatture.
    WITH altri AS (
        SELECT l.fattura_id, l.tipo, l.descrizione, l.come_si_disfa, l.ordine
          FROM vendite.fn_fatture_legami(p_fatture_ids) l
         WHERE CASE p_regola WHEN 'PULIZIA' THEN l.ferma_pulizia
                             ELSE l.ferma_recupero END
           AND l.tipo <> ALL (COALESCE(p_tipi_esclusi, ARRAY[]::text[]))
           AND l.fattura_id <> ALL (COALESCE(p_fatture_escluse, ARRAY[]::bigint[]))
    ),
    per_tipo AS (
        SELECT a.tipo, a.descrizione, a.come_si_disfa, a.ordine,
               count(*)                     AS quanti,
               count(DISTINCT a.fattura_id) AS fatture
          FROM altri a
         GROUP BY a.tipo, a.descrizione, a.come_si_disfa, a.ordine
    )
    SELECT (SELECT count(DISTINCT a.fattura_id) FROM altri a),
           (SELECT jsonb_agg(jsonb_build_object(
                                 'tipo',          t.tipo,
                                 'descrizione',   t.descrizione,
                                 'quanti',        t.quanti,
                                 'fatture',       t.fatture,
                                 'come_si_disfa', t.come_si_disfa)
                             ORDER BY t.ordine)
              FROM per_tipo t),
           (SELECT string_agg(t.descrizione, '; ' ORDER BY t.ordine)
              FROM per_tipo t)
      INTO v_fatture, v_legami, v_elenco;

    IF COALESCE(v_fatture, 0) = 0 THEN
        RETURN NULL;
    END IF;

    RETURN jsonb_build_object(
        'codice',     'E_FATTURE_LEGAMI_FERMANO',
        'reason',     'LEGAMI_FERMANO',
        'reason_key', p_reason_key,
        'dettaglio',  v_fatture,
        -- ⭐ Due valori per la frase: quante fatture, e i tipi di legame.
        'valori',     jsonb_build_array(v_fatture::text, v_elenco),
        -- ⭐ `legami`: un elemento per tipo, con la frase per chi deve
        --   disfarlo. Viaggia nel contesto dell'errore dentro `motivi`.
        'legami',     v_legami);
END;
$function$

COMMENT ON FUNCTION script.fn_motivo_fatture_legami_fermano(p_fatture_ids bigint[], p_regola text, p_tipi_esclusi text[], p_reason_key text, p_fatture_escluse bigint[])
IS 'Il motivo generico dei legami che fermano, per un gruppo di fatture: NULL se niente ferma, altrimenti un oggetto {codice E_FATTURE_LEGAMI_FERMANO, reason LEGAMI_FERMANO, reason_key, dettaglio, valori, legami}. dettaglio e il primo valore dicono quante fatture sono fermate, il secondo valore le descrizioni dei tipi di legame; legami porta un elemento per tipo con {tipo, descrizione, quanti, fatture, come_si_disfa} nell''ordine del vocabolario vendite.tipi_legami_fattura. La regola (secondo parametro) sceglie chi ferma fra le due risposte di vendite.fn_fatture_legami: PULIZIA legge ferma_pulizia, RECUPERO legge ferma_recupero. Il terzo parametro toglie i tipi a cui chi chiama ha gia'' dato un motivo suo; il quarto e'' la chiave del testo, che cambia con la porta che chiede. Il quinto, facoltativo, sono le fatture che chi chiama non cancella: i loro legami non fermano, ma restano nel gruppo, e un legame con loro resta interno. La chiamano script.fn_check_fatture_legami_fermano_pulizia e script.fn_check_fatture_recuperabili. Gruppo nullo o vuoto: NULL. Una regola diversa dalle due, o una chiave vuota: E_SCRIPT_CHIAMATA_NON_VALIDA. Funzione pura, STABLE, SECURITY INVOKER: legge sotto la RLS di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
