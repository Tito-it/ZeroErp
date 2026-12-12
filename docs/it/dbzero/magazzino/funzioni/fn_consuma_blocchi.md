{% include-markdown "it/dbzero/magazzino/manual/fn_consuma_blocchi.md" %}
# ⚙️ Funzione `fn_consuma_blocchi`

```sql
CREATE FUNCTION fn_consuma_blocchi(p_movimento_id bigint, p_soggetto_ruolo_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.fn_consuma_blocchi(p_movimento_id bigint, p_soggetto_ruolo_id bigint)
 RETURNS numeric
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: consumare i blocchi manuali aperti del beneficiario di un'uscita
--   appena scritta, sullo stesso articolo e magazzino, dal piu' vecchio,
--   fino alla quantita' uscita.
-- Ritorna: la quantita' consumata; zero se non c'e' un beneficiario o non
--   ha blocchi.
-- ⚠️ Si chiama DOPO la primitiva, nella stessa transazione: la coppia e'
--   gia' sotto lucchetto. Il FOR UPDATE ferma chi sta liberando il blocco.
DECLARE
    v_mov      magazzino.movimenti%ROWTYPE;
    v_blocco   magazzino.movimenti_attesi%ROWTYPE;
    v_resta    magazzino.movimenti.qta%TYPE;
    v_presa    magazzino.movimenti_attesi.consumo_qta%TYPE;
BEGIN
    IF p_movimento_id IS NULL OR p_movimento_id <= 0
       OR (p_soggetto_ruolo_id IS NOT NULL AND p_soggetto_ruolo_id <= 0) THEN
        PERFORM script.fn_log_and_raise_error('magazzino', 'magazzino.fn_consuma_blocchi',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'movimento obbligatorio e maggiore di zero; beneficiario, se c''e'', maggiore di zero',
                               'p_movimento_id', p_movimento_id, 'p_soggetto_ruolo_id', p_soggetto_ruolo_id),
            NULL::uuid, 'magazzino.fn_consuma_blocchi',
            'p_movimento_id (obbligatorio, maggiore di zero), p_soggetto_ruolo_id (se passato, maggiore di zero)');
    END IF;
    IF p_soggetto_ruolo_id IS NULL THEN
        RETURN 0;            -- nessun beneficiario: nessun blocco e' suo
    END IF;

    SELECT m.* INTO v_mov FROM magazzino.movimenti m WHERE m.id = p_movimento_id;
    IF NOT FOUND OR v_mov.qta > 0 OR v_mov.storno_di_movimento_id IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error('magazzino', 'magazzino.fn_consuma_blocchi',
            'E_MAG_USCITA_NON_VALIDA',
            jsonb_build_object('detail', 'consuma i blocchi solo un''uscita scritta che non e'' uno storno',
                               'p_movimento_id', p_movimento_id, 'qta', v_mov.qta,
                               'storno_di_movimento_id', v_mov.storno_di_movimento_id),
            NULL::uuid, p_movimento_id::text,
            'serve un''uscita del registro, non uno storno');
    END IF;

    v_resta := -v_mov.qta;
    FOR v_blocco IN
        SELECT a.*
          FROM magazzino.movimenti_attesi a
         WHERE a.magazzino_id      = v_mov.magazzino_id
           AND a.articolo_id       = v_mov.articolo_id
           AND a.soggetto_ruolo_id = p_soggetto_ruolo_id
           AND a.sorgente_tipo_id IS NULL
           AND a.stato             = 'APERTA'
           AND a.qta               < 0
         ORDER BY a.id
           FOR UPDATE
    LOOP
        EXIT WHEN v_resta <= 0;
        v_presa := LEAST(v_resta, -v_blocco.qta);

        UPDATE magazzino.movimenti_attesi a
           SET stato                     = 'CHIUSA',
               data_chiusura             = now(),
               consumato_da_movimento_id = p_movimento_id,
               consumo_qta               = v_presa
         WHERE a.id = v_blocco.id;

        IF v_presa < -v_blocco.qta THEN
            INSERT INTO magazzino.movimenti_attesi
                   (articolo_id, magazzino_id, qta, causale_id, stato, data_prevista,
                    soggetto_ruolo_id, nota, meta)
            VALUES (v_blocco.articolo_id, v_blocco.magazzino_id, v_blocco.qta + v_presa,
                    v_blocco.causale_id, 'APERTA', v_blocco.data_prevista,
                    v_blocco.soggetto_ruolo_id, v_blocco.nota,
                    v_blocco.meta || jsonb_build_object('residuo_del_blocco', v_blocco.id));
        END IF;
        v_resta := v_resta - v_presa;
    END LOOP;

    RETURN -v_mov.qta - v_resta;
END;
$function$

COMMENT ON FUNCTION magazzino.fn_consuma_blocchi(p_movimento_id bigint, p_soggetto_ruolo_id bigint)
IS 'Consuma i blocchi manuali aperti del beneficiario di un''uscita appena scritta: stesso articolo, stesso magazzino, stesso soggetto nel suo ruolo, dal piu'' vecchio, fino alla quantita'' uscita. Ogni blocco toccato si CHIUDE con il movimento che l''ha consumato (consumato_da_movimento_id) e quanto ne ha preso (consumo_qta); se ne resta, il residuo e'' un blocco NUOVO con lo stesso beneficiario, la stessa nota e la stessa data, e in meta residuo_del_blocco. Un blocco con la sola nota non e'' di nessuno e non si consuma. Senza beneficiario non fa niente. Ritorna la quantita'' consumata. Vuole identificativi maggiori di zero (E_MAG_CHIAMATA_NON_VALIDA) e un''uscita scritta nel registro che non sia uno storno (E_MAG_USCITA_NON_VALIDA). SECURITY DEFINER, RISERVATA: la chiama chi scrive le uscite di un documento, dopo la primitiva e nella stessa transazione. Il contrario e'' magazzino.fn_riapri_blocchi_consumati.';
```

</div>

---
{% include-markdown "signature-core.md" %}
