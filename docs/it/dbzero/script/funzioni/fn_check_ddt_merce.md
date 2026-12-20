{% include-markdown "it/dbzero/script/manual/fn_check_ddt_merce.md" %}
# ⚙️ Funzione `fn_check_ddt_merce`

```sql
CREATE FUNCTION fn_check_ddt_merce(p_ddt vendite.ddt)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_ddt_merce(p_ddt vendite.ddt)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: i motivi FISICI che impediscono di emettere una bolla che
--   muove merce. Funzione PURA (fn_check_*): non solleva, non scrive.
-- Consumatori: script.fn_check_ddt_emittibile (la accoda: capability e
--   guard dell'emissione) e vendite.fn_cambia_stato_ddt (solleva il
--   PRIMO motivo con script.fn_raise_primo_motivo_se_presente).
-- Ritorna: [] se la merce puo' uscire (o la bolla non ne muove),
--   altrimenti un array con UN motivo {codice, reason, reason_key,
--   dettaglio, valori}: si esce al primo, gli altri parlerebbero di una
--   bolla che comunque non si emette.
-- Brief: brief-db-magazzino-lotto-3-scarico-da-ddt, sezione 4 (P-6).
DECLARE
    v_causale        config.causali_trasporto.causale_magazzino%TYPE;
    v_stock_negativo magazzino.causali.consente_stock_negativo%TYPE;
    v_beneficiario   vendite.ddt.destinatario_soggetto_ruolo_id%TYPE;
    v_sorgente_tipo  config.sorgenti.id%TYPE;
    v_voce           record;
    v_pos            record;
    v_motivi_riga    jsonb;
    v_primo          jsonb;
BEGIN
    -- 0. Una bolla che non muove merce non ha motivi fisici.
    IF NOT vendite.fn_ddt_muove_merce(p_ddt) THEN
        RETURN '[]'::jsonb;
    END IF;
    v_causale := vendite.fn_ddt_causale_magazzino(p_ddt);
    v_beneficiario := vendite.fn_ddt_beneficiario(p_ddt);

    -- 1. Il magazzino di partenza.
    IF p_ddt.magazzino_id IS NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_DDT_MAGAZZINO_OBBLIGATORIO',
            'reason',     'MAGAZZINO_MANCANTE',
            'reason_key', 'vendite.ddt.azione_reason.magazzino_mancante',
            'dettaglio',  jsonb_build_object('ddt_id', p_ddt.id, 'quale', 'PARTENZA'),
            -- «La bolla non indica il magazzino %s: ...»
            'valori',     jsonb_build_array('di partenza')));
    END IF;

    -- 2. Il magazzino di arrivo, per la bolla di trasferimento.
    IF v_causale = 'TRASF_OUT' AND p_ddt.magazzino_arrivo_id IS NULL THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_DDT_MAGAZZINO_OBBLIGATORIO',
            'reason',     'MAGAZZINO_ARRIVO_MANCANTE',
            'reason_key', 'vendite.ddt.azione_reason.magazzino_arrivo_mancante',
            'dettaglio',  jsonb_build_object('ddt_id', p_ddt.id, 'quale', 'ARRIVO'),
            'valori',     jsonb_build_array('di arrivo')));
    END IF;

    -- 3. I prelievi coprono la quantita' di ogni voce (o la voce e'
    --    automatica: nessuna scelta da fare, il prelievo lo crea il verbo).
    SELECT m.* INTO v_voce
      FROM vendite.fn_ddt_merce_da_movimentare(p_ddt) m
     WHERE (m.prelevata = 0 AND NOT m.automatico)
        OR (m.prelevata > 0 AND m.prelevata <> m.qta)
     ORDER BY m.riga_nr, m.ddt_riga_id, m.ddt_riga_componente_id NULLS FIRST
     LIMIT 1;
    IF FOUND THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_DDT_PRELIEVI_INCOMPLETI',
            'reason',     'PRELIEVI_INCOMPLETI',
            'reason_key', 'vendite.ddt.azione_reason.prelievi_incompleti',
            'dettaglio',  jsonb_build_object('ddt_id', p_ddt.id,
                                             'riga_id', v_voce.ddt_riga_id,
                                             'componente_id', v_voce.ddt_riga_componente_id,
                                             'riga_nr', v_voce.riga_nr,
                                             'attesa', v_voce.qta,
                                             'prelevata', v_voce.prelevata),
            -- «Riga %s della bolla: indicati %s pezzi su %s. ...»
            'valori',     jsonb_build_array(v_voce.riga_nr::text,
                                            trim_scale(v_voce.prelevata)::text,
                                            trim_scale(v_voce.qta)::text)));
    END IF;

    -- 4. Ogni prelievo (e ogni voce automatica, a posizione vuota) lo
    --    accetterebbe la primitiva? La STESSA check che lei chiama.
    FOR v_pos IN
        SELECT m.riga_nr, m.ddt_riga_id, m.articolo_id,
               p.id AS prelievo_id, p.lotto_id, p.asset_id, p.ubicazione_id
          FROM vendite.fn_ddt_merce_da_movimentare(p_ddt) m
          LEFT JOIN vendite.ddt_righe_prelievi p
                 ON p.ddt_riga_id = m.ddt_riga_id
                AND p.ddt_riga_componente_id IS NOT DISTINCT FROM m.ddt_riga_componente_id
         ORDER BY m.riga_nr, m.ddt_riga_id, m.ddt_riga_componente_id NULLS FIRST, p.id
    LOOP
        v_motivi_riga := script.fn_check_riga_magazzino(
                             p_ddt.magazzino_id, v_pos.articolo_id,
                             v_pos.lotto_id, v_pos.asset_id, v_pos.ubicazione_id);
        v_primo := v_motivi_riga -> 0;
        IF v_primo IS NOT NULL THEN
            RETURN jsonb_build_array(jsonb_build_object(
                'codice',     v_primo ->> 'codice',
                -- reason e reason_key sono della BOLLA; il dettaglio della
                -- riga resta nel dettaglio, per chi apre i prelievi.
                'reason',     'MERCE_NON_PRELEVABILE',
                'reason_key', 'vendite.ddt.azione_reason.merce_non_prelevabile',
                'dettaglio',  COALESCE(v_primo -> 'dettaglio', '{}'::jsonb)
                              || jsonb_build_object('ddt_id', p_ddt.id,
                                                    'riga_id', v_pos.ddt_riga_id,
                                                    'riga_nr', v_pos.riga_nr,
                                                    'prelievo_id', v_pos.prelievo_id,
                                                    'riga_reason', v_primo ->> 'reason',
                                                    'riga_reason_key', v_primo ->> 'reason_key'),
                'valori',     COALESCE(v_primo -> 'valori', '[]'::jsonb)));
        END IF;
    END LOOP;

    -- 4-bis. Il giorno della bolla e' ancora aperto per ogni articolo che
    --    esce? L'uscita porta la data della bolla. L'arrivo di un
    --    trasferimento no: si scrive alla consegna, con l'istante di allora.
    SELECT x.articolo_id, script.fn_check_registro_chiuso(p_ddt.magazzino_id, x.articolo_id, p_ddt.data) AS motivi
      INTO v_voce
      FROM (SELECT m.articolo_id, min(m.riga_nr) AS riga_nr
              FROM vendite.fn_ddt_merce_da_movimentare(p_ddt) m
             GROUP BY m.articolo_id) x
     WHERE jsonb_array_length(script.fn_check_registro_chiuso(p_ddt.magazzino_id, x.articolo_id, p_ddt.data)) > 0
     ORDER BY x.riga_nr, x.articolo_id
     LIMIT 1;
    IF FOUND THEN
        v_primo := v_voce.motivi -> 0;
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     v_primo ->> 'codice',
            'reason',     'REGISTRO_CHIUSO',
            'reason_key', 'vendite.ddt.azione_reason.registro_chiuso',
            'dettaglio',  COALESCE(v_primo -> 'dettaglio', '{}'::jsonb)
                          || jsonb_build_object('ddt_id', p_ddt.id),
            'valori',     COALESCE(v_primo -> 'valori', '[]'::jsonb)));
    END IF;

    -- 5. La merce c'e'? Salvo le causali che ammettono la giacenza
    --    negativa, la stessa check della primitiva, in due passate:
    --    ogni POSIZIONE (lotto, seriale, ubicazione) sul solo fisico, poi
    --    ogni ARTICOLO intero, fisico e blocchi. I blocchi stanno alla
    --    grana dell'articolo: chiesti posizione per posizione, due lotti
    --    da 5 con 7 liberi passerebbero tutti e due, e l'emissione si
    --    fermerebbe sul secondo a pulsante acceso.
    --    La bolla si presenta col suo documento, come fa la primitiva:
    --    un'attesa aperta per lei non la ferma. Se il tipo manca dal
    --    catalogo la check non solleva, e nessuna attesa e' sua.
    SELECT s.id INTO v_sorgente_tipo
      FROM config.sorgenti s
     WHERE s.codice_interno = 'DDT_VENDITA';
    SELECT c.consente_stock_negativo INTO v_stock_negativo
      FROM magazzino.causali c
     WHERE c.codice_interno = v_causale;
    IF NOT COALESCE(v_stock_negativo, false) THEN
        FOR v_pos IN
            WITH uscite AS (
                SELECT m.articolo_id, p.lotto_id, p.asset_id, p.ubicazione_id,
                       COALESCE(p.qta, m.qta) AS qta
                  FROM vendite.fn_ddt_merce_da_movimentare(p_ddt) m
                  LEFT JOIN vendite.ddt_righe_prelievi p
                         ON p.ddt_riga_id = m.ddt_riga_id
                        AND p.ddt_riga_componente_id IS NOT DISTINCT FROM m.ddt_riga_componente_id
            )
            SELECT 1 AS passata, u.articolo_id, u.lotto_id, u.asset_id, u.ubicazione_id,
                   sum(u.qta) AS qta_uscita
              FROM uscite u
             WHERE num_nonnulls(u.lotto_id, u.asset_id, u.ubicazione_id) > 0
             GROUP BY u.articolo_id, u.lotto_id, u.asset_id, u.ubicazione_id
            UNION ALL
            SELECT 2, u.articolo_id, NULL, NULL, NULL, sum(u.qta)
              FROM uscite u
             GROUP BY u.articolo_id
             ORDER BY 1, 2, 3 NULLS FIRST, 4 NULLS FIRST, 5 NULLS FIRST
        LOOP
            v_motivi_riga := script.fn_check_disponibilita_uscita(
                                 p_magazzino_id                   => p_ddt.magazzino_id,
                                 p_articolo_id                    => v_pos.articolo_id,
                                 p_qta_uscita                     => v_pos.qta_uscita,
                                 p_sorgente_tipo_id               => v_sorgente_tipo,
                                 p_sorgente_id                    => CASE WHEN v_sorgente_tipo IS NOT NULL THEN p_ddt.id END,
                                 p_lotto_id                       => v_pos.lotto_id,
                                 p_asset_id                       => v_pos.asset_id,
                                 p_ubicazione_id                  => v_pos.ubicazione_id,
                                 p_ignora_blocchi                 => v_pos.passata = 1,
                                 p_beneficiario_soggetto_ruolo_id => v_beneficiario);
            v_primo := v_motivi_riga -> 0;
            IF v_primo IS NOT NULL THEN
                RETURN jsonb_build_array(jsonb_build_object(
                    'codice',     v_primo ->> 'codice',
                    'reason',     'MERCE_NON_DISPONIBILE',
                    'reason_key', 'vendite.ddt.azione_reason.merce_non_disponibile',
                    'dettaglio',  COALESCE(v_primo -> 'dettaglio', '{}'::jsonb)
                                  || jsonb_build_object('ddt_id', p_ddt.id,
                                                        'riga_reason', v_primo ->> 'reason',
                                                        'riga_reason_key', v_primo ->> 'reason_key'),
                    'valori',     COALESCE(v_primo -> 'valori', '[]'::jsonb)));
            END IF;
        END LOOP;
    END IF;

    RETURN '[]'::jsonb;
END;
$function$

COMMENT ON FUNCTION script.fn_check_ddt_merce(p_ddt vendite.ddt)
IS 'I motivi FISICI che impediscono di emettere una bolla che muove merce. PURA, e si esce al primo, nell''ordine: il magazzino di partenza mancante, o quello di arrivo su una bolla di trasferimento (E_DDT_MAGAZZINO_OBBLIGATORIO); una voce che i prelievi non coprono e che non e'' automatica (E_DDT_PRELIEVI_INCOMPLETI); un prelievo che la primitiva rifiuterebbe (il codice di script.fn_check_riga_magazzino); il giorno della bolla chiuso, per un suo articolo, da un inventario registrato (E_MAG_REGISTRO_CHIUSO, reason_key vendite.ddt.azione_reason.registro_chiuso); la merce non disponibile (il codice di script.fn_check_disponibilita_uscita), salvo causale con giacenza negativa ammessa. La disponibilita'' si chiede in due passate: ogni posizione (lotto, seriale, ubicazione) sul solo fisico, poi ogni articolo per il totale della bolla, con i blocchi. I blocchi del destinatario (vendite.fn_ddt_beneficiario) e le attese aperte per la bolla intera non la fermano. Ogni motivo porta {codice, reason, reason_key, dettaglio, valori}: lo solleva vendite.fn_cambia_stato_ddt, e lo accoda script.fn_check_ddt_emittibile per il pulsante «Emetti». Una bolla che non muove merce torna []. L''ubicazione di arrivo non si controlla qui: si compila fino alla consegna.';
```

</div>

---
{% include-markdown "signature-core.md" %}
