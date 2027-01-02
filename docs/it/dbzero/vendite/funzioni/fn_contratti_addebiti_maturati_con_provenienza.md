{% include-markdown "it/dbzero/vendite/manual/fn_contratti_addebiti_maturati_con_provenienza.md" %}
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
--   commessa, con gli scartati e il motivo (scarto) e la provenienza del
--   prezzo, le dieci colonne della riga di commessa in coda. Sede unica
--   della regola: la leggono il lister del push
--   (vendite.fn_list_contratti_da_pushare, solo scarto NULL) e, senza la
--   provenienza, vendite.fn_contratti_addebiti_maturati (la dashboard).
-- Tre rami:
--   1. UNA_TANTUM: una volta, il giorno di attivazione;
--   2. CANONE: i pezzi di periodo maturati e non ancora addebitati, per ogni
--      riga a canone del contratto e per ogni quota fissa che il listino ha
--      avuto nella vita del contratto e che il contratto non ritocca.
--      Quali pezzi, e con quale versione e periodicita', lo dice
--      vendite.fn_contratto_canone_pezzi;
--   3. STORNO: la parte non goduta di un pezzo addebitato oltre valido_al,
--      come differenza dal gia' stornato (la fine si puo' spostare). Parte
--      dalle attivita' addebitate, non dal listino di oggi.
-- Gli scartati (scarto):
--   · SENZA_PREZZO, ARTICOLO_NON_A_LISTINO, LISTINO_MANCANTE: un addebito
--     senza prezzo alla sua data (vendite.fn_contratto_prezzo_scarto);
--   · LISTINO_MANCANTE anche di un tratto intero, col suo primo giorno, per
--     una fonte che prende il prezzo dal listino;
--   · SENZA_PERIODICITA, DURATA_SENZA_CALENDARIO, QUOTA_FISSA_SENZA_CANONE:
--     una fonte che non si puo' addebitare, una riga senza pezzo.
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
           c.listino_id, c.listino_versione_id
      FROM vendite.contratti c
     WHERE c.stato_doc_contratto_id IN (v_stato_attivo_id, v_stato_cessato_id)
       AND (p_billing_account_id IS NULL OR c.billing_account_id = p_billing_account_id)
       AND (p_contratto_id IS NULL OR c.id = p_contratto_id)
  ),
  quote AS (
    -- Le quote fisse che il listino ha avuto nella vita del contratto: della
    -- versione fissata a prezzi bloccati, altrimenti di tutte le versioni
    -- attivate che toccano la validita' del contratto. Se e da quando una
    -- quota si addebita lo dice il cammino dei periodi. Quale versione ne da'
    -- l'erogazione e' indifferente: e' un fatto dell'articolo.
    SELECT DISTINCT ON (c.id, q.articolo_id)
           c.id AS contratto_id, q.articolo_id, q.uom_id, q.kit,
           q.fonte_quantita_attesa
      FROM ctr c
      JOIN vendite.listini_versioni lv
        ON lv.listino_id = c.listino_id
       AND CASE WHEN c.listino_versione_id IS NOT NULL
                THEN lv.id = c.listino_versione_id
                ELSE lv.attivo IS TRUE
                     AND lv.validita && daterange(c.valido_dal, c.valido_al, '[]') END
      JOIN config.stati_doc_listino_versioni sv
        ON sv.id = lv.stato_doc_listino_versione_id AND NOT sv.iniziale
     CROSS JOIN LATERAL vendite.fn_listino_quote_fisse(lv.id) q
     ORDER BY c.id, q.articolo_id, lv.valido_dal DESC
  ),
  fonti AS (
    -- Chi si addebita a canone. Una riga per articolo e contratto.
    --   · Le righe del contratto: ADESIONE e AGGIUNTA; l'OVERRIDE solo su una
    --     quota fissa (prende il posto della riga di listino che ritocca):
    --     altrove l'OVERRIDE e' solo il prezzo del cliente.
    --   · Le quote fisse del listino senza una riga del contratto sullo stesso
    --     articolo (un'eccezione la sostituisce o, l'ESCLUSIONE, la toglie):
    --     quantita' 1 per periodo.
    -- Una fonte che non si puo' addebitare esce con lo scarto.
    SELECT c.id AS contratto_id, cr.id AS riga_id, cr.articolo_id, a.uom_id,
           cr.quantita AS qta, cr.qta_operativa, cr.uom_operativa_id, cr.factor_to_base,
           cr.prezzo_unitario AS prezzo,
           -- La provenienza del prezzo della riga.
           cr.origine_prezzo AS r_origine, cr.listino_versione_id AS r_versione,
           cr.listino_riga_id AS r_riga, cr.prezzo_resolver_context AS r_contesto,
           'RIGA'::text AS origine,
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
    SELECT q.contratto_id, NULL::bigint, q.articolo_id, q.uom_id,
           1::numeric, 1::numeric, NULL::bigint, 1::numeric,
           NULL::numeric,
           NULL::varchar, NULL::bigint, NULL::bigint, NULL::jsonb,
           'LISTINO'::text,
           q.kit,
           -- Una quota fissa che non si eroga a canone non sparisce: esce
           -- col suo scarto.
           CASE WHEN q.fonte_quantita_attesa IS NULL THEN 'QUOTA_FISSA_SENZA_CANONE' END
      FROM quote q
     WHERE NOT EXISTS (
             SELECT 1 FROM vendite.contratti_righe cx
              WHERE cx.contratto_id = q.contratto_id
                AND cx.articolo_id = q.articolo_id
                AND cx.attivo)
  ),
  pezzi AS MATERIALIZED (
    -- Letti due volte, da canoni e da scartate.
    SELECT f.contratto_id, f.riga_id, f.articolo_id, f.kit, f.origine,
           f.qta, f.qta_operativa, f.uom_operativa_id, f.factor_to_base,
           f.prezzo, f.r_origine, f.r_versione, f.r_riga, f.r_contesto,
           p.periodo_dal, p.periodo_al, p.competenza_mese, p.frazione,
           p.periodo_intero_dal, p.periodo_intero_al, p.segment_key,
           p.periodicita, p.generazione, p.uom_id, p.fonte_quantita_attesa,
           p.conta_dal_calendario, p.listino_versione_id, p.scarto
      FROM fonti f
     CROSS JOIN LATERAL vendite.fn_contratto_canone_pezzi(
             f.contratto_id, f.articolo_id, f.riga_id, v_data_giro) p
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
           THEN vendite.fn_contratto_prezzo_scarto(
                  c.listino_id, c.listino_versione_id, cr.articolo_id, c.valido_dal) END AS scarto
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
      f.periodo_dal AS competenza_dal, f.periodo_al AS competenza_al,
      c.fatturazione_immediata,
      f.segment_key,
      f.articolo_id, c.istanza_utility_id,
      f.periodo_dal AS data_attivita,
      f.uom_id,
      -- La quantita' del pezzo: a quantita' fissa la riga per la frazione del
      -- periodo; a durata i giorni del pezzo, o i mesi (frazione x mesi), e
      -- il periodo incompleto e' gia' dentro (G-9).
      CASE WHEN f.fonte_quantita_attesa = 'DURATA' THEN m.misura
           ELSE round(COALESCE(f.qta, 1) * m.misura, 6) END AS quantita,
      CASE WHEN f.fonte_quantita_attesa = 'DURATA' THEN m.misura
           ELSE round(COALESCE(f.qta_operativa, f.qta, 1) * m.misura, 6) END AS qta_operativa,
      CASE WHEN f.fonte_quantita_attesa = 'DURATA' THEN f.uom_id
           ELSE COALESCE(f.uom_operativa_id, f.uom_id) END AS uom_operativa_id,
      CASE WHEN f.fonte_quantita_attesa = 'DURATA' THEN 1::numeric
           ELSE COALESCE(f.factor_to_base, 1::numeric) END AS factor_to_base,
      f.competenza_mese,
      -- Il prezzo: quello della riga (OVERRIDE, AGGIUNTA), o quello del
      -- listino del contratto all'inizio del pezzo (ADESIONE, quota fissa),
      -- con la variazione globale (G-0), alla periodicita' della riga: lo dice il
      -- resolver col contratto esplicito, e per il kit fn_contratto_kit_componenti.
      COALESCE(f.prezzo, CASE WHEN f.kit THEN kp.prezzo ELSE rp.prezzo_finale END) AS prezzo,
      (f.prezzo IS NOT NULL) AS prezzo_bloccato,
      jsonb_build_object(
        'contratto_numero',      c.numero,
        'tipo_erogazione',       'CANONE',
        'fonte_quantita_attesa', f.fonte_quantita_attesa,
        'periodicita',           f.periodicita,
        'generazione_canone',    f.generazione,
        'periodo_dal',           f.periodo_intero_dal,
        'periodo_al',            f.periodo_intero_al,
        'frazione',              f.frazione,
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
           THEN vendite.fn_contratto_prezzo_scarto(
                  c.listino_id, c.listino_versione_id, f.articolo_id, f.periodo_dal) END AS scarto
    FROM pezzi f
    JOIN ctr c ON c.id = f.contratto_id
    JOIN config.periodicita per ON per.codice = f.periodicita
    CROSS JOIN LATERAL (
      SELECT CASE WHEN f.fonte_quantita_attesa = 'DURATA' AND f.conta_dal_calendario = 'GIORNO'
                    THEN (f.periodo_al - f.periodo_dal + 1)::numeric
                  WHEN f.fonte_quantita_attesa = 'DURATA'
                    THEN round(f.frazione * per.mesi, 6)
                  ELSE f.frazione END AS misura) m
    LEFT JOIN LATERAL (
      SELECT r.*
        FROM vendite.fn_resolve_prezzo_listino_v2_esito(
               f.articolo_id, f.uom_id, f.periodo_dal, c.billing_account_id,
               c.utility_id, c.emittente_id, NULL::integer, NULL::uuid,
               NULL::bigint, c.id) r
       WHERE f.prezzo IS NULL
         AND f.kit IS NOT TRUE
         AND r.esito_codice IS NULL) rp ON true
    -- Il kit (quota fissa, ADESIONE): la somma dei componenti all'inizio del pezzo.
    LEFT JOIN LATERAL (
      SELECT CASE WHEN count(*) = 0 OR bool_or(k.prezzo_unitario IS NULL) THEN NULL
                  ELSE sum(k.prezzo_unitario * k.coeff_qta_snapshot) END AS prezzo
        FROM vendite.fn_contratto_kit_componenti(c.id, f.articolo_id, f.periodo_dal) k
       WHERE f.prezzo IS NULL
         AND f.kit IS TRUE) kp ON true
    CROSS JOIN LATERAL (
      SELECT vendite.fn_listino_periodicita_articolo(
               COALESCE(rp.listino_versione_id, f.listino_versione_id), f.articolo_id) AS periodicita) pl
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
    WHERE f.scarto IS NULL
  ),
  storni AS (
    -- Lo storno (G-5): un pezzo addebitato che va oltre valido_al si storna
    -- per la parte non goduta, con la stessa regola dei mesi e dei giorni:
    -- addebitato meno quanto si sarebbe addebitato con la fine nota. Il pezzo
    -- si misura com'era quando e' stato addebitato: periodicita', durata e
    -- tratto stanno sulla sua riga, e il listino di oggi non c'entra.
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
    FROM ctr c
    -- I pezzi di canone addebitati dal contratto, non le rettifiche. Dalle
    -- attivita' e non dalle fonti di oggi: una quota uscita dal listino, o
    -- una riga tolta, si storna lo stesso.
    JOIN vendite.commesse_attivita ca
      ON ca.sorgente_tipo_id = (SELECT so.id FROM config.sorgenti so WHERE so.codice_interno = 'CONTRATTO')
     AND ca.sorgente_id = c.id
     AND ca.meta ->> 'tipo_erogazione' = 'CANONE'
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
    -- Come si misura una durata: dall'unita' della riga addebitata; per un
    -- componente di kit, da quella del kit.
    LEFT JOIN catalogo.unita_misura um
      ON um.id = COALESCE((ca.meta ->> 'uom_padre_id')::bigint, ca.uom_id)
    -- La misura del pezzo com'era, e come sarebbe con la fine di oggi.
    CROSS JOIN LATERAL (
      SELECT x.frazione, (ca.competenza_al - ca.competenza_dal + 1) AS giorni
        FROM vendite.fn_canone_periodi(ca.competenza_dal, ca.competenza_al,
               (ca.meta ->> 'periodicita')::varchar,
               c.mese_partenza_canone, 'INIZIO_PERIODO', ca.competenza_dal) x
       LIMIT 1) prima
    CROSS JOIN LATERAL (
      -- La fine di oggi dentro il pezzo. greatest tiene validi i parametri
      -- quando il contratto finisce prima che il pezzo cominci: li' resta 0.
      SELECT greatest(least(c.valido_al, ca.competenza_al), ca.competenza_dal) AS al,
             (c.valido_al IS NULL OR c.valido_al >= ca.competenza_dal) AS goduto) fine
    CROSS JOIN LATERAL (
      SELECT x.frazione, (fine.al - ca.competenza_dal + 1) AS giorni
        FROM vendite.fn_canone_periodi(ca.competenza_dal, fine.al,
               (ca.meta ->> 'periodicita')::varchar,
               c.mese_partenza_canone, 'INIZIO_PERIODO', ca.competenza_dal) x
       LIMIT 1) dopo
    CROSS JOIN LATERAL (
      SELECT CASE WHEN NOT fine.goduto THEN 0::numeric
                  WHEN ca.meta ->> 'fonte_quantita_attesa' = 'DURATA'
                       AND um.conta_dal_calendario = 'GIORNO'
                    THEN dopo.giorni::numeric / prima.giorni
                  ELSE dopo.frazione / NULLIF(prima.frazione, 0) END AS rapporto) r
    CROSS JOIN LATERAL (
      SELECT round(ca.quantita * r.rapporto, 6) - ca.quantita - g.q AS quantita,
             round(ca.qta_operativa * r.rapporto, 6) - ca.qta_operativa - g.qo AS qta_operativa) d
    -- Solo i pezzi che la fine taglia, o che hanno gia' una rettifica (la
    -- fine e' poi avanzata o sparita).
    WHERE r.rapporto IS NOT NULL
      AND ((c.valido_al IS NOT NULL AND ca.competenza_al > c.valido_al) OR g.n > 0)
  ),
  scartate AS (
    -- Cio' che non si puo' addebitare: una riga per fonte, senza pezzo; per il
    -- listino mancante una per tratto.
    SELECT
      c.id AS contratto_id, c.uid AS contratto_uid, f.riga_id,
      c.billing_account_id, c.utility_id, c.emittente_id,
      f.dal AS competenza_dal, f.al AS competenza_al,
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
    FROM (
      SELECT f0.contratto_id, f0.riga_id, f0.articolo_id, f0.uom_id, f0.prezzo,
             f0.origine, f0.r_origine, f0.r_versione, f0.r_riga, f0.r_contesto,
             NULL::date AS dal, NULL::date AS al, f0.scarto
        FROM fonti f0
       WHERE f0.scarto IS NOT NULL
      UNION ALL
      -- I tratti che il cammino dei periodi non puo' addebitare. Il listino
      -- mancante porta il suo tratto; gli altri sono della fonte: una riga,
      -- anche se due versioni hanno lo stesso difetto.
      (SELECT DISTINCT ON (z.contratto_id, z.riga_id, z.articolo_id, z.scarto,
                          CASE WHEN z.scarto = 'LISTINO_MANCANTE' THEN z.periodo_dal END)
             z.contratto_id, z.riga_id, z.articolo_id, z.uom_id, z.prezzo,
             z.origine, z.r_origine, z.r_versione, z.r_riga, z.r_contesto,
             CASE WHEN z.scarto = 'LISTINO_MANCANTE' THEN z.periodo_dal END,
             CASE WHEN z.scarto = 'LISTINO_MANCANTE' THEN z.periodo_al END,
             z.scarto
        FROM pezzi z
       WHERE z.scarto IS NOT NULL
       ORDER BY z.contratto_id, z.riga_id, z.articolo_id, z.scarto,
                CASE WHEN z.scarto = 'LISTINO_MANCANTE' THEN z.periodo_dal END, z.periodo_dal)
    ) f
    JOIN ctr c ON c.id = f.contratto_id
    -- La provenienza del prezzo della riga, se ne ha uno.
    LEFT JOIN LATERAL vendite.fn_provenienza_prezzo_esplosa(
      f.r_origine, f.r_versione, f.r_riga, f.r_contesto) pv ON true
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
IS 'Gli addebiti maturati dei contratti nello stato di emissione o di cessazione a questo giro e non ancora in commessa, con gli scartati e il motivo (scarto), e la provenienza del prezzo di ciascuno nelle dieci colonne della riga di commessa (origine_prezzo, listino_versione_id, listino_riga_id, prezzo_base_snapshot, tipo_variazione_applicata, valore_variazione_applicata, promo_id, prezzo_contratto_id, categoria_cliente_id_snapshot, classe_utenza_id_snapshot). Sede unica della regola del push dei contratti: la leggono vendite.fn_list_contratti_da_pushare (scarto NULL) e vendite.fn_contratti_addebiti_maturati (la stessa cosa senza la provenienza, per la dashboard). Rami: 0 una tantum, 1 canoni a periodi, 2 storni come differenza dal gia'' stornato, 3 scartati senza pezzo. Le fonti del canone sono le righe del contratto (ADESIONE, AGGIUNTA, l''OVERRIDE di una quota fissa) e le quote fisse del listino senza una riga del contratto sullo stesso articolo, kit compresi. Il contratto segue il listino: versione, quote e periodicita'' sono quelle in vigore all''inizio di ogni pezzo, e un mese rimasto scoperto esce appena il listino lo copre (vendite.fn_contratto_canone_pezzi); a prezzi bloccati vale la versione fissata per tutta la durata. Il prezzo del listino lo da'' il resolver col contratto esplicito, alla data del pezzo: con la variazione globale e, per l''ADESIONE, convertito alla periodicita'' della riga; il meta porta periodicita_listino quando e'' diversa. Il prezzo di un kit non negoziato e'' la somma dei componenti (vendite.fn_contratto_kit_componenti). Scarto: LISTINO_MANCANTE (il listino non ha una versione in vigore: ramo 3 con competenza_dal il primo giorno scoperto e competenza_al la vigilia della versione successiva, NULL se non c''e''; sulla una tantum, ramo 0), ARTICOLO_NON_A_LISTINO (la versione non ha l''articolo che il contratto ha aderito), SENZA_PREZZO, e in ramo 3 senza competenza SENZA_PERIODICITA, DURATA_SENZA_CALENDARIO, QUOTA_FISSA_SENZA_CANONE. Una quota fissa uscita dal listino smette, senza scarto. Gli storni partono dai pezzi addebitati e li misurano com''erano (periodicita'' e durata dal meta della riga), al prezzo addebitato: non dipendono dal listino ne'' dalle righe di oggi. La provenienza: quella della riga del contratto se la riga ha il prezzo; COMPONENTI per il kit a somma; quella del resolver per l''ADESIONE e la quota fissa del listino; per uno storno quella del pezzo che storna (vendite.fn_provenienza_prezzo_esplosa). Le righe gia'' inviate (script.fn_get_stato_push_segment <> LIBERA) e le quantita'' a zero non escono.';
```

</div>

---
{% include-markdown "signature-core.md" %}
