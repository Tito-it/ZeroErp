{% include-markdown "it/dbzero/pratiche/manual/fn_agenda_voci.md" %}
# ⚙️ Funzione `fn_agenda_voci`

```sql
CREATE FUNCTION fn_agenda_voci(p_vista text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_agenda_voci(p_vista text DEFAULT 'PERSONALE'::text)
 RETURNS TABLE(tipo text, fascia text, data_scadenza date, giorni_mancanti integer, pratica_id bigint, pratica_codice text, pratica_descrizione text, tipo_prestazione_descrizione text, soggetto_id uuid, soggetto_ragione_sociale text, flusso_id bigint, flusso_descrizione text, stato_codice_interno character varying, stato_descrizione text, priorita_codice_interno character varying, priorita_descrizione text, emittente_fiscale_id bigint, emittente_ragione_sociale text, risorsa_umana_id bigint, assegnatario text, unita_organizzativa_id integer, reparto text, richiesta jsonb)
 LANGUAGE plpgsql
 STABLE ROWS 100
AS $function$
DECLARE
    v_ctx      record;
    v_aperti   pratiche.flussi.stato_id%TYPE[];
    v_vivi     pratiche.pratiche.stato_id%TYPE[];
    v_reparti  config.unita_organizzative.id%TYPE[];
    v_persone  anagrafiche.risorse_umane.id%TYPE[];
    v_pratiche pratiche.pratiche.id%TYPE[];
    v_e_sa     boolean := false;  -- un permesso risolto: nessuna colonna
BEGIN
    -- Scopo: le voci dell'agenda di chi e' collegato, o del suo reparto coi
    --   sotto-reparti, ognuna con la sua fascia, gia' in ordine.
    -- Regole:
    --   - lo step ha la sua scadenza e il suo reparto o, se mancano, quelli
    --     della pratica;
    --   - una pratica senza step aperti e' una voce sua; appena ne ha uno
    --     valgono gli step;
    --   - una richiesta all'amministratore compare solo come richiesta, mai
    --     anche come attivita' o pratica di chi l'ha in carico;
    --   - nella vista del reparto niente pratiche riservate.
    SELECT * INTO STRICT v_ctx FROM pratiche.fn_agenda_contesto(p_vista);

    SELECT array_agg(va.stato_id) INTO v_aperti
      FROM pratiche.vw_stati_flusso_aperti va;
    SELECT array_agg(vv.stato_id) INTO v_vivi
      FROM pratiche.vw_stati_pratica_vivi vv;

    IF v_ctx.di_reparto THEN
        -- UNION e non UNION ALL: un reparto gia' visitato non torna, e un
        --   ciclo nell'albero si ferma.
        WITH RECURSIVE albero AS (
            SELECT uo.id
              FROM config.unita_organizzative uo
             WHERE uo.id = script.fn_get_uo_id_for_user(v_ctx.auth_user_id)
            UNION
            SELECT uo.id
              FROM albero a
              JOIN config.unita_organizzative uo ON uo.parent_id = a.id
        )
        SELECT array_agg(a.id) INTO v_reparti FROM albero a;
        SELECT array_agg(ru.id) INTO v_persone
          FROM anagrafiche.risorse_umane ru
         WHERE ru.unita_organizzativa_id = ANY (v_reparti);
        v_pratiche := ARRAY(
            SELECT p.id FROM pratiche.pratiche p
             WHERE v_ctx.legge_attivita
               AND p.stato_id = ANY (v_vivi)
               AND NOT p.riservata);
    ELSE
        v_e_sa := script.fn_is_super_admin(v_ctx.auth_user_id);
        IF v_ctx.legge_attivita THEN
            v_pratiche := ARRAY(
                SELECT f.pratica_id FROM pratiche.flussi f
                 WHERE f.risorsa_umana_id = v_ctx.risorsa_umana_id
                   AND f.stato_id = ANY (v_aperti))
                || ARRAY(
                SELECT p.id FROM pratiche.pratiche p
                 WHERE p.risorsa_umana_id = v_ctx.risorsa_umana_id
                   AND p.stato_id = ANY (v_vivi));
        END IF;
    END IF;

    RETURN QUERY
    WITH richieste AS (
        -- Due rami: la lettura di tutte le aziende rifiuta chi non e'
        --   SUPER_ADMIN, e per gli altri non va chiamata.
        SELECT 'RICHIESTA_DA_CHIUDERE'::text AS r_tipo, to_jsonb(v) AS r_riga
          FROM (SELECT 1 WHERE v_e_sa) si
         CROSS JOIN LATERAL pratiche.fn_richieste_amministratore_di_tutte_le_aziende() v
        UNION ALL
        SELECT CASE WHEN v.risposta_da_leggere THEN 'RISPOSTA_DA_LEGGERE' ELSE 'RICHIESTA_INVIATA' END,
               to_jsonb(v)
          FROM pratiche.vw_richieste_amministratore v
         WHERE NOT v_ctx.di_reparto
           AND v.richiedente_auth_user_id = v_ctx.auth_user_id
           -- La propria richiesta ancora viva un SUPER_ADMIN l'ha gia' fra quelle
           --   da chiudere, anche se lo step ha gia' una risposta.
           AND CASE WHEN EXISTS (SELECT 1 FROM pratiche.vw_stati_pratica_vivi vv
                                  WHERE vv.codice_interno = v.stato_pratica)
                    THEN NOT v_e_sa
                    ELSE v.risposta_da_leggere
               END
    ),
    -- ⛔ Le tre tabelle sotto policy si leggono una volta sola, dalle chiavi gia'
    --   raccolte: riscritte in join fra loro, la policy si rivaluta per ogni
    --   coppia di righe.
    con_richiesta AS MATERIALIZED (
        SELECT r.pratica_id
          FROM pratiche.richieste_amministratore r
         WHERE r.pratica_id = ANY (v_pratiche)
    ),
    -- Senza le richieste: ne' come step ne' come pratica.
    prat AS MATERIALIZED (
        SELECT p.id, p.codice, p.descrizione, p.data_scadenza, p.soggetto_id, p.stato_id,
               p.risorsa_umana_id, p.unita_organizzativa_id, p.emittente_fiscale_id,
               p.tipo_prestazione_id, p.priorita_id
          FROM pratiche.pratiche p
         WHERE p.id = ANY (v_pratiche)
           AND p.stato_id = ANY (v_vivi)
           AND NOT EXISTS (SELECT 1 FROM con_richiesta r WHERE r.pratica_id = p.id)
    ),
    passi AS MATERIALIZED (
        SELECT f.id, f.pratica_id, f.template_flusso_id, f.sequenza, f.data_scadenza,
               f.stato_id, f.risorsa_umana_id, f.unita_organizzativa_id
          FROM pratiche.flussi f
         WHERE f.pratica_id = ANY (v_pratiche)
           AND f.stato_id = ANY (v_aperti)
    ),
    lavoro AS (
        SELECT 'ATTIVITA'::text                                                 AS l_tipo,
               p.id                                                             AS l_pratica_id,
               f.id                                                             AS l_flusso_id,
               tf.descrizione                                                   AS l_flusso_descrizione,
               f.sequenza                                                       AS l_sequenza,
               coalesce(f.data_scadenza, p.data_scadenza)                       AS l_data,
               (sf.codice_interno = 'SOSPESO' OR sp.codice_interno = 'SOSPESA') AS l_sospesa,
               sf.codice_interno                                                AS l_stato,
               sf.descrizione                                                   AS l_stato_descrizione,
               f.risorsa_umana_id                                               AS l_risorsa_id,
               coalesce(f.unita_organizzativa_id, p.unita_organizzativa_id)     AS l_uo_id
          FROM passi f
          JOIN prat p ON p.id = f.pratica_id
          JOIN config.stati_pratiche sp ON sp.id = p.stato_id
          JOIN config.stati_flussi_pratiche sf ON sf.id = f.stato_id
          JOIN pratiche.template_flussi tf ON tf.id = f.template_flusso_id
         WHERE CASE WHEN v_ctx.di_reparto
                    THEN f.risorsa_umana_id = ANY (v_persone)
                         OR coalesce(f.unita_organizzativa_id, p.unita_organizzativa_id) = ANY (v_reparti)
                    ELSE f.risorsa_umana_id = v_ctx.risorsa_umana_id
               END
        UNION ALL
        SELECT 'PRATICA', p.id, NULL, NULL, 0, p.data_scadenza,
               sp.codice_interno = 'SOSPESA', sp.codice_interno, sp.descrizione,
               p.risorsa_umana_id, p.unita_organizzativa_id
          FROM prat p
          JOIN config.stati_pratiche sp ON sp.id = p.stato_id
         WHERE CASE WHEN v_ctx.di_reparto
                    THEN p.risorsa_umana_id = ANY (v_persone)
                         OR p.unita_organizzativa_id = ANY (v_reparti)
                    ELSE p.risorsa_umana_id = v_ctx.risorsa_umana_id
               END
           AND NOT EXISTS (SELECT 1 FROM passi f WHERE f.pratica_id = p.id)
    ),
    voci AS (
        SELECT l.l_tipo AS v_tipo, l.l_data AS v_data, l.l_sospesa AS v_sospesa,
               p.id AS v_pratica_id, p.codice AS v_codice, p.descrizione AS v_descrizione,
               tp.descrizione AS v_prestazione, p.soggetto_id AS v_soggetto_id,
               l.l_flusso_id AS v_flusso_id, l.l_flusso_descrizione AS v_flusso_descrizione,
               l.l_sequenza AS v_sequenza, l.l_stato AS v_stato,
               l.l_stato_descrizione AS v_stato_descrizione,
               pp.codice_interno AS v_priorita, pp.descrizione AS v_priorita_descrizione,
               pp.sequenza AS v_priorita_sequenza,
               p.emittente_fiscale_id AS v_emittente_id,
               se.ragione_sociale_completa AS v_emittente,
               l.l_risorsa_id AS v_risorsa_id, l.l_uo_id AS v_uo_id, NULL::jsonb AS v_richiesta
          FROM lavoro l
          JOIN prat p ON p.id = l.l_pratica_id
          JOIN pratiche.tipi_prestazione tp ON tp.id = p.tipo_prestazione_id
          JOIN config.priorita_pratiche pp ON pp.id = p.priorita_id
          JOIN anagrafiche.emittenti_fiscali ef ON ef.id = p.emittente_fiscale_id
          JOIN anagrafiche.soggetti_ruoli sre ON sre.id = ef.soggetto_ruolo_id
          JOIN anagrafiche.soggetti se ON se.id = sre.soggetto_id
        UNION ALL
        -- Dalla sola riga della richiesta: la pratica puo' essere di un'azienda
        --   che la row level security qui non mostra.
        SELECT r.r_tipo, q.data_scadenza,
               r.r_tipo = 'RICHIESTA_DA_CHIUDERE'
                   AND (NOT q.aperta OR q.stato_flusso = 'SOSPESO'),
               q.pratica_id, q.pratica_codice, NULL, NULL, NULL,
               q.flusso_id, NULL, 0, q.stato_flusso, sf.descrizione,
               NULL, NULL, 0,
               q.emittente_fiscale_id, q.emittente_ragione_sociale,
               q.in_carico_risorsa_umana_id, NULL, r.r_riga
          FROM richieste r
         CROSS JOIN LATERAL jsonb_populate_record(
                   NULL::pratiche.vw_richieste_amministratore, r.r_riga) q
          JOIN config.stati_flussi_pratiche sf ON sf.codice_interno = q.stato_flusso
    ),
    in_fascia AS (
        SELECT v.*,
               CASE
                   WHEN v.v_tipo = 'RISPOSTA_DA_LEGGERE' THEN 'RISPOSTA'
                   WHEN v.v_tipo = 'RICHIESTA_INVIATA'   THEN 'IN_ATTESA'
                   WHEN v.v_sospesa                      THEN 'SOSPESA'
                   WHEN v.v_data IS NULL                 THEN 'SENZA_DATA'
                   WHEN v.v_data < v_ctx.oggi            THEN 'SCADUTA'
                   WHEN v.v_data = v_ctx.oggi            THEN 'OGGI'
                   WHEN v.v_data <= v_ctx.oggi + v_ctx.giorni_presto   THEN 'PRESTO'
                   WHEN v.v_data <= v_ctx.oggi + v_ctx.giorni_prossima THEN 'PROSSIMA'
                   ELSE 'OLTRE'
               END AS v_fascia
          FROM voci v
    )
    SELECT i.v_tipo, i.v_fascia, i.v_data,
           CASE WHEN i.v_tipo <> 'RISPOSTA_DA_LEGGERE' THEN i.v_data - v_ctx.oggi END,
           i.v_pratica_id, i.v_codice, i.v_descrizione, i.v_prestazione,
           i.v_soggetto_id, so.ragione_sociale_completa,
           i.v_flusso_id, i.v_flusso_descrizione, i.v_stato, i.v_stato_descrizione,
           i.v_priorita, i.v_priorita_descrizione,
           i.v_emittente_id, i.v_emittente,
           i.v_risorsa_id, sa.ragione_sociale_completa,
           i.v_uo_id, uo.descrizione,
           i.v_richiesta
      FROM in_fascia i
      LEFT JOIN anagrafiche.soggetti so ON so.id = i.v_soggetto_id
      LEFT JOIN anagrafiche.risorse_umane ru ON ru.id = i.v_risorsa_id
      LEFT JOIN anagrafiche.soggetti sa ON sa.id = ru.soggetto_id
      LEFT JOIN config.unita_organizzative uo ON uo.id = i.v_uo_id
     ORDER BY CASE i.v_fascia
                  WHEN 'RISPOSTA'  THEN 1
                  WHEN 'IN_ATTESA' THEN 3
                  WHEN 'SOSPESA'   THEN 4
                  ELSE 2  -- le fasce delle scadenze: le ordina la data
              END,
              i.v_data NULLS LAST,
              i.v_priorita_sequenza DESC,
              i.v_pratica_id, i.v_sequenza, i.v_flusso_id;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_agenda_voci(p_vista text)
IS 'L''agenda di chi e'' collegato: una riga per voce, gia'' in ordine. tipo: ATTIVITA (uno step aperto), PRATICA (una pratica viva senza step aperti, di chi l''ha in carico), RICHIESTA_DA_CHIUDERE (al SUPER_ADMIN, di ogni azienda), RICHIESTA_INVIATA e RISPOSTA_DA_LEGGERE (a chi ha chiesto). fascia: SCADUTA, OGGI, PRESTO, PROSSIMA, OLTRE, SENZA_DATA per il lavoro da fare a una data; fuori dalle scadenze RISPOSTA, IN_ATTESA (la richiesta tocca ad altri) e SOSPESA (lo step o la sua pratica). Scadenza e reparto sono dello step o, se mancano, della pratica. p_vista PERSONALE: il lavoro assegnato a chi guarda. REPARTO: quello del suo reparto e dei sotto-reparti, a ogni livello, anche non assegnato, piu'' quello delle loro persone; senza pratiche riservate e senza richieste; vuota per chi non ha un reparto. Chi non puo'' leggere le pratiche ha le sole richieste. richiesta: la riga di pratiche.vw_richieste_amministratore, NULL per le altre voci; per una richiesta descrizione, priorita'' e soggetto restano vuoti. Rifiuti: quelli di pratiche.fn_agenda_contesto. La vista del reparto e'' uno strumento di controllo, non una riservatezza: chi legge le pratiche dell''azienda legge gia'' gli step dei colleghi. Il tetto delle righe lo mette chi legge; i conteggi li da'' pratiche.fn_agenda_conteggi. STABLE, INVOKER: l''azienda la decide la row level security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
