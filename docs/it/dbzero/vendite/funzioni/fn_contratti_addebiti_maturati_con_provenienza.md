# ⚙️ Funzione `fn_contratti_addebiti_maturati_con_provenienza`

```sql
CREATE FUNCTION fn_contratti_addebiti_maturati_con_provenienza(p_competenza_mese date, p_billing_account_id bigint, p_contratto_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_contratti_addebiti_maturati_con_provenienza(p_competenza_mese date DEFAULT NULL::date, p_billing_account_id bigint DEFAULT NULL::bigint, p_contratto_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(contratto_id bigint, contratto_uid uuid, riga_id bigint, billing_account_id bigint, utility_id integer, emittente_soggetto_ruolo_id bigint, competenza_dal date, competenza_al date, fatturazione_immediata boolean, segment_key character varying, articolo_id uuid, istanza_utility_id bigint, data_attivita date, uom_id bigint, quantita numeric, qta_operativa numeric, uom_operativa_id bigint, factor_to_base numeric, competenza_mese date, prezzo_snapshot numeric, prezzo_bloccato boolean, meta jsonb, ramo integer, scarto text, origine_prezzo character varying, listino_versione_id bigint, listino_riga_id bigint, prezzo_base_snapshot numeric, tipo_variazione_applicata character varying, valore_variazione_applicata numeric, promo_id bigint, prezzo_contratto_id bigint, categoria_cliente_id_snapshot smallint, classe_utenza_id_snapshot integer)
 LANGUAGE plpgsql
AS $function$
-- Scopo: gli addebiti maturati dei contratti a questo giro e non ancora in
--   commessa, con la PROVENIENZA del prezzo (R-3 di
--   brief-db-provenienza-prezzo-segue-il-prezzo, 2026-11-13): le dieci
--   colonne della riga di commessa, in coda. Il corpo e' quello di
--   vendite.fn_contratti_addebiti_maturati (20261112-01), che ora ne e'
--   la proiezione senza la provenienza (20261113-15).
-- Prima di questa revisione: gli addebiti maturati dei contratti a questo giro e non ancora in
--   commessa, CON gli scartati e il motivo (scarto). Sede unica della regola:
--   la leggono il lister del push (vendite.fn_list_contratti_da_pushare, solo
--   scarto NULL) e la dashboard (vendite.vw_dash_fatturazione_contratti,
--   tutte e due). Tre rami (brief-db-contratto-righe-periodiche-in-commessa
--   §6.12, §6.13):
--   1. UNA_TANTUM: una volta, il giorno di attivazione (come dal 20261013-24);
--   2. CANONE: i pezzi di periodo maturati e non ancora addebitati, da
--      vendite.fn_canone_periodi, per ogni riga a canone del contratto e per
--      ogni quota fissa del listino che il contratto non ritocca;
--   3. STORNO: la parte non goduta di un pezzo addebitato oltre valido_al,
--      come differenza dal gia' stornato (la fine si puo' spostare).
--   Regola completa nell'intestazione dei changeSet 20261030-01 e 20261031-01.
-- rev 2026-10-30 (20261030-01): i tre rami; prima solo UNA_TANTUM.
--   Gli scartati (scarto):
--   · SENZA_PERIODICITA: una fonte a canone senza periodicita' (riga del
--     contratto, o quota fissa del listino);
--   · DURATA_SENZA_CALENDARIO: una fonte a durata su un'unita' che non si
--     conta dal calendario;
--     per questi due una riga per fonte, ramo 3, senza pezzo (competenza,
--     chiave, quantita' NULL);
--   · SENZA_PREZZO: un pezzo (o la una tantum) senza prezzo alla data.
-- Nasce il 2026-10-31 (20261031-02) dal corpo del lister del 20261031-01.
-- rev 2026-10-31 (20261031-13, brief-modello-documento-vendita §17): gli stati del push
--   (emissione, cessazione) dal vocabolario, non 'ATTIVO' e 'CESSATO'.
-- rev 2026-10-31 (20261031-35, brief-db-contratto-righe-periodiche-in-commessa §7.7,
--   L14): i KIT del listino. La quota fissa di un kit si addebita (periodicita'
--   da vendite.listini_kit; senza, scarto SENZA_PERIODICITA); il prezzo del kit
--   che il contratto non negozia (quota fissa, ADESIONE) e' la somma dei
--   componenti del listino (vendite.fn_contratto_kit_componenti); la
--   periodicita' di una quota fissa dalla sede (vendite.fn_listino_periodicita_articolo);
--   una quota fissa che non si eroga a canone esce con lo scarto
--   QUOTA_FISSA_SENZA_CANONE, invece di sparire.
DECLARE
  v_stato_attivo_id     config.stati_doc_contratti.id%TYPE;
  v_stato_cessato_id    config.stati_doc_contratti.id%TYPE;
  v_data_giro           vendite.commesse_attivita.competenza_al%TYPE;
  v_mese_giro           vendite.commesse_attivita.competenza_mese%TYPE;
BEGIN
  IF p_contratto_id IS NOT NULL AND p_contratto_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'vendite', 'fn_contratti_addebiti_maturati', 'E_PUSH_SORGENTE_ID_INVALIDO',
      jsonb_build_object('parametro', 'p_contratto_id', 'valore', p_contratto_id),
      NULL::uuid,
      'p_contratto_id', p_contratto_id::text
    );
  END IF;

  v_stato_attivo_id := script.fn_stato_emissione_id('vendite.contratti'::regclass);

  -- Senza lo stato il filtro non ha un valore: si ferma, come per la
  -- sorgente. Il push non lista mai contratti in uno stato qualunque.
  IF v_stato_attivo_id IS NULL THEN
    PERFORM script.fn_log_and_raise_error(
      'vendite', 'fn_contratti_addebiti_maturati', 'E_CONFIG_MANCANTE',
      jsonb_build_object('config', 'config.stati_doc_contratti.emissione'),
      NULL::uuid, 'stato di emissione (config.stati_doc_contratti.emissione)'
    );
  END IF;

  -- I CESSATO generano i periodi mancanti fino a valido_al, e gli storni (G-2).
  v_stato_cessato_id := script.fn_stato_cessazione_id('vendite.contratti'::regclass);

  IF v_stato_cessato_id IS NULL THEN
    PERFORM script.fn_log_and_raise_error(
      'vendite', 'fn_contratti_addebiti_maturati', 'E_CONFIG_MANCANTE',
      jsonb_build_object('config', 'config.stati_doc_contratti.cessazione'),
      NULL::uuid, 'stato di cessazione (config.stati_doc_contratti.cessazione)'
    );
  END IF;

  -- La data del giro (F-6): l'ultimo giorno del mese chiesto, o l'oggi
  -- aziendale. La competenza delle righe di canone e storno e' il suo mese.
  v_data_giro := CASE
    WHEN p_competenza_mese IS NOT NULL
      THEN script.fn_fine_mese_di(p_competenza_mese)
    ELSE script.fn_data_operativa()
  END;
  v_mese_giro := script.fn_mese_di(v_data_giro);

  RETURN QUERY
  WITH ctr AS (
    -- I contratti del giro: ATTIVO e CESSATO. Il ramo UNA_TANTUM ne tiene
    -- solo gli ATTIVO (sotto).
    SELECT c.id, c.uid, c.numero, c.billing_account_id, c.utility_id,
           c.istanza_utility_id, c.fatturazione_immediata, c.stato_doc_contratto_id,
           c.valido_dal, c.valido_al, c.data, c.generazione_canone, c.mese_partenza_canone,
           anagrafiche.fn_get_emittente_fiscale_id(c.billing_account_id) AS emittente_id,
           lo.listino_versione_id
      FROM vendite.contratti c
      LEFT JOIN LATERAL vendite.fn_documento_listino_operativo('CONTRATTO', c.id) lo ON true
     WHERE c.stato_doc_contratto_id IN (v_stato_attivo_id, v_stato_cessato_id)
       AND (p_billing_account_id IS NULL OR c.billing_account_id = p_billing_account_id)
       AND (p_contratto_id IS NULL OR c.id = p_contratto_id)
  ),
  fonti AS (
    -- Chi si addebita a canone (G-0, F-1). Una riga per articolo e contratto.
    --   · Le righe del contratto: ADESIONE e AGGIUNTA; l'OVERRIDE solo su una
    --     quota fissa (prende il posto della riga di listino che ritocca):
    --     altrove l'OVERRIDE e' solo il prezzo del cliente (F-1).
    --   · Le quote fisse del listino senza una riga del contratto sullo stesso
    --     articolo (un'eccezione la sostituisce o, l'ESCLUSIONE, la toglie):
    --     quantita' 1 per periodo, periodicita' della riga di listino.
    -- Senza periodicita', o a durata su un'unita' che non si conta dal
    -- calendario, la fonte non si puo' addebitare: esce con lo scarto.
    SELECT c.id AS contratto_id, cr.id AS riga_id, cr.articolo_id,
           a.uom_id, cr.periodicita,
           coalesce(cr.generazione_canone, c.generazione_canone) AS generazione,
           cr.fonte_quantita_attesa AS fonte, um.conta_dal_calendario AS calendario,
           cr.quantita AS qta, cr.qta_operativa, cr.uom_operativa_id, cr.factor_to_base,
           cr.prezzo_unitario AS prezzo, NULL::bigint AS listino_riga_id,
           -- La provenienza del prezzo della riga (R-3).
           cr.origine_prezzo AS r_origine, cr.listino_versione_id AS r_versione,
           cr.listino_riga_id AS r_riga, cr.prezzo_resolver_context AS r_contesto,
           c.uid::text AS uid_chiave, 'RIGA'::text AS origine,
           a.is_composito AS kit,
           CASE WHEN cr.periodicita IS NULL THEN 'SENZA_PERIODICITA'
                WHEN cr.fonte_quantita_attesa = 'DURATA' AND um.conta_dal_calendario IS NULL
                  THEN 'DURATA_SENZA_CALENDARIO' END AS scarto
      FROM ctr c
      JOIN vendite.contratti_righe cr
        ON cr.contratto_id = c.id
       AND cr.attivo
       AND cr.tipo_erogazione = 'CANONE'
      JOIN catalogo.articoli a ON a.id = cr.articolo_id
      LEFT JOIN catalogo.unita_misura um ON um.id = a.uom_id
      LEFT JOIN config.listini_tipologie t ON t.id = a.listino_tipologia_id
     WHERE (cr.tipo_eccezione IN ('ADESIONE'::vendite.tipo_eccezione_contratto,
                                  'AGGIUNTA'::vendite.tipo_eccezione_contratto)
            OR (cr.tipo_eccezione = 'OVERRIDE'::vendite.tipo_eccezione_contratto
                AND t.e_quota_fissa IS TRUE))
    UNION ALL
    SELECT q.contratto_id, NULL::bigint, q.articolo_id, q.uom_id, q.periodicita,
           q.generazione, q.fonte, q.calendario, 1::numeric, 1::numeric, q.uom_id, 1::numeric,
           NULL::numeric, q.listino_riga_id,
           NULL::varchar, NULL::bigint, NULL::bigint, NULL::jsonb,
           -- La chiave della quota fissa nomina l'ARTICOLO, non la riga di
           -- listino: una versione nuova cambia la riga, non la quota.
           q.uid::text || ':A:' || q.articolo_id::text, 'LISTINO'::text,
           q.kit,
           -- rev 2026-10-31 (-35): una quota fissa che non si eroga a canone
           -- non sparisce piu': esce con il suo scarto (§7.3, la strada visibile).
           CASE WHEN q.canone IS NOT TRUE THEN 'QUOTA_FISSA_SENZA_CANONE'
                WHEN q.periodicita IS NULL THEN 'SENZA_PERIODICITA'
                WHEN q.fonte = 'DURATA' AND q.calendario IS NULL
                  THEN 'DURATA_SENZA_CALENDARIO' END
      FROM (
        SELECT s.contratto_id, s.uid, s.articolo_id, s.uom_id, s.listino_riga_id, s.kit,
               -- La periodicita' dalla sede (regola del 2, 20261031-32): il kit
               -- da vendite.listini_kit, gli altri dalla riga di listino.
               vendite.fn_listino_periodicita_articolo(s.listino_versione_id, s.articolo_id) AS periodicita,
               s.generazione, er.fonte_quantita_attesa AS fonte, (er.fonte_quantita_attesa IS NOT NULL) AS canone,
               um.conta_dal_calendario AS calendario
          FROM (
            -- Le righe di listino delle quote fisse. Due righe sullo stesso
            -- articolo: vince quella con la periodicita' (ne da' uom e riga).
            (SELECT DISTINCT ON (c.id, lr.articolo_id)
                   c.id AS contratto_id, c.uid, c.listino_versione_id, lr.articolo_id, lr.uom_id,
                   lr.id AS listino_riga_id, false AS kit, c.generazione_canone AS generazione
              FROM ctr c
              JOIN vendite.listini_righe lr
                ON lr.listino_versione_id = c.listino_versione_id
               AND lr.attivo IS TRUE
              JOIN catalogo.articoli a ON a.id = lr.articolo_id
              JOIN config.listini_tipologie t
                ON t.id = a.listino_tipologia_id AND t.e_quota_fissa IS TRUE
             ORDER BY c.id, lr.articolo_id, (lr.periodicita IS NULL), lr.id)
            UNION ALL
            -- rev 2026-10-31 (-35): i KIT di quota fissa del listino. Il kit sul
            -- listino non ha una riga: e' sul listino se ha componenti attivi
            -- nella versione. L'unita' e' quella del kit.
            SELECT DISTINCT c.id, c.uid, c.listino_versione_id, a.id, a.uom_id,
                   NULL::bigint, true, c.generazione_canone
              FROM ctr c
              JOIN vendite.listini_righe_componenti lrc
                ON lrc.listino_versione_id = c.listino_versione_id
               AND lrc.attivo IS TRUE
              JOIN catalogo.articoli a ON a.id = lrc.articolo_padre_id AND a.is_composito IS TRUE
              JOIN config.listini_tipologie t
                ON t.id = a.listino_tipologia_id AND t.e_quota_fissa IS TRUE
          ) s
          LEFT JOIN catalogo.unita_misura um ON um.id = s.uom_id
          -- L'erogazione di default dell'articolo: si addebita da se' solo se e'
          -- un canone. rev 2026-10-31 (-35): LEFT, cosi' l'altra resta visibile.
          LEFT JOIN LATERAL (
            SELECT e.fonte_quantita_attesa
              FROM vendite.fn_articolo_erogazioni(s.articolo_id) e
             WHERE e.e_default IS TRUE AND e.tipo_erogazione = 'CANONE'
             LIMIT 1) er ON true
         WHERE NOT EXISTS (
                 SELECT 1 FROM vendite.contratti_righe cx
                  WHERE cx.contratto_id = s.contratto_id
                    AND cx.articolo_id = s.articolo_id
                    AND cx.attivo)
      ) q
  ),
  fonti_k AS (
    SELECT f.*, script.fn_segment_key('CONTRATTO', f.uid_chiave, f.riga_id) AS prefisso,
           p.mesi
      FROM fonti f
      JOIN config.periodicita p ON p.codice = f.periodicita
     WHERE f.scarto IS NULL
  ),
  una_tantum AS (
    SELECT
      c.id AS contratto_id, c.uid AS contratto_uid, cr.id AS riga_id,
      c.billing_account_id, c.utility_id, c.emittente_id,
      -- Competenza della riga UNA_TANTUM: il giorno di attivazione, in tutte
      -- e due le colonne (D-1 di Tid, 2026-10-13). valido_dal e' NOT NULL.
      c.valido_dal AS competenza_dal, c.valido_dal AS competenza_al,
      c.fatturazione_immediata,
      script.fn_segment_key('CONTRATTO', c.uid::text, cr.id, COALESCE(c.valido_dal, c.data)) AS segment_key,
      cr.articolo_id, c.istanza_utility_id,
      COALESCE(c.valido_dal, c.data) AS data_attivita,
      -- uom_id canonica da catalogo.articoli (fix bug proiezione NULL)
      a.uom_id,
      cr.quantita, cr.qta_operativa, cr.uom_operativa_id,
      COALESCE(cr.factor_to_base, 1::numeric) AS factor_to_base,
      script.fn_mese_di(COALESCE(c.valido_dal, c.data)) AS competenza_mese,
      -- L'ADESIONE non ha un prezzo suo: quello del listino, alla data
      -- dell'attivazione (G-0-ter).
      -- rev 2026-10-31 (-35): il kit aderito, la somma dei componenti del listino.
      COALESCE(cr.prezzo_unitario, CASE WHEN a.is_composito THEN kp.prezzo ELSE rp.prezzo_finale END) AS prezzo,
      -- prezzo_bloccato: dipende dalla RIGA (prezzo valorizzato),
      -- INDIPENDENTE dal flag di corsia.
      (cr.prezzo_unitario IS NOT NULL) AS prezzo_bloccato,
      jsonb_build_object(
        'contratto_numero',    c.numero,
        'tipo_erogazione',     cr.tipo_erogazione,
        'tipo_commessa',       'AUTO',
        'policy_fatturazione', 'DA_DOCUMENTO'
      ) AS meta,
      pv.origine_prezzo AS prov_origine,
      pv.listino_versione_id AS prov_versione,
      pv.listino_riga_id AS prov_riga,
      pv.prezzo_base_snapshot AS prov_base,
      pv.tipo_variazione_applicata AS prov_tipo_var,
      pv.valore_variazione_applicata AS prov_valore_var,
      pv.promo_id AS prov_promo,
      pv.prezzo_contratto_id AS prov_contratto,
      pv.categoria_cliente_id_snapshot AS prov_categoria,
      pv.classe_utenza_id_snapshot AS prov_classe,
      0 AS ramo,
      CASE WHEN COALESCE(cr.prezzo_unitario, CASE WHEN a.is_composito THEN kp.prezzo ELSE rp.prezzo_finale END) IS NULL
           THEN 'SENZA_PREZZO' END AS scarto
    FROM ctr c
    JOIN vendite.contratti_righe cr
      ON cr.contratto_id = c.id
     AND cr.attivo
     -- Si addebitano ADESIONE e AGGIUNTA. L'ESCLUSIONE non si fattura; l'OVERRIDE
     -- e' il prezzo del cliente, se e quando compra (F-1).
     AND cr.tipo_eccezione IN ('ADESIONE'::vendite.tipo_eccezione_contratto,
                               'AGGIUNTA'::vendite.tipo_eccezione_contratto)
     AND cr.tipo_erogazione = 'UNA_TANTUM'
    JOIN catalogo.articoli a ON a.id = cr.articolo_id
    LEFT JOIN LATERAL (
      SELECT r.*
        FROM vendite.fn_resolve_prezzo_listino_v2_esito(
               cr.articolo_id, a.uom_id, c.valido_dal, c.billing_account_id,
               c.utility_id, c.emittente_id, NULL::integer, NULL::uuid,
               NULL::bigint, c.id) r
       WHERE cr.prezzo_unitario IS NULL
         AND a.is_composito IS NOT TRUE
         AND r.esito_codice IS NULL) rp ON true
    -- Il prezzo di un kit che il contratto non negozia: la somma prezzo x
    -- coefficiente dei componenti del listino alla data (D-2). Senza componenti,
    -- o con un componente senza prezzo, nessun prezzo.
    LEFT JOIN LATERAL (
      SELECT CASE WHEN count(*) = 0 OR bool_or(k.prezzo_unitario IS NULL) THEN NULL
                  ELSE sum(k.prezzo_unitario * k.coeff_qta_snapshot) END AS prezzo
        FROM vendite.fn_contratto_kit_componenti(c.id, cr.articolo_id, c.valido_dal) k
       WHERE cr.prezzo_unitario IS NULL
         AND a.is_composito IS TRUE) kp ON true
    -- La provenienza (R-3): della riga se la riga ha il prezzo; COMPONENTI per
    -- il kit a somma; del resolver per l'ADESIONE (to_jsonb del suo risultato
    -- e' il contesto: stesse chiavi).
    LEFT JOIN LATERAL vendite.fn_provenienza_prezzo_esplosa(
      CASE WHEN cr.prezzo_unitario IS NOT NULL THEN cr.origine_prezzo
           WHEN a.is_composito THEN CASE WHEN kp.prezzo IS NOT NULL THEN 'COMPONENTI' END
           ELSE rp.origine END,
      CASE WHEN cr.prezzo_unitario IS NOT NULL THEN cr.listino_versione_id ELSE rp.listino_versione_id END,
      CASE WHEN cr.prezzo_unitario IS NOT NULL THEN cr.listino_riga_id ELSE rp.listino_riga_id END,
      CASE WHEN cr.prezzo_unitario IS NOT NULL THEN cr.prezzo_resolver_context ELSE to_jsonb(rp) END) pv ON true
    WHERE c.stato_doc_contratto_id = v_stato_attivo_id
      AND (c.valido_al IS NULL OR c.valido_al >= COALESCE(p_competenza_mese, (SELECT script.fn_data_operativa())))
      AND (p_competenza_mese IS NULL
           OR script.fn_mese_di(COALESCE(c.valido_dal, c.data)) = p_competenza_mese)
  ),
  canoni AS (
    SELECT
      c.id AS contratto_id, c.uid AS contratto_uid, f.riga_id,
      c.billing_account_id, c.utility_id, c.emittente_id,
      p.periodo_dal AS competenza_dal, p.periodo_al AS competenza_al,
      c.fatturazione_immediata,
      script.fn_segment_key('CONTRATTO', f.uid_chiave, f.riga_id, p.periodo_dal) AS segment_key,
      f.articolo_id, c.istanza_utility_id,
      p.periodo_dal AS data_attivita,
      f.uom_id,
      -- La quantita' del pezzo: a quantita' fissa la riga per la frazione del
      -- periodo; a durata i giorni del pezzo, o i mesi (frazione x mesi), e
      -- il periodo incompleto e' gia' dentro (G-9).
      CASE WHEN f.fonte = 'DURATA' THEN m.misura
           ELSE round(COALESCE(f.qta, 1) * m.misura, 6) END AS quantita,
      CASE WHEN f.fonte = 'DURATA' THEN m.misura
           ELSE round(COALESCE(f.qta_operativa, f.qta, 1) * m.misura, 6) END AS qta_operativa,
      CASE WHEN f.fonte = 'DURATA' THEN f.uom_id
           ELSE COALESCE(f.uom_operativa_id, f.uom_id) END AS uom_operativa_id,
      CASE WHEN f.fonte = 'DURATA' THEN 1::numeric
           ELSE COALESCE(f.factor_to_base, 1::numeric) END AS factor_to_base,
      p.competenza_mese,
      -- Il prezzo: quello della riga (OVERRIDE, AGGIUNTA), o quello del
      -- listino del contratto all'inizio del pezzo (ADESIONE, quota fissa),
      -- con la variazione globale (G-0), alla periodicita' della riga: lo dice il
      -- resolver col contratto esplicito, e per il kit fn_contratto_kit_componenti.
      COALESCE(f.prezzo, CASE WHEN f.kit THEN kp.prezzo ELSE rp.prezzo_finale END) AS prezzo,
      (f.prezzo IS NOT NULL) AS prezzo_bloccato,
      jsonb_build_object(
        'contratto_numero',      c.numero,
        'tipo_erogazione',       'CANONE',
        'fonte_quantita_attesa', f.fonte,
        'periodicita',           f.periodicita,
        'generazione_canone',    f.generazione,
        'periodo_dal',           p.periodo_intero_dal,
        'periodo_al',            p.periodo_intero_al,
        'frazione',              p.frazione,
        'origine_canone',        f.origine,
        'tipo_commessa',         'AUTO',
        'policy_fatturazione',   'DA_DOCUMENTO'
      ) || CASE WHEN f.prezzo IS NULL AND pl.periodicita <> f.periodicita
                -- Il prezzo del listino convertito: prezzo_base_snapshot vale
                -- per questo periodo, prezzo_snapshot per quello della riga.
                THEN jsonb_build_object('periodicita_listino', pl.periodicita)
                ELSE '{}'::jsonb END AS meta,
      pv.origine_prezzo AS prov_origine,
      pv.listino_versione_id AS prov_versione,
      pv.listino_riga_id AS prov_riga,
      pv.prezzo_base_snapshot AS prov_base,
      pv.tipo_variazione_applicata AS prov_tipo_var,
      pv.valore_variazione_applicata AS prov_valore_var,
      pv.promo_id AS prov_promo,
      pv.prezzo_contratto_id AS prov_contratto,
      pv.categoria_cliente_id_snapshot AS prov_categoria,
      pv.classe_utenza_id_snapshot AS prov_classe,
      1 AS ramo,
      CASE WHEN COALESCE(f.prezzo, CASE WHEN f.kit THEN kp.prezzo ELSE rp.prezzo_finale END) IS NULL
           THEN 'SENZA_PREZZO' END AS scarto
    FROM fonti_k f
    JOIN ctr c ON c.id = f.contratto_id
    -- Il «da» del giro (G-2): il giorno dopo l'ultimo pezzo addebitato di
    -- questa fonte (gli storni, negativi, non contano; i componenti di un
    -- kit hanno la base del pezzo e contano).
    LEFT JOIN LATERAL (
      SELECT max(ca.competenza_al) AS al
        FROM vendite.commesse_attivita ca
       WHERE ca.sorgente_tipo_id = (SELECT so.id FROM config.sorgenti so WHERE so.codice_interno = 'CONTRATTO')
         AND ca.sorgente_id = c.id
         AND ca.segment_base::text ~>=~ (f.prefisso || ':M:')
         AND ca.segment_base::text ~<~ (f.prefisso || ':M;')
         AND ca.tipo_movimento = 'NORMALE'
         AND ca.quantita > 0
         AND ca.stato_emissione <> 'ANNULLATA') u ON true
    CROSS JOIN LATERAL vendite.fn_canone_periodi(
      c.valido_dal, c.valido_al, f.periodicita, c.mese_partenza_canone,
      f.generazione, v_data_giro, u.al + 1) p
    CROSS JOIN LATERAL (
      SELECT CASE WHEN f.fonte = 'DURATA' AND f.calendario = 'GIORNO'
                    THEN (p.periodo_al - p.periodo_dal + 1)::numeric
                  WHEN f.fonte = 'DURATA'
                    THEN round(p.frazione * f.mesi, 6)
                  ELSE p.frazione END AS misura) m
    LEFT JOIN LATERAL (
      SELECT r.*
        FROM vendite.fn_resolve_prezzo_listino_v2_esito(
               f.articolo_id, f.uom_id, p.periodo_dal, c.billing_account_id,
               c.utility_id, c.emittente_id, NULL::integer, NULL::uuid,
               NULL::bigint, c.id) r
       WHERE f.prezzo IS NULL
         AND f.kit IS NOT TRUE
         AND r.esito_codice IS NULL) rp ON true
    -- Il kit (quota fissa, ADESIONE): la somma dei componenti all'inizio del pezzo.
    LEFT JOIN LATERAL (
      SELECT CASE WHEN count(*) = 0 OR bool_or(k.prezzo_unitario IS NULL) THEN NULL
                  ELSE sum(k.prezzo_unitario * k.coeff_qta_snapshot) END AS prezzo
        FROM vendite.fn_contratto_kit_componenti(c.id, f.articolo_id, p.periodo_dal) k
       WHERE f.prezzo IS NULL
         AND f.kit IS TRUE) kp ON true
    CROSS JOIN LATERAL (
      SELECT vendite.fn_listino_periodicita_articolo(
               COALESCE(rp.listino_versione_id, c.listino_versione_id), f.articolo_id) AS periodicita) pl
    -- La provenienza (R-3): della riga se la riga ha il prezzo (OVERRIDE,
    -- AGGIUNTA); COMPONENTI per il kit a somma; del resolver per l'ADESIONE e la
    -- quota fissa del listino.
    LEFT JOIN LATERAL vendite.fn_provenienza_prezzo_esplosa(
      CASE WHEN f.prezzo IS NOT NULL THEN f.r_origine
           WHEN f.kit THEN CASE WHEN kp.prezzo IS NOT NULL THEN 'COMPONENTI' END
           ELSE rp.origine END,
      CASE WHEN f.prezzo IS NOT NULL THEN f.r_versione ELSE rp.listino_versione_id END,
      CASE WHEN f.prezzo IS NOT NULL THEN f.r_riga ELSE rp.listino_riga_id END,
      CASE WHEN f.prezzo IS NOT NULL THEN f.r_contesto ELSE to_jsonb(rp) END) pv ON true
  ),
  storni AS (
    -- Lo storno (G-5): un pezzo addebitato che va oltre valido_al si storna
    -- per la parte non goduta, con la stessa regola dei mesi e dei giorni
    -- (F-2): addebitato meno quanto si sarebbe addebitato con la fine nota.
    -- Una riga per ogni riga addebitata (anche i componenti di un kit), al
    -- prezzo addebitato.
    -- La fine si puo' spostare finche' il contratto e' ATTIVO (prima, dopo,
    -- o toglierla): lo storno e' la DIFFERENZA fra il dovuto con la fine di
    -- oggi e quanto e' gia' stornato per quel pezzo. Negativa se la fine
    -- arretra, positiva se avanza o sparisce (si riaddebita). Ogni rettifica
    -- ha la sua chiave: #STO la prima, #STO:<n> le successive.
    SELECT
      -- La riga dello storno e' quella del pezzo che storna: la stessa provenienza.
      c.id AS contratto_id, c.uid AS contratto_uid, ca.sorgente_riga AS riga_id,
      c.billing_account_id, c.utility_id, c.emittente_id,
      CASE WHEN d.quantita < 0 THEN greatest(c.valido_al + 1, ca.competenza_dal)
           ELSE ca.competenza_dal END AS competenza_dal,
      ca.competenza_al,
      c.fatturazione_immediata,
      -- La chiave: la base del pezzo col suffisso, prima dell'eventuale #CMP
      -- del componente.
      (ca.segment_base::text || '#STO'
        || CASE WHEN g.n = 0 THEN '' ELSE ':' || (g.n + 1)::text END
        || substr(ca.segment_key::text, length(ca.segment_base::text) + 1))::varchar AS segment_key,
      ca.articolo_id, ca.istanza_utility_id,
      CASE WHEN d.quantita < 0 THEN greatest(c.valido_al + 1, ca.competenza_dal)
           ELSE ca.competenza_dal END AS data_attivita,
      ca.uom_id,
      d.quantita, d.qta_operativa,
      ca.uom_operativa_id, ca.factor_to_base,
      v_mese_giro AS competenza_mese,
      ca.prezzo_snapshot AS prezzo,
      true AS prezzo_bloccato,
      ca.meta || jsonb_build_object('movimento', 'STORNO_CANONE',
                                    'storno_di_attivita_id', ca.id) AS meta,
      -- La provenienza del pezzo che storna.
      ca.origine_prezzo AS prov_origine,
      ca.listino_versione_id AS prov_versione,
      ca.listino_riga_id AS prov_riga,
      ca.prezzo_base_snapshot AS prov_base,
      ca.tipo_variazione_applicata AS prov_tipo_var,
      ca.valore_variazione_applicata AS prov_valore_var,
      ca.promo_id AS prov_promo,
      ca.contratto_id AS prov_contratto,
      ca.categoria_cliente_id_snapshot AS prov_categoria,
      ca.classe_utenza_id_snapshot AS prov_classe,
      2 AS ramo,
      NULL::text AS scarto
    FROM fonti_k f
    JOIN ctr c ON c.id = f.contratto_id
    -- I pezzi addebitati della fonte: le righe del canone, non le rettifiche.
    JOIN vendite.commesse_attivita ca
      ON ca.sorgente_tipo_id = (SELECT so.id FROM config.sorgenti so WHERE so.codice_interno = 'CONTRATTO')
     AND ca.sorgente_id = c.id
     AND ca.segment_base::text ~>=~ (f.prefisso || ':M:')
     AND ca.segment_base::text ~<~ (f.prefisso || ':M;')
     AND ca.segment_key::text !~ '#STO'
     AND ca.tipo_movimento = 'NORMALE'
     AND ca.quantita > 0
     AND ca.stato_emissione <> 'ANNULLATA'
    -- Le rettifiche gia' scritte per il pezzo: n le conta tutte, anche le
    -- annullate (la chiave resta occupata nella commessa); la somma solo le
    -- vive.
    CROSS JOIN LATERAL (
      SELECT count(*) AS n,
             COALESCE(sum(s.quantita) FILTER (WHERE s.stato_emissione <> 'ANNULLATA'), 0) AS q,
             COALESCE(sum(s.qta_operativa) FILTER (WHERE s.stato_emissione <> 'ANNULLATA'), 0) AS qo
        FROM vendite.commesse_attivita s
       WHERE s.sorgente_tipo_id = ca.sorgente_tipo_id
         AND s.sorgente_id = ca.sorgente_id
         AND s.segment_base = ca.segment_base
         AND s.segment_key::text ~ '#STO'
         AND s.meta ->> 'storno_di_attivita_id' = ca.id::text) g
    -- La misura del pezzo com'era e come sarebbe con la fine di oggi.
    CROSS JOIN LATERAL (
      SELECT x.frazione, (x.periodo_al - x.periodo_dal + 1) AS giorni
        FROM vendite.fn_canone_periodi(c.valido_dal, NULL, f.periodicita,
               c.mese_partenza_canone, 'INIZIO_PERIODO', ca.competenza_dal,
               ca.competenza_dal) x
       WHERE x.periodo_dal = ca.competenza_dal
       LIMIT 1) prima
    LEFT JOIN LATERAL (
      SELECT x.frazione, (x.periodo_al - x.periodo_dal + 1) AS giorni
        FROM vendite.fn_canone_periodi(c.valido_dal, c.valido_al, f.periodicita,
               c.mese_partenza_canone, 'INIZIO_PERIODO', ca.competenza_dal,
               ca.competenza_dal) x
       WHERE x.periodo_dal = ca.competenza_dal
       LIMIT 1) dopo ON true
    CROSS JOIN LATERAL (
      SELECT CASE WHEN f.fonte = 'DURATA' AND f.calendario = 'GIORNO'
                    THEN COALESCE(dopo.giorni, 0)::numeric / prima.giorni
                  ELSE COALESCE(dopo.frazione, 0) / NULLIF(prima.frazione, 0) END AS rapporto) r
    CROSS JOIN LATERAL (
      SELECT round(ca.quantita * r.rapporto, 6) - ca.quantita - g.q AS quantita,
             round(ca.qta_operativa * r.rapporto, 6) - ca.qta_operativa - g.qo AS qta_operativa) d
    -- Solo i pezzi che la fine taglia, o che hanno gia' una rettifica (la
    -- fine e' poi avanzata o sparita).
    WHERE r.rapporto IS NOT NULL
      AND ((c.valido_al IS NOT NULL AND ca.competenza_al > c.valido_al) OR g.n > 0)
  ),
  scartate AS (
    -- Le fonti che non si possono addebitare: una riga per fonte, senza pezzo.
    SELECT
      c.id AS contratto_id, c.uid AS contratto_uid, f.riga_id,
      c.billing_account_id, c.utility_id, c.emittente_id,
      NULL::date AS competenza_dal, NULL::date AS competenza_al,
      c.fatturazione_immediata,
      NULL::varchar AS segment_key,
      f.articolo_id, c.istanza_utility_id,
      NULL::date AS data_attivita,
      f.uom_id,
      NULL::numeric AS quantita, NULL::numeric AS qta_operativa,
      NULL::bigint AS uom_operativa_id, NULL::numeric AS factor_to_base,
      NULL::date AS competenza_mese,
      f.prezzo,
      (f.prezzo IS NOT NULL) AS prezzo_bloccato,
      jsonb_build_object(
        'contratto_numero', c.numero,
        'tipo_erogazione',  'CANONE',
        'origine_canone',   f.origine
      ) AS meta,
      pv.origine_prezzo AS prov_origine,
      pv.listino_versione_id AS prov_versione,
      pv.listino_riga_id AS prov_riga,
      pv.prezzo_base_snapshot AS prov_base,
      pv.tipo_variazione_applicata AS prov_tipo_var,
      pv.valore_variazione_applicata AS prov_valore_var,
      pv.promo_id AS prov_promo,
      pv.prezzo_contratto_id AS prov_contratto,
      pv.categoria_cliente_id_snapshot AS prov_categoria,
      pv.classe_utenza_id_snapshot AS prov_classe,
      3 AS ramo,
      f.scarto
    FROM fonti f
    JOIN ctr c ON c.id = f.contratto_id
    -- La provenienza del prezzo della riga, se ne ha uno.
    LEFT JOIN LATERAL vendite.fn_provenienza_prezzo_esplosa(
      f.r_origine, f.r_versione, f.r_riga, f.r_contesto) pv ON true
    WHERE f.scarto IS NOT NULL
  ),
  tutte AS (
    SELECT * FROM una_tantum
    UNION ALL
    SELECT * FROM canoni
    UNION ALL
    SELECT * FROM storni
    UNION ALL
    SELECT * FROM scartate
  )
  SELECT
    t.contratto_id, t.contratto_uid, t.riga_id,
    t.billing_account_id, t.utility_id, t.emittente_id,
    t.competenza_dal, t.competenza_al,
    t.fatturazione_immediata,
    t.segment_key,
    t.articolo_id, t.istanza_utility_id, t.data_attivita, t.uom_id,
    t.quantita, t.qta_operativa, t.uom_operativa_id, t.factor_to_base,
    t.competenza_mese,
    t.prezzo, t.prezzo_bloccato,
    t.meta,
    t.ramo,
    t.scarto,
    t.prov_origine, t.prov_versione, t.prov_riga, t.prov_base, t.prov_tipo_var,
    t.prov_valore_var, t.prov_promo, t.prov_contratto, t.prov_categoria, t.prov_classe
  FROM tutte t
  -- Le fonti scartate escono sempre. Per i pezzi: una quantita' a zero non e'
  -- un addebito; ed esclusione "gia' inviato": eleggibile solo se MAI
  -- instradata (LIBERA), classificatore condiviso coi rami reason della
  -- capability: vede anche i componenti #CMP e non dipende da
  -- stato_emissione (ALLOCATA basta).
  WHERE t.ramo = 3
     OR (t.quantita <> 0
         AND script.fn_get_stato_push_segment(t.segment_key) = 'LIBERA');
END
$function$

COMMENT ON FUNCTION vendite.fn_contratti_addebiti_maturati_con_provenienza(p_competenza_mese date, p_billing_account_id bigint, p_contratto_id bigint)
IS 'Gli addebiti maturati dei contratti ATTIVO e CESSATO a questo giro e non ancora in commessa, con gli scartati e il motivo (scarto), e la provenienza del prezzo di ciascuno nelle dieci colonne della riga di commessa (origine_prezzo, listino_versione_id, listino_riga_id, prezzo_base_snapshot, tipo_variazione_applicata, valore_variazione_applicata, promo_id, prezzo_contratto_id, categoria_cliente_id_snapshot, classe_utenza_id_snapshot). Sede unica della regola del push dei contratti: la leggono vendite.fn_list_contratti_da_pushare (scarto NULL) e vendite.fn_contratti_addebiti_maturati (la stessa cosa senza la provenienza, per la dashboard). Rami: 0 una tantum, 1 canoni a periodi (vendite.fn_canone_periodi), 2 storni come differenza dal gia'' stornato, 3 fonti scartate (una riga per fonte, senza pezzo). Le fonti del canone sono le righe del contratto (ADESIONE, AGGIUNTA, l''OVERRIDE di una quota fissa) e le quote fisse del listino senza una riga del contratto sullo stesso articolo, kit compresi (quota fissa da vendite.listini_kit, prezzo non negoziato = somma dei componenti da vendite.fn_contratto_kit_componenti; periodicita'' da vendite.fn_listino_periodicita_articolo). Il prezzo del listino lo da'' il resolver col contratto esplicito: con la variazione globale e, per l''ADESIONE, convertito alla periodicita'' della riga; il meta porta periodicita_listino quando e'' diversa. Un articolo che il listino del contratto non ha esce SENZA_PREZZO. Scarto: SENZA_PERIODICITA, DURATA_SENZA_CALENDARIO, QUOTA_FISSA_SENZA_CANONE (ramo 3), SENZA_PREZZO. La provenienza: quella della riga del contratto se la riga ha il prezzo; COMPONENTI per il kit a somma; quella del resolver per l''ADESIONE e la quota fissa del listino; per uno storno quella del pezzo che storna (vendite.fn_provenienza_prezzo_esplosa). Le righe gia'' inviate (script.fn_get_stato_push_segment <> LIBERA) e le quantita'' a zero non escono.';
```

</div>

---
{% include-markdown "signature-core.md" %}
