{% include-markdown "it/dbzero/vendite/manual/fn_snapshot_indirizzi_fattura.md" %}
# ⚙️ Funzione `fn_snapshot_indirizzi_fattura`

```sql
CREATE FUNCTION fn_snapshot_indirizzi_fattura(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_snapshot_indirizzi_fattura(p_fattura_id bigint)
 RETURNS TABLE(inserted_rows integer, updated_rows integer)
 LANGUAGE plpgsql
AS $function$
-- Scopo: fissare lo snapshot degli indirizzi di UNA fattura,
--        risolvendoli dall'anagrafica del cliente del billing
--        account di testata. Deterministica e fail-loud: se manca
--        un indirizzo obbligatorio la fattura si ferma qui.
-- Uso:   task snapshot_indirizzi_lotto (step DRAFT), via il
--        wrapper di lotto vendite.fn_snapshot_indirizzi_lotto.
DECLARE
    v_soggetto_ruolo_id  anagrafiche.billing_account.soggetto_ruolo_id%TYPE;
    v_istanza_utility_id anagrafiche.billing_account.istanza_utility_id%TYPE;
    v_tipo               record;
    v_res                record;
    v_is_insert          boolean;
    v_inserted           integer := 0;
    v_updated            integer := 0;
    v_tipi_presenti      config.tipi_indirizzi.id%TYPE[];
    v_mancanti           text[];
BEGIN
    -- ===== Guard parametro =====
    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_snapshot_indirizzi_fattura', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_fattura_id', 'valore', p_fattura_id),
            NULL::uuid, 'p_fattura_id obbligatorio e > 0');
    END IF;

    -- ===== Controparte: il BA di TESTATA, cosi' com'e' =====
    -- In gerarchia e' gia' il BA padre: ce l'ha messo
    -- fn_build_fattura_key. Qui non si guarda parent_account_id,
    -- e non e' una dimenticanza — e' la decisione.
    SELECT ba.soggetto_ruolo_id, ba.istanza_utility_id
      INTO v_soggetto_ruolo_id, v_istanza_utility_id
      FROM vendite.fatture f
      JOIN anagrafiche.billing_account ba ON ba.id = f.billing_account_id
     WHERE f.id = p_fattura_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_snapshot_indirizzi_fattura', 'E_FATTURA_NON_TROVATA',
            jsonb_build_object('fattura_id', p_fattura_id),
            NULL::uuid, p_fattura_id::text);
    END IF;

    -- ===== Un giro per ogni tipo ammesso in ambito FATTURA =====
    -- L'elenco viene dal seed, non dal codice: vedi testata.
    FOR v_tipo IN
        SELECT a.tipo_indirizzo_id
          FROM config.tipi_indirizzi_allowed a
         WHERE a.ambito = 'FATTURA'
           AND a.attivo IS TRUE
         ORDER BY a.tipo_indirizzo_id
    LOOP
        -- Il tipo dello slot su istanza, ruolo e soggetto; se manca
        -- ovunque, il ripiego dichiarato sullo slot.
        SELECT r.snapshot, r.origine_indirizzo_id, r.origine_soggetto_ruolo_id
          INTO v_res
          FROM script.fn_resolve_indirizzo_slot(
                   'FATTURA',
                   v_tipo.tipo_indirizzo_id,
                   v_soggetto_ruolo_id,
                   v_istanza_utility_id) r;

        -- Zero righe = quello slot non e' risolvibile per questo
        -- cliente. Non e' un errore: se sia obbligatorio si
        -- decide dopo il ciclo, sul seed.
        CONTINUE WHEN NOT FOUND;

        v_is_insert := NULL;

        INSERT INTO vendite.fatture_indirizzi (
                    fattura_id, tipo_indirizzo_id, snapshot,
                    origine_indirizzo_id, origine_soggetto_ruolo_id)
        VALUES (p_fattura_id, v_tipo.tipo_indirizzo_id, v_res.snapshot,
                v_res.origine_indirizzo_id, v_res.origine_soggetto_ruolo_id)
        ON CONFLICT (fattura_id, tipo_indirizzo_id) DO UPDATE
           SET snapshot                  = EXCLUDED.snapshot,
               origine_indirizzo_id      = EXCLUDED.origine_indirizzo_id,
               origine_soggetto_ruolo_id = EXCLUDED.origine_soggetto_ruolo_id
         WHERE vendite.fatture_indirizzi.snapshot
                   IS DISTINCT FROM EXCLUDED.snapshot
            OR vendite.fatture_indirizzi.origine_indirizzo_id
                   IS DISTINCT FROM EXCLUDED.origine_indirizzo_id
            OR vendite.fatture_indirizzi.origine_soggetto_ruolo_id
                   IS DISTINCT FROM EXCLUDED.origine_soggetto_ruolo_id
        RETURNING (xmax = 0) INTO v_is_insert;

        -- xmax = 0 -> riga inserita; xmax valorizzato -> aggiornata.
        -- Nessuna riga di ritorno -> il WHERE ha filtrato: dato
        -- gia' allineato, nessuno dei due contatori si muove.
        IF v_is_insert IS TRUE THEN
            v_inserted := v_inserted + 1;
        ELSIF v_is_insert IS FALSE THEN
            v_updated := v_updated + 1;
        END IF;
    END LOOP;

    -- ===== Obbligatori mancanti: fail-loud =====
    -- Si guarda il contenuto della tabella, che e' la stessa
    -- domanda del guard di uscita dalla bozza: due punti che rispondono
    -- alla stessa cosa devono leggere la stessa cosa.
    SELECT array_agg(fi.tipo_indirizzo_id)
      INTO v_tipi_presenti
      FROM vendite.fatture_indirizzi fi
     WHERE fi.fattura_id = p_fattura_id;

    v_mancanti := script.fn_indirizzi_obbligatori_mancanti(
                      'FATTURA', v_tipi_presenti);

    IF COALESCE(array_length(v_mancanti, 1), 0) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_snapshot_indirizzi_fattura',
            'E_INDIRIZZO_FATTURA_MANCANTE',
            jsonb_build_object(
                'fattura_id',         p_fattura_id,
                'soggetto_ruolo_id',  v_soggetto_ruolo_id,
                'istanza_utility_id', v_istanza_utility_id,
                'mancanti',           v_mancanti),
            NULL::uuid,
            p_fattura_id::text,
            v_soggetto_ruolo_id::text,
            v_istanza_utility_id::text);
    END IF;

    RETURN QUERY SELECT v_inserted, v_updated;
END;
$function$

COMMENT ON FUNCTION vendite.fn_snapshot_indirizzi_fattura(p_fattura_id bigint)
IS 'Fissa lo snapshot degli indirizzi di UNA fattura dall''anagrafica del cliente del billing account di TESTATA, che in una gerarchia e'' gia'' il padre. Risolve sempre dall''anagrafica e mai dai documenti sorgente: una fattura ne aggrega molti, e le attivita'' senza sorgente non hanno snapshot. Slot da riempire, obbligatorieta'' e ripiego vengono da config.tipi_indirizzi_allowed (ambito FATTURA); ogni slot lo risolve script.fn_resolve_indirizzo_slot: il tipo dello slot e, se il cliente non lo ha, il ripiego (per la Fatturazione il Domicilio fiscale), scritto nello slot. Upsert idempotente su (fattura_id, tipo_indirizzo_id): a dati invariati e'' un no-op (0, 0) che non tocca l''audit; non cancella mai. Uno slot facoltativo senza indirizzo non da'' riga ne'' errore; uno obbligatorio e'' E_INDIRIZZO_FATTURA_MANCANTE, perche'' il documento e'' fiscale e nel giro notturno non c''e'' un operatore. Lo stato della fattura lo presidia il trigger sulla tabella. Ritorna inserted_rows e updated_rows. SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
