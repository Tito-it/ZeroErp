{% include-markdown "it/dbzero/vendite/manual/fn_accredita_riga_reso.md" %}
# ⚙️ Funzione `fn_accredita_riga_reso`

```sql
CREATE FUNCTION fn_accredita_riga_reso(p_resi_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_accredita_riga_reso(p_resi_riga_id bigint)
 RETURNS TABLE(accredito_id bigint, commessa_attivita_id bigint, fattura_riga_rettificata_id bigint, qta numeric, qta_partita numeric)
 LANGUAGE plpgsql
AS $function$
-- Scopo: madre DB del verbo «accredita». Dalla coda accrediti
--   genera le righe di RETTIFICA in commessa (quantita'
--   NEGATIVA, prezzo copiato dalla riga di fattura) e le
--   registra sul ponte vendite.resi_righe_accrediti.
-- ⭐ Una riga di fattura che il plafond ha coperto in parte ha due
--   PARTI, con due IVA: il reso si divide fra loro nella stessa
--   proporzione, una rettifica per parte.
-- Perimetro: una sola unita' atomica (la chiamata). Riusa
--   fn_upsert_commessa_attivita per non duplicarne il mapping.
--   Il documento NON nasce qui: nasce nel giro di fatturazione,
--   ed e' il motivo per cui un esito parziale del fan-out non
--   lascia mai mezzo documento.
-- Il presidio permessi (post_permission) vive sul BE, non qui:
--   la madre deve restare usabile da un processo autorizzato.
DECLARE
    v_coda            record;
    -- D3 (2026-09-21): il DDT della riga resa e' il SEME della coda.
    v_ddt_id          vendite.ddt.id%TYPE;
    v_grp             record;
    v_cmp             record;
    v_ddt_uid         vendite.ddt.uid%TYPE;
    v_ordine_uid      vendite.ordini.uid%TYPE;
    v_seg_ddt         vendite.commesse_attivita.segment_key%TYPE;
    v_seg_ord         vendite.commesse_attivita.segment_key%TYPE;
    v_natura_nc       config.nature_doc_fiscale.id%TYPE;
    -- Residuo e quota si misurano in unita' di MERCE, il valore
    -- documentale in unita' di RIGA DI FATTURA: due colonne
    -- diverse, due ancoraggi diversi. Non e' pedanteria — e'
    -- la distinzione che il kit rende necessaria.
    v_residuo         vendite.resi_righe_accrediti.qta_partita%TYPE;
    v_quota           vendite.resi_righe_accrediti.qta_partita%TYPE;
    v_qta_doc         vendite.resi_righe_accrediti.qta%TYPE;
    -- ⚠️ `integer` esplicito: il progressivo del suffisso #RET
    --    e' un contatore, non il valore di una colonna. Non c'e'
    --    nulla da ancorare, e va detto invece di sembrare
    --    una dimenticanza.
    v_progressivo     integer;
    v_segment_key     vendite.commesse_attivita.segment_key%TYPE;
    v_attivita_id     vendite.commesse_attivita.id%TYPE;
    v_is_new          boolean;
    v_accredito_id    vendite.resi_righe_accrediti.id%TYPE;
    v_data            vendite.commesse_attivita.data_attivita%TYPE;
    -- La parte di una riga spezzata dal plafond: riga del ciclo.
    v_parte           record;
    v_quota_parte     vendite.resi_righe_accrediti.qta_partita%TYPE;
    v_quota_resta     vendite.resi_righe_accrediti.qta_partita%TYPE;
    v_prezzo          vendite.commesse_attivita.prezzo_snapshot%TYPE;
BEGIN
    -- --------------------------------------------------
    -- 1) Guard sul parametro (AGENTS.md: NULL o <=0 ->
    --    errore parlante, mai normalizzazione silenziosa).
    -- --------------------------------------------------
    IF p_resi_riga_id IS NULL OR p_resi_riga_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_accredita_riga_reso','E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro','resi_riga_id','valore',p_resi_riga_id),
            NULL::uuid, 'resi_riga_id obbligatorio (>0)');
    END IF;

    -- --------------------------------------------------
    -- 2) La riga dev'essere IN CODA. Non e' un filtro di
    --    comodo: e' la coda a dire quanto vale l'accredito
    --    (D-NC-6), e fuori di li' quel numero non esiste.
    --    ⭐ D3 (2026-09-21, D14 giro 2): la coda si chiede
    --    PER DOCUMENTO — fn_resi_da_accreditare col seme
    --    del DDT della riga resa — e non piu' alla vista,
    --    che e' la coda di TUTTI. Il DDT si legge prima:
    --    se la riga non c'e' (o chi agisce non la vede,
    --    RLS) v_ddt_id e' NULL, ARRAY[NULL] semina zero
    --    righe e si cade nel NOT FOUND qui sotto, come
    --    prima. ⛔ Non e' un array NULL: quello sarebbe
    --    «tutta la coda».
    -- --------------------------------------------------
    SELECT dr.ddt_id INTO v_ddt_id
      FROM vendite.resi_righe rr
      JOIN vendite.ddt_righe dr ON dr.id = rr.ddt_riga_id
     WHERE rr.id = p_resi_riga_id;

    SELECT q.resi_riga_id, q.ddt_riga_id, q.ordine_riga_id,
           q.accredito_dovuto, q.etichetta
      INTO v_coda
      FROM vendite.fn_resi_da_accreditare(ARRAY[v_ddt_id], NULL::bigint[]) q
     WHERE q.resi_riga_id = p_resi_riga_id;

    IF NOT FOUND OR COALESCE(v_coda.accredito_dovuto, 0) <= 0 THEN
        -- Stesso cancello, due messaggi: «l'hai gia' fatto» dice
        -- una cosa diversa da «non c'e' niente da accreditare»,
        -- e chi clicca due volte merita il primo.
        -- ⚠️ Il presidio VERO e' che la riga esce dalla coda AL
        --    VERBO: la coda (fn_resi_da_accreditare) sottrae la quota gia'
        --    accreditata, quindi non serve un flag da mantenere
        --    ne' aspettare il giro di fatturazione.
        IF EXISTS (SELECT 1 FROM vendite.resi_righe_accrediti a
                    WHERE a.resi_riga_id = p_resi_riga_id) THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite','fn_accredita_riga_reso','E_ACCREDITO_GIA_ESEGUITO',
                jsonb_build_object('resi_riga_id', p_resi_riga_id),
                NULL::uuid, p_resi_riga_id::text);
        END IF;
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_accredita_riga_reso','E_ACCREDITO_NON_IN_CODA',
            jsonb_build_object('resi_riga_id', p_resi_riga_id),
            NULL::uuid, p_resi_riga_id::text);
    END IF;

    -- --------------------------------------------------
    -- 3) D-NC-1. La partita e' la SPEDIZIONE, sempre.
    --    ⛔ Qui ci andava un COALESCE («se il DDT non c'e',
    --    prendi il primo»): sarebbe stato un ramo morto, e
    --    il giorno in cui qualcosa lo raggiungesse
    --    scriverebbe su ORD: spostando l'accredito sulla
    --    spedizione sbagliata, in silenzio. La cintura c'e',
    --    ma parla.
    -- --------------------------------------------------
    IF v_coda.ddt_riga_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_accredita_riga_reso','E_ACCREDITO_SENZA_SPEDIZIONE',
            jsonb_build_object('resi_riga_id', p_resi_riga_id),
            NULL::uuid, p_resi_riga_id::text);
    END IF;

    -- Natura del documento che nascera'.
    v_natura_nc := config.fn_get_natura_doc_fiscale_id('NOTA_CREDITO');
    IF v_natura_nc IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_accredita_riga_reso','E_CONFIG_MANCANTE',
            jsonb_build_object('codice_interno','NOTA_CREDITO'),
            NULL::uuid, 'natura NOTA_CREDITO non trovata in config.nature_doc_fiscale');
    END IF;

    -- Segmenti della partita: quello della SPEDIZIONE (su cui si
    -- scrive) e quello dell'ORDINE (da cui si puo' aver
    -- fatturato, e quindi da cui si legge il prezzo).
    SELECT d.uid INTO v_ddt_uid
      FROM vendite.ddt_righe dr
      JOIN vendite.ddt d ON d.id = dr.ddt_id
     WHERE dr.id = v_coda.ddt_riga_id;

    v_seg_ddt := script.fn_segment_key('DDT_VENDITA', v_ddt_uid::text, v_coda.ddt_riga_id);

    IF v_coda.ordine_riga_id IS NOT NULL THEN
        SELECT o.uid INTO v_ordine_uid
          FROM vendite.ordini_righe orr
          JOIN vendite.ordini o ON o.id = orr.ordine_id
         WHERE orr.id = v_coda.ordine_riga_id;
        v_seg_ord := script.fn_segment_key('ORDINE_VENDITA', v_ordine_uid::text, v_coda.ordine_riga_id);
    END IF;

    -- --------------------------------------------------
    -- 5) Advisory lock TRANSAZIONALE sulla PARTITA, forma a
    --    DUE argomenti (namespace + chiave): lo spazio dei
    --    lock a un argomento e' condiviso con altre feature.
    --    Sta QUI, dopo tutte le guard: una chiamata invalida
    --    non deve serializzare gli altri operatori.
    --    La chiave e' la riga di DDT e non la commessa,
    --    perche' e' sul SEGMENTO che gira il progressivo
    --    #RET, e un segmento puo' attraversare due commesse.
    -- --------------------------------------------------
    PERFORM pg_advisory_xact_lock(
        hashtext('vendite.fn_accredita_riga_reso'),
        hashtext(v_coda.ddt_riga_id::text));

    -- Progressivo del suffisso dal MASSIMO, non dal count: il
    -- conteggio assume l'invariante «count = max», che nulla
    -- garantisce. I buchi sono ammessi e non significano nulla.
    SELECT COALESCE(MAX(NULLIF(substring(ca.segment_key, '#RET:([0-9]+)'), '')::integer), 0) + 1
      INTO v_progressivo
      FROM vendite.commesse_attivita ca
     -- ⭐ rev 2026-10-18 (D-3b): si ENTRA dall'uguaglianza su segment_base,
     --    il LIKE resta come residuo. Sotto la policy di commesse_attivita
     --    un LIKE non arriva all'indice (textlike non e' leakproof,
     --    linee-guida-sql §8.5-bis): la tabella si leggeva intera, con la
     --    policy pagata riga per riga. Ogni chiave `v_seg_ddt#RET:...` ha
     --    per base proprio v_seg_ddt (che non contiene '#'): l'uguaglianza
     --    non toglie righe, e texteq e' leakproof.
     WHERE ca.segment_base = v_seg_ddt
       AND ca.segment_key LIKE v_seg_ddt || '#RET:%';

    v_residuo := v_coda.accredito_dovuto;
    v_data    := script.fn_data_operativa();

    -- --------------------------------------------------
    -- 6) Le UNITA' FATTURANTI della partita, consumate LIFO
    --    (D-NC-5: dall'ultima fatturata a scalare).
    --    Il raggruppamento e' per `kit_key` e la quantita' si
    --    legge in UNITA' PADRE — max(quantita/coeff_qta), non
    --    la somma — esattamente come vw_af_merce_per_riga.
    -- --------------------------------------------------
    FOR v_grp IN
        WITH af AS (
            SELECT ca.id                                        AS ca_id,
                   ca.segment_key,
                   af.id                                        AS af_id,
                   af.fattura_riga_id,
                   af.quantita,
                   split_part(ca.segment_key::text, '#CMP:', 1) AS kit_key,
                   (ca.segment_key::text LIKE '%#CMP:%')        AS e_componente,
                   CASE
                       WHEN (ca.meta ->> 'coeff_qta') ~ '^[0-9]+(\.[0-9]+){0,1}$'
                       THEN NULLIF((ca.meta ->> 'coeff_qta')::numeric, 0::numeric)
                   END                                          AS coeff_qta,
                   -- ⭐ Il secondo tasto del contratto kit. Il primo
                   --    (coeff_qta) era gia' qui e gia' guardato: questo no,
                   --    ed e' l'asimmetria che P-7 chiude.
                   NULLIF(btrim(ca.meta ->> 'componente_di'), '') AS componente_di,
                   f.data                                       AS fattura_data
              FROM vendite.commesse_attivita ca
              JOIN vendite.attivita_fatturabili af ON af.commessa_attivita_id = ca.id
              LEFT JOIN vendite.fatture_righe fr ON fr.id = af.fattura_riga_id
              LEFT JOIN vendite.fatture f ON f.id = fr.fattura_id
             WHERE ca.tipo_movimento::text = 'NORMALE'
               -- ⭐ rev 2026-10-18 (D-3b): condizione d'ingresso, come il
               --    progressivo qui sopra. Le chiavi che il predicato sotto
               --    accetta (il segmento, o il segmento#CMP:...) hanno per
               --    base il segmento stesso: con v_seg_ord NULL l'IN scarta
               --    solo cio' che il predicato scartava gia'.
               AND ca.segment_base IN (v_seg_ddt, v_seg_ord)
               AND ( ca.segment_key::text = v_seg_ddt::text
                     OR ca.segment_key::text LIKE v_seg_ddt::text || '#CMP:%'
                     OR ( v_seg_ord IS NOT NULL
                          AND ( ca.segment_key::text = v_seg_ord::text
                                OR ca.segment_key::text LIKE v_seg_ord::text || '#CMP:%' ) ) )
        ), gia AS (
            -- Quanto e' gia' stato accreditato su ciascun gruppo,
            -- in UNITA' PADRE. Si legge come MAX fra le righe di
            -- fattura del gruppo e non come somma: per un kit
            -- ogni componente porta la stessa quota padre
            -- replicata, quindi sommarle la moltiplicherebbe.
            -- ⭐ Solo gli accrediti di QUESTA attivita' (segmento_origine):
            --   il generatore fonde in una riga di fattura le attivita'
            --   uguali di piu' bolle, e l'accredito dell'una non consuma
            --   la quantita' dell'altra. Su tutte le parti della riga.
            SELECT a.kit_key,
                   COALESCE(max(x.tot), 0::numeric) AS accreditato_padre
              FROM af a
              LEFT JOIN LATERAL (
                  SELECT COALESCE(sum(ra.qta_partita), 0::numeric) AS tot
                    FROM vendite.fatture_righe fp
                    JOIN vendite.resi_righe_accrediti ra
                      ON ra.fattura_riga_rettificata_id = fp.id
                   WHERE (fp.id = a.fattura_riga_id
                          OR fp.riga_capofila_id = a.fattura_riga_id)
                     AND ra.meta ->> 'segmento_origine' = a.segment_key::text
              ) x ON TRUE
             GROUP BY a.kit_key
        )
        SELECT a.kit_key,
               max(a.fattura_data)                                                     AS fattura_data,
               max(CASE WHEN a.e_componente THEN a.quantita / a.coeff_qta
                        ELSE a.quantita END)                                           AS qta_padre,
               bool_or(a.fattura_riga_id IS NULL)                                       AS senza_fattura,
               bool_or(a.e_componente AND a.coeff_qta IS NULL)                          AS coeff_mancante,
               bool_or(a.e_componente AND a.componente_di IS NULL)                       AS padre_mancante,
               COALESCE(max(g.accreditato_padre), 0::numeric)                           AS accreditato_padre,
               -- La riga che fa da metro per dividere fra le parti: su un kit
               -- ogni componente ha la stessa frazione, ne basta uno.
               (array_agg(a.fattura_riga_id ORDER BY (a.quantita = 0), a.segment_key))[1] AS riga_metro,
               -- I decimali che restano alla quota padre perche' quota per
               -- coefficiente stia nei 6 decimali della quantita', ESATTA:
               -- vendite.fn_af_merce_per_riga pretende da ogni componente la
               -- stessa quantita' padre, o la partita non e' misurabile.
               GREATEST(6 - COALESCE(max(min_scale(a.coeff_qta)), 0), 0)                 AS quota_dec
          FROM af a
          LEFT JOIN gia g ON g.kit_key = a.kit_key
         GROUP BY a.kit_key
         -- LIFO: dall'ULTIMA fatturata a scalare.
         ORDER BY max(a.fattura_data) DESC NULLS LAST, a.kit_key DESC
    LOOP
        EXIT WHEN v_residuo <= 0;

        -- ⚠️ Un'attivita' mai finita in una fattura non ha un
        --    prezzo da cui accreditare. Non e' un caso da
        --    gestire con un ripiego: e' la condizione che rende
        --    l'accredito impossibile, e va detta.
        IF v_grp.senza_fattura THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite','fn_accredita_riga_reso','E_ACCREDITO_ATTIVITA_NON_FATTURATA',
                jsonb_build_object('resi_riga_id', p_resi_riga_id,
                                   'segmento',     v_grp.kit_key),
                NULL::uuid, p_resi_riga_id::text, v_grp.kit_key);
        END IF;

        -- Kit senza coefficiente: la quantita' padre non e'
        -- calcolabile, e inventarla accrediterebbe un numero
        -- che nessuno sa da dove viene.
        IF v_grp.coeff_mancante THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite','fn_accredita_riga_reso','E_ACCREDITO_KIT_NON_MISURABILE',
                jsonb_build_object('resi_riga_id', p_resi_riga_id,
                                   'segmento',     v_grp.kit_key),
                NULL::uuid, p_resi_riga_id::text, v_grp.kit_key);
        END IF;

        -- ⛔ Kit senza il PADRE nel meta: la rettifica nascerebbe
        --    dichiarandosi componente (#CMP: nel segmento) senza dire
        --    di CHI, e il generatore righe la rifiuterebbe con
        --    E_ATTIVITA_KIT_SENZA_PADRE — giustamente, perche'
        --    trattarla come riga normale la fatturerebbe DUE volte:
        --    dentro il totale del padre e per conto suo (R11).
        --    ⚠️ Senza questo guard il difetto arriva a valle nella
        --    forma PEGGIORE fra le tre possibili: il verbo riesce, la
        --    riga ESCE DALLA CODA e il documento non nasce. La coda
        --    dice fatto e la nota di credito non c'e'.
        --    Trovato dallo smoke del BE il 2026-08-18 (§28 del brief
        --    principale) su una riga di reso a tre componenti.
        --    Gemello esatto di E_ACCREDITO_KIT_NON_MISURABILE qui
        --    sopra: stessa forma, stesso momento, altro tasto dello
        --    stesso contratto.
        IF v_grp.padre_mancante THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite','fn_accredita_riga_reso','E_ACCREDITO_KIT_SENZA_PADRE',
                jsonb_build_object('resi_riga_id', p_resi_riga_id,
                                   'segmento',     v_grp.kit_key),
                NULL::uuid, p_resi_riga_id::text, v_grp.kit_key);
        END IF;

        -- Capienza residua del gruppo, in unita' padre.
        v_quota := LEAST(v_residuo,
                         v_grp.qta_padre - v_grp.accreditato_padre);
        CONTINUE WHEN v_quota <= 0;

        -- ══ LE PARTI della riga di fattura ═══════════════════════
        -- Una riga normale ne ha una, se stessa. Una riga spezzata dal
        -- plafond ne ha due, la capofila col titolo e la parte
        -- all'ordinaria: l'attivita' punta alla sola capofila, ma la
        -- merce sta su tutte e due. La quota si divide in proporzione
        -- alle loro quantita'.
        -- ⭐ In CUMULATA: ogni parte arriva alla sua proporzione del reso
        --   totale fin qui, meno quanto ha gia' reso. Piu' resi parziali
        --   chiudono ogni parte senza scarti. L'ultima prende il resto.
        -- ⭐ Ogni parte e' un'unita' sua, col suo #RET: su un kit i
        --   componenti di una parte restano un kit intero.
        v_quota_resta := v_quota;
        FOR v_parte IN
            SELECT row_number() OVER w                    AS n,
                   count(*) OVER ()                       AS n_parti,
                   p.qta,
                   sum(p.qta) OVER ()                     AS qta_tot,
                   COALESCE(x.tot, 0::numeric)            AS gia,
                   sum(COALESCE(x.tot, 0::numeric)) OVER () AS gia_tot
              FROM vendite.fatture_righe p
              LEFT JOIN LATERAL (
                  SELECT sum(ra.qta_partita) AS tot
                    FROM vendite.resi_righe_accrediti ra
                   WHERE ra.fattura_riga_rettificata_id = p.id
              ) x ON TRUE
             WHERE p.id = v_grp.riga_metro
                OR p.riga_capofila_id = v_grp.riga_metro
            WINDOW w AS (ORDER BY p.riga_capofila_id NULLS FIRST, p.id)
             ORDER BY 1
        LOOP
            IF v_parte.n = v_parte.n_parti THEN
                v_quota_parte := v_quota_resta;
            ELSE
                v_quota_parte := LEAST(v_quota_resta, GREATEST(0::numeric,
                    round((v_parte.gia_tot + v_quota) * v_parte.qta
                          / NULLIF(v_parte.qta_tot, 0::numeric), v_grp.quota_dec)
                    - v_parte.gia));
                -- quantita' totale zero: nessuna proporzione, tutto alla prima
                v_quota_parte := COALESCE(v_quota_parte, v_quota_resta);
            END IF;
            v_quota_resta := v_quota_resta - v_quota_parte;
            CONTINUE WHEN v_quota_parte <= 0;

            -- Una rettifica per RIGA DI FATTURA del gruppo: su un
            -- articolo composito sono N, una per componente, e
            -- ciascuna e' lo specchio della SUA riga di fattura.
            FOR v_cmp IN
                SELECT ca.id                                        AS ca_id,
                       ca.commessa_id,
                       ca.segment_key,
                       ca.articolo_id,
                       ca.istanza_utility_id,
                       ca.uom_id,
                       ca.uom_operativa_id,
                       ca.factor_to_base,
                       ca.quantita                                  AS ca_quantita,
                       ca.qta_operativa                             AS ca_qta_operativa,
                       COALESCE(ca.tipo_doc_fiscale_id, af.tipo_doc_fiscale_id) AS tipo_doc_fiscale_id,
                       COALESCE(ca.valuta_id, af.valuta_id)         AS valuta_id,
                       ca.area_geografica_id,
                       fr.id                                        AS fattura_riga_id,
                       fr.qta                                       AS fattura_riga_qta,
                       fr.prezzo_unitario,
                       -- Il plafond corregge il prezzo di una parte quando i
                       -- decimali della quantita' non bastano: vale per la parte
                       -- intera. Quello concordato resta nel meta.
                       COALESCE((fr.meta ->> 'prezzo_unitario_concordato')::numeric,
                                fr.prezzo_unitario)                 AS prezzo_concordato,
                       (ca.segment_key::text LIKE '%#CMP:%')        AS e_componente,
                       split_part(ca.segment_key::text, '#CMP:', 2) AS componente,
                       CASE
                           WHEN (ca.meta ->> 'coeff_qta') ~ '^[0-9]+(\.[0-9]+){0,1}$'
                           THEN NULLIF((ca.meta ->> 'coeff_qta')::numeric, 0::numeric)
                       END                                          AS coeff_qta,
                       -- ⭐ Il meta INTERO della riga rettificata, non due
                       --    chiavi scelte a mano: vedi p_meta piu' sotto.
                       COALESCE(ca.meta, '{}'::jsonb)               AS ca_meta
                  FROM vendite.commesse_attivita ca
                  JOIN vendite.attivita_fatturabili af ON af.commessa_attivita_id = ca.id
                  JOIN LATERAL (
                           SELECT p.*, row_number() OVER (
                                           ORDER BY p.riga_capofila_id NULLS FIRST, p.id) AS n
                             FROM vendite.fatture_righe p
                            WHERE p.id = af.fattura_riga_id
                               OR p.riga_capofila_id = af.fattura_riga_id
                       ) fr ON fr.n = v_parte.n
                 WHERE ca.tipo_movimento::text = 'NORMALE'
                   -- ⭐ rev 2026-10-18 (D-3b): kit_key e' un segmento senza '#'
                   --    (v_seg_ddt o v_seg_ord, dal gruppo qui sopra), quindi
                   --    ogni chiave il cui split_part vale kit_key ha base
                   --    kit_key. split_part non e' leakproof: da solo leggeva
                   --    la tabella intera sotto la policy.
                   AND ca.segment_base = v_grp.kit_key
                   AND split_part(ca.segment_key::text, '#CMP:', 1) = v_grp.kit_key
                 ORDER BY ca.segment_key
            LOOP
                -- Quantita' in unita' di RIGA DI FATTURA.
                v_qta_doc := v_quota_parte * COALESCE(v_cmp.coeff_qta, 1::numeric);

                -- Il prezzo: la riga resa per intero rende il suo importo, col
                -- prezzo che porta; resa in parte, il prezzo concordato.
                v_prezzo := CASE WHEN v_qta_doc = v_cmp.fattura_riga_qta
                                 THEN v_cmp.prezzo_unitario
                                 ELSE v_cmp.prezzo_concordato END;

                -- Il segmento porta SEMPRE la spedizione (D-NC-1),
                -- anche quando l'attivita' consumata sta sulla
                -- corsia ORD. `#RET:<n>` prima di `#CMP:<comp>`,
                -- cosi' `split_part(..., '#CMP:', 1)` continua a
                -- dare il kit_key e vw_af_merce_per_riga legge la
                -- rettifica senza modifiche.
                v_segment_key := v_seg_ddt || '#RET:' || v_progressivo::text
                    || CASE WHEN v_cmp.e_componente
                            THEN '#CMP:' || v_cmp.componente
                            ELSE '' END;

                SELECT u.attivita_id, u.is_new
                  INTO v_attivita_id, v_is_new
                  FROM vendite.fn_upsert_commessa_attivita(
                      p_commessa_id                   => v_cmp.commessa_id,
                      p_segment_key                   => v_segment_key,
                      p_articolo_id                   => v_cmp.articolo_id,
                      p_istanza_utility_id            => v_cmp.istanza_utility_id,
                      p_data_attivita                 => v_data,
                      p_uom_id                        => v_cmp.uom_id,
                      -- ⭐ D-NC-2: il segno sta nel NUMERO, non in
                      --    un'etichetta che ogni consumatore
                      --    dovrebbe saper tradurre.
                      p_quantita                      => - v_qta_doc,
                      p_competenza_mese               => script.fn_mese_di(v_data),
                      p_competenza_dal                => v_data,
                      p_competenza_al                 => v_data,
                      -- ⭐ N-1: COPIATO dalla riga di fattura, mai
                      --    ricalcolato, mai riletto dal listino.
                      p_prezzo_snapshot               => v_prezzo,
                      p_prezzo_base_snapshot          => v_prezzo,
                      p_origine_prezzo                => 'MANUALE',
                      p_tipo_variazione_applicata     => 'NESSUNA',
                      p_valore_variazione_applicata   => NULL,
                      p_promo_id                      => NULL,
                      p_contratto_id                  => NULL,
                      p_categoria_cliente_id_snapshot => NULL,
                      p_classe_utenza_id_snapshot     => NULL,
                      p_qta_operativa                 => CASE
                              WHEN v_cmp.ca_qta_operativa IS NOT NULL AND v_cmp.ca_quantita <> 0
                              THEN - (v_qta_doc * v_cmp.ca_qta_operativa / v_cmp.ca_quantita)
                          END,
                      p_uom_operativa_id              => v_cmp.uom_operativa_id,
                      p_factor_to_base                => v_cmp.factor_to_base,
                      p_posticipa_al                  => NULL,
                      p_tipo_doc_fiscale_id           => v_cmp.tipo_doc_fiscale_id,
                      p_valuta_id                     => v_cmp.valuta_id,
                      p_area_geografica_id            => v_cmp.area_geografica_id,
                      p_listino_versione_id           => NULL,
                      p_prezzo_bloccato               => true,
                      p_pricing_mode                  => 'FIXED',
                      p_prezzo_da_riallineare         => false,
                      p_stato_approvazione            => 'APPROVATA',
                      p_stato_emissione               => 'NON_EMESSA',
                      -- ⭐ SOURCELESS DI PROPOSITO, e questa e' l'unica riga di
                      --    questa chiamata che ha bisogno di essere spiegata.
                      --    Una RETTIFICA non nasce da un documento: nasce CONTRO una
                      --    commessa. Il reso c'e', e viaggia nel SEGMENTO
                      --    (DDT:<uid>:R:<riga>#RET:<n>), ma non e' la sua sorgente.
                      -- ⛔ E non e' una scelta libera: il CHECK
                      --    chk_commesse_attivita_sorgente_pair impone la coppia
                      --    TUTTA-NULL o TUTTA-PIENA, quindi valorizzarne una sola —
                      --    la tentazione di chi passa di qui e pensa «il DDT lo
                      --    conosco» — solleverebbe. E valorizzarle entrambe col DDT
                      --    non solleverebbe affatto: cambierebbe in silenzio il
                      --    GRUPPO FATTURABILE.
                      -- ⚠️ LA CONSEGUENZA CHE SORPRENDE, ed e' il motivo per cui il
                      --    commento sta qui e non nel COMMENT della funzione:
                      --    vendite.fn_build_gruppo_fatturabile_key(NULL, NULL, id)
                      --    risponde 'MAN:<commessa_id>', cioe' il gruppo «oneri di
                      --    commessa». Verificato sulla REGOLA e non sui dati il
                      --    2026-08-29: (NULL, NULL, 999) -> 'MAN:999'.
                      --    Il gruppo di una rettifica NON e' il DDT da cui la merce
                      --    e' tornata, ed e' corretto: il gruppo e' l'unita'
                      --    dell'emissione mirata, non del documento. Chi
                      --    «riparasse» questi due NULL col DDT farebbe finire la
                      --    rettifica nel gruppo della merce, senza nessun errore.
                      -- ⭐ Che poi non finisca nella fattura ordinaria lo garantisce
                      --    un'altra cosa ancora: fn_build_fattura_key porta la
                      --    NATURA (rev 2026-08-18). Sono due presidi distinti, e
                      --    vale sapere quale fa cosa.
                      p_sorgente_tipo_id              => NULL,
                      p_sorgente_chiave               => NULL,
                      p_tipo_movimento                => 'RETTIFICA',
                      -- ⭐ P-7: si EREDITA il meta della riga rettificata e ci si
                      --    sovrappone il proprio, invece di enumerare le chiavi da
                      --    copiare. La rettifica e' lo specchio della riga
                      --    rettificata e da lei copia gia' prezzo, IVA, unita' di
                      --    misura e coefficiente: il meta era l'unica cosa che NON
                      --    copiava, e quell'asimmetria era il difetto.
                      --    ⚠️ Il contratto kit (backend _kit_meta.py) ha QUATTRO
                      --    tasti — componente_di, esposto_in_fattura, segment_key,
                      --    coeff_qta — e qui ne arrivava uno solo. Enumerarne due
                      --    in piu' avrebbe messo quei letterali in un TERZO posto,
                      --    per giunta in SQL dove _kit_meta.py non si puo'
                      --    importare: e' esattamente il difetto contro cui quel
                      --    file e' nato («un refuso da una parte produce righe che
                      --    spariscono dall'esposizione in fattura senza un
                      --    errore»). Ereditando, il quinto tasto che qualcuno
                      --    aggiungera' viaggia da solo.
                      --    ⛔ Le TRE chiavi che potrebbero mentire sono coperte:
                      --    `tipo_consumo` lo riscrive comunque
                      --    fn_upsert_commessa_attivita, `segment_key` lo riscrive
                      --    comunque fn_emit_attivita_fatturabili_da_commessa —
                      --    entrambi a destra del `||`, quindi vincono loro — e
                      --    `qta_padre` (rev 2026-10-03) lo riscrive questa stessa
                      --    chiamata, qui sotto.
                      p_meta                          => COALESCE(v_cmp.ca_meta, '{}'::jsonb)
                                                         || jsonb_strip_nulls(jsonb_build_object(
                              'coeff_qta',    v_cmp.coeff_qta,
                              -- ⭐ rev 2026-10-03 (brief-db-bom-flag-quantita-e-kit-in-
                              --    fattura, R-DB-B8): la quantita' PADRE della
                              --    rettifica, NEGATIVA come la quantita' del componente
                              --    (D-NC-2: le due descrivono la stessa attivita').
                              --    v_quota_parte e' gia' in unita' padre. Ereditata, sarebbe
                              --    quella della riga rettificata: positiva e intera, e
                              --    la nota di credito direbbe «+N kit». Solo sui
                              --    componenti: su una riga che non e' di kit la chiave
                              --    non nasce (jsonb_strip_nulls). uom_padre_id resta
                              --    quella ereditata, ed e' giusta.
                              'qta_padre',    CASE WHEN v_cmp.e_componente THEN - v_quota_parte END,
                              'accredito_da', 'RESO_VENDITA',
                              'resi_riga_id', p_resi_riga_id)),
                      p_causale_onere_id              => NULL,
                      p_natura_doc_id                 => v_natura_nc,
                      p_fattura_riga_rettificata_id   => v_cmp.fattura_riga_id
                  ) AS u;

                -- Difesa in profondita': l'accredito e' una CREATE,
                -- non una upsert. Riusa fn_upsert_commessa_attivita
                -- solo per non duplicarne il mapping a 40 parametri,
                -- ma un «update» qui non e' MAI legittimo. Col lock
                -- e il MAX+1 sopra non deve mai scattare: se scatta
                -- e' una regressione.
                IF NOT v_is_new THEN
                    PERFORM script.fn_log_and_raise_error(
                        'vendite','fn_accredita_riga_reso','E_ACCREDITO_SEGMENT_DUPLICATO',
                        jsonb_build_object('resi_riga_id', p_resi_riga_id,
                                           'segment_key',  v_segment_key,
                                           'attivita_id',  v_attivita_id),
                        NULL::uuid, v_segment_key, p_resi_riga_id::text);
                END IF;

                -- Il FATTO e il PRESIDIO, nella stessa riga.
                -- `gruppo` = il segmento della rettifica privato del
                -- suffisso #CMP: identifica l'UNITA' CONSUMATA, cosi'
                -- la quota in unita' di merce si somma una volta per
                -- gruppo e non una volta per componente.
                INSERT INTO vendite.resi_righe_accrediti
                       (resi_riga_id, fattura_riga_rettificata_id,
                        qta, qta_partita, gruppo, commessa_attivita_id, meta)
                VALUES (p_resi_riga_id, v_cmp.fattura_riga_id,
                        v_qta_doc, v_quota_parte,
                        v_seg_ddt || '#RET:' || v_progressivo::text,
                        v_attivita_id,
                        jsonb_build_object('segment_key',      v_segment_key,
                                           'segmento_origine', v_cmp.segment_key,
                                           'etichetta',        v_coda.etichetta))
                RETURNING id INTO v_accredito_id;

                -- Audit: chi, quando, quanto, contro quale riga di
                -- fattura. Senza, la rettifica direbbe COSA e' stato
                -- fatto, non A FRONTE DI COSA.
                INSERT INTO vendite.commesse_attivita_log (commessa_attivita_id, evento, dettaglio)
                VALUES (v_attivita_id, 'ACCREDITO_RICHIESTO',
                        jsonb_build_object(
                            'resi_riga_id',                p_resi_riga_id,
                            'ddt_riga_id',                 v_coda.ddt_riga_id,
                            'ordine_riga_id',              v_coda.ordine_riga_id,
                            'etichetta',                   v_coda.etichetta,
                            'accredito_dovuto',            v_coda.accredito_dovuto,
                            'fattura_riga_rettificata_id', v_cmp.fattura_riga_id,
                            'prezzo_copiato',              v_prezzo,
                            'qta_documento',               v_qta_doc,
                            'qta_partita',                 v_quota_parte,
                            'segment_key',                 v_segment_key,
                            'accredito_id',                v_accredito_id));

                accredito_id                := v_accredito_id;
                commessa_attivita_id        := v_attivita_id;
                fattura_riga_rettificata_id := v_cmp.fattura_riga_id;
                qta                         := v_qta_doc;
                qta_partita                 := v_quota_parte;
                RETURN NEXT;
            END LOOP;

            v_progressivo := v_progressivo + 1;
        END LOOP;

        v_residuo     := v_residuo - v_quota;
    END LOOP;

    -- --------------------------------------------------
    -- 8) L'UGUAGLIANZA DI D-NC-6, e il tetto della MERCE.
    --    L'accredito e' sempre PIENO: un residuo che nessuno
    --    puo' chiudere e' la malattia per cui questo cantiere
    --    esiste — la riga che resta in coda a chiedere per
    --    sempre. Meglio non farlo che farlo a meta'.
    --    ⚠️ Sta QUI e non nel guard del ponte perche' la
    --    merce si misura in unita' PADRE: su un kit tre righe
    --    di ponte valgono UNA unita', e un trigger di riga
    --    che le sommasse rifiuterebbe il secondo componente.
    -- --------------------------------------------------
    IF v_residuo > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite','fn_accredita_riga_reso','E_ACCREDITO_QUOTA_NON_COPERTA',
            jsonb_build_object('resi_riga_id',     p_resi_riga_id,
                               'accredito_dovuto', v_coda.accredito_dovuto,
                               'non_coperto',      v_residuo),
            NULL::uuid,
            p_resi_riga_id::text, v_residuo::text, v_coda.accredito_dovuto::text);
    END IF;

    RETURN;
