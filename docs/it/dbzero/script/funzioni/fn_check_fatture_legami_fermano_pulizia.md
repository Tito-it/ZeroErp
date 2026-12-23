# ⚙️ Funzione `fn_check_fatture_legami_fermano_pulizia`

```sql
CREATE FUNCTION fn_check_fatture_legami_fermano_pulizia(p_fatture_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_fatture_legami_fermano_pulizia(p_fatture_ids bigint[])
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: dire quali legami di queste fatture FERMANO la pulizia, cioe'
--   impediscono di disfarle con un verbo d'uscita ordinario. Funzione
--   PURA (fn_check_*): nessun raise di dominio, nessuna scrittura.
--   Consumatori: script.fn_check_lotto_fatture_demolibili,
--   script.fn_check_fattura_eliminabile_da_lotto e il guard di
--   vendite.fn_cleanup_fatture_by_ids.
-- Ritorna: [] se niente ferma; altrimenti un array ordinato di
--   {codice, reason, reason_key, dettaglio, valori}: prima le righe
--   rettificate, poi il plafond consumato.
DECLARE
    v_motivi  jsonb := '[]'::jsonb;
    -- ⚠️ `integer` esplicito: sono conteggi, non il valore di una colonna.
    v_righe   integer;
    v_fatture integer;
BEGIN
    -- Insieme vuoto: non c'e' niente da controllare, e NON e' un errore
    -- di parametro: i chiamanti passano legittimamente un lotto senza
    -- fatture.
    IF p_fatture_ids IS NULL
       OR array_length(p_fatture_ids, 1) IS NULL THEN
        RETURN v_motivi;
    END IF;

    -- ⭐ Una lettura sola dei legami, filtrata sui sei tipi che hanno un
    --   motivo: il filtro scende nei rami della funzione.
    -- ⚠️ Rettifiche: si contano le RIGHE DI FATTURA bloccate (tramite_id),
    --   non i riferimenti: all'operatore serve sapere quante righe del
    --   suo documento sono intoccabili.
    -- ⚠️ Plafond: si contano le FATTURE, non i movimenti. Qualunque
    --   movimento che nomini la fattura ferma: anche un kit a netto zero
    --   (+50 e -50) ha due movimenti.
    -- ⛔ `l.ferma_pulizia` vale per TUTTI E DUE i motivi: chi ferma lo dice
    --   il vocabolario (chi_disfa), non questo elenco di tipi. La nota di
    --   credito nello stesso gruppo muore insieme, e non ferma; il plafond
    --   oggi ferma sempre, perche' lo disfa solo la procedura di recupero.
    SELECT count(DISTINCT l.tramite_id)
               FILTER (WHERE l.tipo IN ('COMMESSA_DI_RETTIFICA', 'ATTIVITA_DI_RETTIFICA',
                                        'ACCREDITO_RESO', 'NOTA_CREDITO_RIGA')),
           count(DISTINCT l.fattura_id)
               FILTER (WHERE l.tipo IN ('PLAFOND', 'PLAFOND_RIGA'))
      INTO v_righe, v_fatture
      FROM vendite.fn_fatture_legami(p_fatture_ids) l
     WHERE l.ferma_pulizia
       AND l.tipo IN ('COMMESSA_DI_RETTIFICA', 'ATTIVITA_DI_RETTIFICA',
                      'ACCREDITO_RESO', 'NOTA_CREDITO_RIGA',
                      'PLAFOND', 'PLAFOND_RIGA');

    IF COALESCE(v_righe, 0) > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_FATTURE_RIGHE_RETTIFICATE',
            'reason',     'RIGHE_RETTIFICATE',
            'reason_key', 'vendite.lotti.azione_reason.righe_rettificate',
            'dettaglio',  v_righe,
            -- ⭐ `valori`: la frase riceve il conteggio dal motivo stesso,
            --   e chi solleva passa a fn_raise_primo_motivo_se_presente.
            'valori',     jsonb_build_array(v_righe::text));
    END IF;

    IF COALESCE(v_fatture, 0) > 0 THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',     'E_FATTURE_PLAFOND_CONSUMATO',
            'reason',     'PLAFOND_CONSUMATO',
            'reason_key', 'vendite.lotti.azione_reason.plafond_consumato',
            'dettaglio',  v_fatture,
            'valori',     jsonb_build_array(v_fatture::text));
    END IF;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_fatture_legami_fermano_pulizia(p_fatture_ids bigint[])
IS 'Funzione pura (fn_check_*): i legami di queste fatture che fermano la pulizia, cioe'' che impediscono di disfarle con un verbo d''uscita ordinario (riporta in lavorazione, annulla il lotto, elimina la fattura dal lotto). Legge vendite.fn_fatture_legami: la regola di chi disfa un legame sta nel vocabolario vendite.tipi_legami_fattura. Ritorna [] oppure un array ordinato di {codice, reason, reason_key, dettaglio, valori}. Due motivi: E_FATTURE_RIGHE_RETTIFICATE, quante righe di fattura hanno un accredito registrato (attivita'' di commessa, attivita'' fatturabile, accredito di un reso, o riga di una nota di credito che sta fuori dal gruppo); E_FATTURE_PLAFOND_CONSUMATO, quante fatture hanno un movimento nel registro del plafond. Per tutti e due conta solo il legame che ferma la pulizia (ferma_pulizia). Array nullo o vuoto: []. Gli altri legami che fermano non hanno un motivo qui: li fermano lo stato, il numero o i controlli del loro dominio. SECURITY INVOKER: legge sotto la RLS di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
