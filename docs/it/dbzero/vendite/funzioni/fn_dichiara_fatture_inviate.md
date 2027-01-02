{% include-markdown "it/dbzero/vendite/manual/fn_dichiara_fatture_inviate.md" %}
# ⚙️ Funzione `fn_dichiara_fatture_inviate`

```sql
CREATE FUNCTION fn_dichiara_fatture_inviate(p_fattura_ids bigint[])
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_dichiara_fatture_inviate(p_fattura_ids bigint[])
 RETURNS TABLE(fattura_id bigint, fattura_sdi_id bigint, tentativo_num smallint)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    c_chi CONSTANT text := 'vendite.fn_dichiara_fatture_inviate';
    v_utente   config.user_override_azioni.auth_user_id%TYPE;
    v_ids      vendite.fatture.id%TYPE[];
    v_id       vendite.fatture.id%TYPE;
    v_inviata  config.stati_sdi.id%TYPE;
    v_sdi_id   vendite.fatture_sdi.id%TYPE;
    v_num      vendite.fatture_sdi.tentativo_num%TYPE;
    -- la traccia della dichiarazione, uguale per ogni fattura del giro
    v_traccia  jsonb;
BEGIN
    -- =========================================================
    -- Scopo: l'operatore dichiara che queste fatture sono uscite
    --   dall'azienda, per una strada che il programma non vede.
    --   Da qui il numero non si libera piu'.
    -- Ordine: utente, GUC spenta, parametri, permesso, lucchetti,
    --   perimetro e motivi fattura per fattura, scrittura.
    --   Tutte o nessuna.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione(c_chi);

    -- La porta del recupero dei numeri non si apre da qui: l'app puo'
    -- averla accesa prima della chiamata.
    PERFORM set_config('zeroerp.recupero_numeri_fatture', '', true);

    SELECT COALESCE(array_agg(x.id ORDER BY x.id), ARRAY[]::bigint[])
      INTO v_ids
      FROM (SELECT DISTINCT u.id
              FROM unnest(p_fattura_ids) AS u(id)
             WHERE u.id IS NOT NULL) x;

    IF cardinality(v_ids) = 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', c_chi,
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'elenco delle fatture vuoto'),
            NULL::uuid,
            c_chi,
            'l''elenco delle fatture da dichiarare inviate, obbligatorio e non vuoto');
    END IF;

    PERFORM script.fn_guard_azione(v_utente, 'dichiara_fatture_inviate');

    -- I lucchetti, in ordine di id. FOR UPDATE come il recupero dei
    -- numeri: i due verbi si aspettano, e chi arriva secondo rilegge.
    PERFORM 1
       FROM vendite.fatture f
      WHERE f.id = ANY (v_ids)
      ORDER BY f.id
        FOR UPDATE;

    SELECT s.id INTO STRICT v_inviata
      FROM config.stati_sdi s
     WHERE s.codice_interno = 'INVIATA';

    v_traccia := jsonb_build_object(
        'dichiarata_a_mano',          true,
        'dichiarata_da_auth_user_id', v_utente,
        'dichiarata_il',              now());

    FOREACH v_id IN ARRAY v_ids LOOP
        -- Il perimetro prima dei motivi. Il verbo legge da proprietario:
        -- la fattura di un'altra azienda risponde come quella che non c'e'.
        IF NOT script.fn_scope_ef_via(v_utente, 'fattura', v_id) THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite', c_chi,
                'E_FATTURA_NON_TROVATA',
                jsonb_build_object('campo', 'fattura_id', 'fattura_id', v_id),
                NULL::uuid,
                v_id::text);
        END IF;

        PERFORM script.fn_raise_primo_motivo_se_presente(
            'vendite', c_chi,
            script.fn_check_fattura_dichiarabile_inviata(v_id),
            NULL,
            NULL::uuid,
            jsonb_build_object('fattura_id', v_id));

        -- La check lascia passare due casi: il tentativo «da inviare», che
        -- diventa inviato, e la fattura senza tentativi, che ne riceve uno.
        UPDATE vendite.fatture_sdi t
           SET stato_sdi_id = v_inviata,
               data_invio   = now(),
               meta         = t.meta || v_traccia
         WHERE t.id = (SELECT u.id
                         FROM vendite.fatture_sdi u
                        WHERE u.fattura_id = v_id
                        ORDER BY u.tentativo_num DESC
                        LIMIT 1)
        RETURNING t.id, t.tentativo_num INTO v_sdi_id, v_num;

        IF NOT FOUND THEN
            INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id, data_invio, meta)
            VALUES (v_id, 1, v_inviata, now(), v_traccia)
            RETURNING id, tentativo_num INTO v_sdi_id, v_num;
        END IF;

        fattura_id     := v_id;
        fattura_sdi_id := v_sdi_id;
        tentativo_num  := v_num;
        RETURN NEXT;
    END LOOP;
END
$function$

COMMENT ON FUNCTION vendite.fn_dichiara_fatture_inviate(p_fattura_ids bigint[])
IS 'Verbo: l''operatore dichiara che le fatture di p_fattura_ids sono uscite dall''azienda, per una strada che il programma non vede (un invio allo SDI fatto fuori, o un''azienda che dallo SDI non passa). Per ognuna porta a «inviata» il tentativo di invio ancora da inviare (vendite.fatture_sdi), o ne apre uno gia'' inviato se la fattura non ne ha; nel meta del tentativo scrive che e'' una dichiarazione a mano, chi l''ha fatta e quando. Da li'' la fattura e'' inviata per ogni regola che lo chiede (vendite.fn_fattura_inviata_sdi): il numero non si libera piu'', il PDF esce, la mail parte, il cliente la legge nella sua area. Non si torna indietro: un tentativo partito non torna da inviare. Chiede l''azione dichiara_fatture_inviate (script.fn_guard_azione). Blocca le fatture in ordine di id, poi per ognuna chiede il perimetro di chi agisce (fuori perimetro o inesistente: E_FATTURA_NON_TROVATA) e i motivi di script.fn_check_fattura_dichiarabile_inviata, sollevando il primo. Tutte o nessuna. Elenco nullo o vuoto: E_VENDITE_CHIAMATA_NON_VALIDA. Rende una riga per fattura: fattura_id, fattura_sdi_id e tentativo_num del tentativo scritto. Non registra scarti ne'' consegne. SECURITY DEFINER: scrive i tentativi per conto di chi ha l''azione; spegne all''ingresso la porta del recupero dei numeri.';
```

</div>

---
{% include-markdown "signature-core.md" %}
