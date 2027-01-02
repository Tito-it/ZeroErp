{% include-markdown "it/dbzero/vendite/manual/fn_dichiara_lotto_inviato.md" %}
# ⚙️ Funzione `fn_dichiara_lotto_inviato`

```sql
CREATE FUNCTION fn_dichiara_lotto_inviato(p_lotto_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_dichiara_lotto_inviato(p_lotto_id bigint)
 RETURNS TABLE(fattura_id bigint, fattura_sdi_id bigint, tentativo_num smallint)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    c_chi CONSTANT text := 'vendite.fn_dichiara_lotto_inviato';
    v_utente  config.user_override_azioni.auth_user_id%TYPE;
    v_ids     vendite.fatture.id%TYPE[];
BEGIN
    -- =========================================================
    -- Scopo: l'operatore dichiara inviate le fatture del lotto
    --   che si possono ancora dichiarare. Quelle gia' inviate
    --   restano come sono; ogni altro motivo ferma il gesto.
    -- Ordine: utente, parametro, permesso, perimetro del lotto,
    --   lucchetti, motivo del lotto, scelta delle fatture,
    --   scrittura (del verbo delle fatture). Tutte o nessuna.
    -- La porta del recupero dei numeri la spegne il verbo delle
    --   fatture, che e' l'unico a scrivere.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione(c_chi);

    IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', c_chi,
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_lotto_id', p_lotto_id),
            NULL::uuid,
            c_chi,
            'p_lotto_id (obbligatorio, maggiore di zero)');
    END IF;

    PERFORM script.fn_guard_azione(v_utente, 'dichiara_fatture_inviate');

    -- Il perimetro prima dei motivi. Il verbo legge da proprietario:
    -- il lotto di un'altra azienda risponde come quello che non c'e'.
    IF NOT EXISTS (SELECT 1
                     FROM vendite.fatturazione_lotti l
                    WHERE l.id = p_lotto_id)
       OR NOT script.fn_scope_ef_via(v_utente, 'lotto', p_lotto_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', c_chi,
            'E_LOTTO_NON_TROVATO',
            jsonb_build_object('campo', 'lotto_id', 'lotto_id', p_lotto_id),
            NULL::uuid,
            p_lotto_id::text);
    END IF;

    -- I lucchetti sulle fatture del lotto, in ordine di id, come il
    -- verbo delle fatture e il recupero dei numeri: chi arriva
    -- secondo aspetta e rilegge. Da qui il giudizio non cambia piu'.
    PERFORM 1
       FROM vendite.fatture f
      WHERE f.id IN (SELECT lf.fattura_id
                       FROM vendite.fatturazione_lotti_fatture lf
                      WHERE lf.lotto_id = p_lotto_id)
      ORDER BY f.id
        FOR UPDATE;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', c_chi,
        script.fn_check_lotto_dichiarabile_inviato(p_lotto_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('lotto_id', p_lotto_id));

    -- La check ha detto che nessuna fattura e' ferma per un motivo
    -- diverso da «gia' inviata», e che almeno una si dichiara:
    -- restano fuori le sole gia' inviate.
    SELECT array_agg(lf.fattura_id ORDER BY lf.fattura_id)
      INTO v_ids
      FROM vendite.fatturazione_lotti_fatture lf
     WHERE lf.lotto_id = p_lotto_id
       AND jsonb_array_length(
               script.fn_check_fattura_dichiarabile_inviata(lf.fattura_id)) = 0;

    RETURN QUERY
    SELECT d.fattura_id, d.fattura_sdi_id, d.tentativo_num
      FROM vendite.fn_dichiara_fatture_inviate(v_ids) d;
END
$function$

COMMENT ON FUNCTION vendite.fn_dichiara_lotto_inviato(p_lotto_id bigint)
IS 'Verbo: l''operatore dichiara inviate le fatture del lotto di fatturazione che si possono ancora dichiarare (vendite.fatturazione_lotti_fatture). Quali fatture lo sceglie il verbo, non chi chiama: quelle a cui script.fn_check_fattura_dichiarabile_inviata non oppone nessun motivo. Le fatture gia'' inviate restano come sono; ogni altro motivo di una fattura ferma il gesto, e lo ferma il lotto in cui non resta niente da dichiarare: il motivo e'' quello di script.fn_check_lotto_dichiarabile_inviato, sollevato per primo. La scrittura e'' di vendite.fn_dichiara_fatture_inviate, chiamato con le fatture scelte: i tentativi di invio, la traccia della dichiarazione a mano, e tutto cio'' che ne segue. Tutte o nessuna. Chiede l''azione dichiara_fatture_inviate (script.fn_guard_azione) e il perimetro di chi agisce sul lotto: fuori perimetro o inesistente, E_LOTTO_NON_TROVATO. Blocca le fatture del lotto in ordine di id prima di giudicarle. Lotto nullo o non positivo: E_VENDITE_CHIAMATA_NON_VALIDA. Rende una riga per fattura dichiarata: fattura_id, fattura_sdi_id e tentativo_num del tentativo scritto. Non tocca lo stato del lotto. SECURITY DEFINER: legge le fatture del lotto per conto di chi ha l''azione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
