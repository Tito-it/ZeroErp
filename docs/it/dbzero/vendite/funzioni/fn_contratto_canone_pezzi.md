{% include-markdown "it/dbzero/vendite/manual/fn_contratto_canone_pezzi.md" %}
# ⚙️ Funzione `fn_contratto_canone_pezzi`

```sql
CREATE FUNCTION fn_contratto_canone_pezzi(p_contratto_id bigint, p_articolo_id uuid, p_riga_id bigint, p_data_giro date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_contratto_canone_pezzi(p_contratto_id bigint, p_articolo_id uuid, p_riga_id bigint, p_data_giro date)
 RETURNS TABLE(periodo_dal date, periodo_al date, competenza_mese date, frazione numeric, periodo_intero_dal date, periodo_intero_al date, segment_key character varying, periodicita character varying, generazione character varying, uom_id bigint, fonte_quantita_attesa character varying, conta_dal_calendario character varying, listino_versione_id bigint, scarto text)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: i pezzi di canone di UNA fonte del contratto maturati a p_data_giro
--   e non ancora addebitati. La fonte e' una riga del contratto
--   (p_riga_id), o una quota fissa del listino (p_riga_id NULL,
--   p_articolo_id).
-- Si cammina dall'inizio del contratto, un periodo alla volta:
--   · un tratto gia' addebitato si salta, e si riparte dal giorno dopo:
--     un buco fra due pezzi addebitati si vede;
--   · versione di listino, quota e periodicita' sono quelle del giorno
--     d'inizio del pezzo;
--   · una quota che il listino non ha (ancora, o piu') non si addebita e non
--     e' uno scarto; quando entra, si comincia dal primo periodo di
--     calendario che comincia con la versione nuova;
--   · senza una versione quel giorno il prezzo non c'e': una riga con lo
--     scarto LISTINO_MANCANTE per tutto il tratto scoperto, poi si passa
--     alla versione successiva. Il tratto resta scoperto: se il listino lo
--     copre dopo, al giro successivo si addebita.
--   Una riga col prezzo suo non guarda il listino.
DECLARE
    v_c            record;
    v_q            record;
    v_p            record;
    v_prefisso     vendite.commesse_attivita.segment_key%TYPE;
    v_art_chiave   catalogo.articoli.id%TYPE;
    -- nudo: i tratti gia' addebitati, nessuna colonna di questo tipo
    v_coperti      datemultirange;
    v_d            vendite.commesse_attivita.competenza_dal%TYPE;
    v_prossima     vendite.listini_versioni.valido_dal%TYPE;
    v_limite       vendite.commesse_attivita.competenza_al%TYPE;
    v_versione     vendite.listini_versioni.id%TYPE;
    v_versione_p   vendite.listini_versioni.id%TYPE;
    v_per          vendite.contratti_righe.periodicita%TYPE;
    v_uom          catalogo.articoli.uom_id%TYPE;
    v_fonte        vendite.contratti_righe.fonte_quantita_attesa%TYPE;
    v_calendario   catalogo.unita_misura.conta_dal_calendario%TYPE;
    v_scarto       text;                -- nudo: vedi la colonna scarto
    v_salta        boolean;             -- nudo: si passa alla versione dopo
    v_continua     boolean := true;     -- nudo: il pezzo comincia a v_d, anche a meta' periodo
    v_presente     boolean;             -- nudo: la quota era a listino? NULL = non si sa ancora
BEGIN
    SELECT c.uid, c.listino_id, c.listino_versione_id AS fissata,
           c.valido_dal, c.valido_al, c.mese_partenza_canone AS mese,
           coalesce(cr.generazione_canone, c.generazione_canone) AS generazione,
           cr.id AS riga_id, cr.periodicita, cr.fonte_quantita_attesa AS fonte,
           a.uom_id, um.conta_dal_calendario AS calendario,
           (c.listino_id IS NOT NULL AND cr.prezzo_unitario IS NULL) AS dal_listino
      INTO v_c
      FROM vendite.contratti c
      JOIN catalogo.articoli a ON a.id = p_articolo_id
      LEFT JOIN catalogo.unita_misura um ON um.id = a.uom_id
      LEFT JOIN vendite.contratti_righe cr ON cr.id = p_riga_id AND cr.contratto_id = c.id
     WHERE c.id = p_contratto_id;

    -- Niente da camminare: contratto o riga che non si vedono, o una quota
    -- del listino su un contratto senza listino.
    IF NOT FOUND
       OR (p_riga_id IS NOT NULL AND v_c.riga_id IS NULL)
       OR (p_riga_id IS NULL AND v_c.listino_id IS NULL) THEN
        RETURN;
    END IF;

    -- La chiave della quota fissa nomina l'ARTICOLO, non la riga di
    -- listino: una versione nuova cambia la riga, non la quota. La riga
    -- propria del contratto si nomina da se': l'articolo non entra.
    v_art_chiave := CASE WHEN p_riga_id IS NULL THEN p_articolo_id END;
    v_prefisso := script.fn_segment_key('CONTRATTO', v_c.uid::text, p_riga_id, NULL, v_art_chiave);

    -- I tratti gia' addebitati: le righe del canone, non le rettifiche. I
    -- componenti di un kit hanno la base del pezzo e contano.
    SELECT coalesce(range_agg(daterange(ca.competenza_dal, ca.competenza_al, '[]')), '{}')
      INTO v_coperti
      FROM vendite.commesse_attivita ca
     WHERE ca.sorgente_tipo_id = (SELECT so.id FROM config.sorgenti so WHERE so.codice_interno = 'CONTRATTO')
       AND ca.sorgente_id = p_contratto_id
       AND ca.segment_base::text ~>=~ (v_prefisso || ':D:')
       AND ca.segment_base::text ~<~ (v_prefisso || ':D;')
       AND ca.segment_key::text !~ '#STO'
       AND ca.tipo_movimento = 'NORMALE'
       AND ca.quantita > 0
       AND ca.stato_emissione <> 'ANNULLATA';

    v_d := v_c.valido_dal;

    <<cammino>>
    LOOP
        EXIT cammino WHEN v_d > p_data_giro
                       OR (v_c.valido_al IS NOT NULL AND v_d > v_c.valido_al);

        IF v_coperti @> v_d THEN
            SELECT upper(r) INTO v_d FROM unnest(v_coperti) r WHERE r @> v_d;
            v_continua := true;
            v_presente := true;
            CONTINUE cammino;
        END IF;

        -- Che cosa vale oggi, al giorno v_d. Di partenza, la riga.
        v_versione   := NULL;
        v_scarto     := NULL;
        v_salta      := false;
        v_per        := v_c.periodicita;
        v_uom        := v_c.uom_id;
        v_fonte      := v_c.fonte;
        v_calendario := v_c.calendario;

        IF v_c.dal_listino THEN
            v_versione := vendite.fn_listino_versione_alla_data(v_c.listino_id, v_c.fissata, v_d);

            IF v_versione IS NULL THEN
                v_salta := true;
                IF p_riga_id IS NULL AND v_presente IS NULL THEN
                    -- Nessuna versione vista finora: la quota si aspettava
                    -- se sta nella versione piu' vicina.
                    v_presente := EXISTS (
                        SELECT 1
                          FROM (SELECT lv.id
                                  FROM vendite.listini_versioni lv
                                  JOIN config.stati_doc_listino_versioni s
                                    ON s.id = lv.stato_doc_listino_versione_id AND NOT s.iniziale
                                 WHERE lv.listino_id = v_c.listino_id
                                   AND lv.attivo IS TRUE
                                 ORDER BY abs(lv.valido_dal - v_d), lv.id
                                 LIMIT 1) vicina
                          CROSS JOIN LATERAL vendite.fn_listino_quote_fisse(vicina.id, p_articolo_id));
                END IF;
                IF p_riga_id IS NOT NULL OR v_presente THEN
                    v_scarto := 'LISTINO_MANCANTE';
                END IF;

            ELSIF p_riga_id IS NULL THEN
                SELECT * INTO v_q
                  FROM vendite.fn_listino_quote_fisse(v_versione, p_articolo_id)
                 LIMIT 1;
                v_presente := FOUND;
                v_scarto := CASE
                    WHEN NOT v_presente THEN NULL
                    WHEN v_q.periodicita IS NULL THEN 'SENZA_PERIODICITA'
                    WHEN v_q.fonte_quantita_attesa = 'DURATA'
                         AND v_q.conta_dal_calendario IS NULL THEN 'DURATA_SENZA_CALENDARIO' END;
                v_salta := NOT v_presente OR v_scarto IS NOT NULL;
                IF v_presente THEN
                    v_per        := v_q.periodicita;
                    v_uom        := v_q.uom_id;
                    v_fonte      := v_q.fonte_quantita_attesa;
                    v_calendario := v_q.conta_dal_calendario;
                END IF;
            END IF;
        END IF;

        -- Fin dove si puo' arrivare: la fine del contratto, o il prossimo
        -- tratto gia' addebitato.
        SELECT least(v_c.valido_al, min(lower(r)) - 1)
          INTO v_limite
          FROM unnest(v_coperti) r
         WHERE lower(r) > v_d;

        IF v_salta THEN
            -- Alla versione successiva. A prezzi bloccati non ce n'e' una.
            SELECT min(lv.valido_dal)
              INTO v_prossima
              FROM vendite.listini_versioni lv
              JOIN config.stati_doc_listino_versioni s
                ON s.id = lv.stato_doc_listino_versione_id AND NOT s.iniziale
             WHERE v_c.fissata IS NULL
               AND lv.listino_id = v_c.listino_id
               AND lv.attivo IS TRUE
               AND lv.valido_dal > v_d;
            -- least ignora il NULL: senza un limite, la versione successiva.
            v_prossima := least(v_prossima, v_limite + 1);

            -- Anticipati: il pezzo che comincia oggi e' gia' dovuto. Normali:
            -- lo scoperto si dice quando il mese e' finito.
            IF v_scarto IS NOT NULL
               AND (v_c.generazione = 'INIZIO_PERIODO' OR script.fn_fine_mese_di(v_d) < p_data_giro) THEN
                periodo_dal           := v_d;
                periodo_al            := v_prossima - 1;
                competenza_mese       := script.fn_mese_di(p_data_giro);
                frazione              := NULL;
                periodo_intero_dal    := NULL;
                periodo_intero_al     := NULL;
                segment_key           := NULL;
                periodicita           := v_per;
                generazione           := v_c.generazione;
                uom_id                := v_uom;
                fonte_quantita_attesa := v_fonte;
                conta_dal_calendario  := v_calendario;
                listino_versione_id   := v_versione;
                scarto                := v_scarto;
                RETURN NEXT;
            END IF;

            EXIT cammino WHEN v_prossima IS NULL;
            v_d := v_prossima;
            v_continua := false;
            CONTINUE cammino;
        END IF;

        -- Si arriva da un tratto senza prezzi o senza la quota: il primo
        -- periodo e' quello di calendario che comincia con questa versione.
        IF NOT v_continua THEN
            SELECT p.periodo_intero_dal, p.periodo_intero_al
              INTO v_p
              FROM vendite.fn_canone_periodi(v_d, NULL, v_per, v_c.mese, 'INIZIO_PERIODO', v_d, v_d) p
             LIMIT 1;
            IF v_p.periodo_intero_dal < v_d THEN
                v_d := v_p.periodo_intero_al + 1;
                CONTINUE cammino;
            END IF;
            v_continua := true;
        END IF;

        -- Il periodo di calendario che contiene v_d, da v_d in poi: un pezzo,
        -- o due se scavalca la fine dell'anno.
        FOR v_p IN
            SELECT p.*
              FROM vendite.fn_canone_periodi(v_d, v_limite, v_per, v_c.mese, 'INIZIO_PERIODO', v_d, v_d) p
        LOOP
            -- Normali: dovuto quando il periodo e' finito. I periodi dopo
            -- finiscono dopo: si esce.
            EXIT cammino WHEN v_c.generazione = 'FINE_PERIODO'
                          AND least(v_p.periodo_intero_al, v_limite) >= p_data_giro;

            -- Il pezzo dell'anno nuovo prende la versione del suo primo
            -- giorno. Se li' la quota non c'e' piu', o ha un altro periodo, si
            -- riparte da quel giorno.
            IF v_p.periodo_dal > v_d AND v_c.dal_listino THEN
                v_versione_p := vendite.fn_listino_versione_alla_data(
                    v_c.listino_id, v_c.fissata, v_p.periodo_dal);
                IF v_versione_p IS DISTINCT FROM v_versione THEN
                    IF v_versione_p IS NULL THEN
                        v_d := v_p.periodo_dal;
                        CONTINUE cammino;
                    END IF;
                    IF p_riga_id IS NULL THEN
                        SELECT * INTO v_q
                          FROM vendite.fn_listino_quote_fisse(v_versione_p, p_articolo_id)
                         LIMIT 1;
                        IF NOT FOUND OR v_q.periodicita IS DISTINCT FROM v_per THEN
                            v_d := v_p.periodo_dal;
                            CONTINUE cammino;
                        END IF;
                        v_uom        := v_q.uom_id;
                        v_fonte      := v_q.fonte_quantita_attesa;
                        v_calendario := v_q.conta_dal_calendario;
                    END IF;
                    v_versione := v_versione_p;
                END IF;
            END IF;

            periodo_dal           := v_p.periodo_dal;
            periodo_al            := v_p.periodo_al;
            competenza_mese       := script.fn_mese_di(p_data_giro);
            frazione              := v_p.frazione;
            periodo_intero_dal    := v_p.periodo_intero_dal;
            periodo_intero_al     := v_p.periodo_intero_al;
            segment_key           := script.fn_segment_key('CONTRATTO', v_c.uid::text, p_riga_id, v_p.periodo_dal, v_art_chiave);
            periodicita           := v_per;
            generazione           := v_c.generazione;
            uom_id                := v_uom;
            fonte_quantita_attesa := v_fonte;
            conta_dal_calendario  := v_calendario;
            listino_versione_id   := v_versione;
            scarto                := NULL;
            RETURN NEXT;

            -- Il giorno dopo l'ultimo pezzo uscito.
            v_prossima := v_p.periodo_al + 1;
        END LOOP;

        v_d := v_prossima;
    END LOOP cammino;
END;
$function$

COMMENT ON FUNCTION vendite.fn_contratto_canone_pezzi(p_contratto_id bigint, p_articolo_id uuid, p_riga_id bigint, p_data_giro date)
IS 'I pezzi di canone di una fonte di un contratto, maturati alla data del giro e non ancora addebitati. La fonte e'' una riga del contratto (p_riga_id) oppure, con p_riga_id NULL, la quota fissa del listino sull''articolo p_articolo_id. Cammina dall''inizio del contratto un periodo alla volta: i tratti gia'' addebitati (attivita'' di commessa vive e positive della stessa fonte) si saltano, quindi un buco fra due pezzi si vede; la versione di listino (vendite.fn_listino_versione_alla_data), la presenza della quota (vendite.fn_listino_quote_fisse) e la sua periodicita'' sono quelle del giorno d''inizio del pezzo. Se la periodicita'' cambia, la nuova parte dal giorno dopo l''ultimo periodo. Una quota che entra nel listino comincia dal primo periodo di calendario che inizia con la versione nuova; una che esce smette, senza scarto. Una riga col prezzo suo, o un contratto senza listino, non guarda le versioni. Periodi, giorni e taglio di fine anno sono di vendite.fn_canone_periodi. scarto NULL = un pezzo da addebitare, con segment_key (la chiave del push); altrimenti una riga per tratto, senza frazione ne'' chiave: LISTINO_MANCANTE (nessuna versione in vigore dal giorno periodo_dal; periodo_al e'' il giorno prima della versione successiva, NULL se non c''e''), SENZA_PERIODICITA e DURATA_SENZA_CALENDARIO (la quota di quella versione non si puo'' addebitare). Il tratto scartato resta scoperto: si addebita al primo giro in cui il listino lo copre. Lettore: vendite.fn_contratti_addebiti_maturati_con_provenienza. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