END
$function$

COMMENT ON FUNCTION vendite.fn_accredita_riga_reso(p_resi_riga_id bigint)
IS 'Madre del verbo «accredita»: dalla coda accrediti genera le righe di RETTIFICA in commessa e le registra sul ponte vendite.resi_righe_accrediti, in una sola unita'' atomica. Il documento non nasce qui: nasce nel giro di fatturazione. Un parametro solo: l''accredito e'' sempre pieno, la quantita'' e'' accredito_dovuto della coda del DDT della riga resa (vendite.fn_resi_da_accreditare). La rettifica porta sempre il segmento della SPEDIZIONE (#RET:<n>), anche quando a fatturare e'' stato l''ordine; senza spedizione E_ACCREDITO_SENZA_SPEDIZIONE. Le unita'' fatturanti si consumano dall''ultima fatturata; di ognuna si toglie quanto quella stessa attivita'' ha gia'' accreditato. Una rettifica per riga di fattura: su un kit una per componente, con le quantita'' in unita'' padre. Una riga che il plafond ha coperto in parte ha due parti con due IVA: il reso si divide fra loro in proporzione alle quantita'', in cumulata su piu'' resi, ogni parte col suo #RET. Il prezzo si copia dalla riga di fattura, mai dal listino: il prezzo della riga quando e'' resa per intero, quello concordato (meta.prezzo_unitario_concordato) quando e'' resa in parte e il plafond lo aveva corretto. Sconto e IVA li legge il generatore delle righe dalla riga rettificata. Il meta eredita quello della riga rettificata. Rifiuta il kit senza coefficiente (E_ACCREDITO_KIT_NON_MISURABILE) o senza padre (E_ACCREDITO_KIT_SENZA_PADRE), e l''accredito che non si copre per intero (E_ACCREDITO_QUOTA_NON_COPERTA). Le letture di commesse_attivita entrano da segment_base. Il permesso lo controlla il backend.';
```

</div>

---
{% include-markdown "signature-core.md" %}
