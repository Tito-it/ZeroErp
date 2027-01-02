-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: ALTER TABLE … FORCE ROW LEVEL SECURITY, locale alla
--   transazione — e' il FORCE a rendere l'owner soggetto alle policy, perche'
--   `titodb` non e' superuser e non puo' fare SET ROLE. E la fixture costruisce
--   DUE aziende: un operatore dentro un perimetro non potrebbe crearle.
-- pgTAP test FUNZIONALE RLS — satelliti di vendite.ordini
-- rev 2026-10-25 (brief-db-pgtap-reso-costruito, giro D-4): l'ordine in bozza con la riga di
--   ciascun mondo da dbops.fn_pgtap_crea_ordine_con_righe (DRAFT, 1 x 100), un'azienda alla
--   volta sotto il contesto del suo operatore; poi il contesto si richiude. Resta a mano la
--   riga 99 «intrusione», che e' il caso del test 5.
-- rev 2026-12-08 (brief-db-righe-documento-posizione-descrizione-note, giro 1,
--   D-RD-24): test 10, il cliente legge solo le note che si stampano. Due note
--   sull'ordine di A, una in_stampa e una interna, lette dalla partizione e
--   dal padre (le policy delle due strade sono diverse: si provano entrambe).
--   Slice 20260909-33..35, brief brief-db-perimetro-emittente-righe-documento.md
--
-- Elenco test (plan 10):
--  1) struttura: i cinque satelliti hanno tutte e DUE le vesti della testata
--  2) struttura: e la RLS ACCESA — non basta che la policy esista
--  3) l'operatore A vede la riga del PROPRIO ordine
--  4) ⛔ e NON vede quella di B
--  5) ⛔ SCRITTURA: A non puo' appendere una riga all'ordine di B
--  6) ⛔ senza veste non vede NIENTE — fail-closed
--  7) ⭐ il satellite non e' MAI piu' permissivo della testata: quello che
--        l'operatore vede sulle righe e' un sottoinsieme di cio' che vede
--        sulle testate
--  8) ⭐ la veste CLIENTE: vede la riga del suo ordine (nato da ADMIN: il
--        canale non conta), non quella dell'altro cliente, e nessuna riga il
--        cui ordine non vede
--  9) ⚠️ il risolutore a DUE livelli (riga -> ordine) risale davvero
-- 10) ⭐ la veste CLIENTE legge solo le note da stampare del suo ordine, dalla
--        partizione note_ordini e dal padre vendite.note; l'operatore le
--        legge tutte e due
--
-- ────────────────────────────────────────────────────────────────
-- ⭐ PERCHE' ORDINI HA UN TEST PIU' LUNGO DI PREVENTIVI.
--   La testata ha DUE policy invece di una (l'operatore e il cliente), e i
--   satelliti le rispecchiano tutte. Il rischio nuovo non e' «vedo troppo
--   poco»: e' che un satellite risulti PIU' PERMISSIVO della propria testata.
--   I test 7 e 8 sono li' per quello, uno per veste.
--   rev 2026-12-04 (brief-db-accessi-area-clienti §5.13, lotto G): le policy
--   erano tre, la terza della veste SHOP_CUSTOMER, che chiedeva anche il canale
--   SHOP; la veste e' fusa in CLIENTE e il perimetro del cliente sono i conti
--   del suo ruolo con l'azienda della veste, qualunque canale (20261203-32).
--
-- ⛔ LA FIXTURE SI COSTRUISCE, non si cerca: due aziende con
--   `dbops.fn_pgtap_crea_emittente_operatore()` e due clienti fatturabili con
--   `dbops.fn_pgtap_crea_cliente_ba()`. Cosi' il file misura la stessa cosa su
--   dbdev e su un database ricostruito dai changelog.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

-- ============================================================
-- I due mondi, e un ordine per ciascuno
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE _clienti AS
SELECT m.lato, m.emittente_fiscale_id, c.*
  FROM _mondi m
  -- rev 2026-10-09 (brief-db-esecutivi-ba-coppia): il BA legato all'emittente del
  --   mondo. Il documento porta ora il BA, e il guard emittente <-> BA lo guarda.
  CROSS JOIN LATERAL dbops.fn_pgtap_crea_cliente_ba('RLS ordini ' || m.lato, NULL, m.soggetto_ruolo_id) c;

-- ⚠️ `canale_origine` resta il default ADMIN: il test 8 prova che la veste
--   CLIENTE vede il suo ordine anche se non e' nato dallo shop.
-- ⛔ rev 2026-10-13 (brief-db-articoli-ammessi-per-documento, Lotto 3a): l'articolo
--   si COSTRUISCE. Ordine e bolla ammettono solo merce non solo-componente, e
--   su un database ricostruito il catalogo ha solo i cinque ONERE_* (servizi):
--   cercarlo dava NULL e la riga moriva su E_UOM_MISSING.
CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGTAP-RLS-ORD-SAT', false) AS id;

-- L'ordine di ciascun mondo, in bozza con una riga: lo costruisce l'operatore
-- della sua azienda, un lato alla volta (il builder verifica che il BA sia
-- dell'azienda di chi agisce).
CREATE TEMP TABLE _ordini (lato text, ordine_id bigint, riga_id bigint,
                           emittente_fiscale_id bigint, soggetto_ruolo_id bigint);

DO $ctx_a$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'A'));
END $ctx_a$;
INSERT INTO _ordini
SELECT 'A', b.ordine_id, b.ordine_riga_id, b.emittente_fiscale_id, b.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('RLS ordini A', 'DRAFT',
           p_billing_account_id   => (SELECT billing_account_id FROM _clienti WHERE lato = 'A'),
           p_fatturazione_trigger => 'CONFERMATO',
           p_articolo_id => (SELECT id FROM _art), p_quantita => 1, p_prezzo => 100) b;

DO $ctx_b$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _mondi WHERE lato = 'B'));
END $ctx_b$;
INSERT INTO _ordini
SELECT 'B', b.ordine_id, b.ordine_riga_id, b.emittente_fiscale_id, b.cliente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_ordine_con_righe('RLS ordini B', 'DRAFT',
           p_billing_account_id   => (SELECT billing_account_id FROM _clienti WHERE lato = 'B'),
           p_fatturazione_trigger => 'CONFERMATO',
           p_articolo_id => (SELECT id FROM _art), p_quantita => 1, p_prezzo => 100) b;

-- Il contesto dell'operatore si richiude: lo riapre il blocco $perimetro$.
DO $ctx_chiuso$ BEGIN
    PERFORM set_config('app.ruolo_applicativo', '', false);
    PERFORM set_config('app.current_user_id', '', false);
END $ctx_chiuso$;

CREATE TEMP TABLE _righe AS SELECT o.lato, o.riga_id, o.ordine_id FROM _ordini o;

-- La veste CLIENTE del cliente A (sull'azienda del suo conto), su una credenziale
-- costruita: serve al test 8.
CREATE TEMP TABLE _veste (auth_user_id int, identita_id bigint);
DO $veste$
DECLARE
    v_au int;
BEGIN
    INSERT INTO django.auth_user (
        username, password, is_active, is_staff, is_superuser,
        first_name, last_name, email, date_joined)
    VALUES ('_pgtap_ord_sat_' || substring(md5(clock_timestamp()::text) from 1 for 8),
            '!', true, false, false, '', '', '', now())
    RETURNING id INTO v_au;
    INSERT INTO _veste
    SELECT v_au, dbops.fn_pgtap_crea_veste(
               v_au, (SELECT soggetto_ruolo_id FROM _clienti WHERE lato = 'A'),
               'CLIENTE', NULL, true);
END
$veste$;

-- Le due note dell'ordine di A per il test 10: una si stampa, l'altra e'
-- un'annotazione interna (in_stampa = false).
INSERT INTO vendite.note_ordini
    (target_tipo, target_id, anchor_tipo, posizione, testo, in_stampa, id_stile)
SELECT 'ORDINE_VENDITA', o.ordine_id, 'DOCUMENTO', x.posizione, x.testo, x.in_stampa,
       (SELECT s.id FROM config.note_stili s WHERE s.codice_interno = 'NORMALE')
  FROM _ordini o,
       (VALUES ('HEADER', 'Nota pgTAP da stampare', true),
               ('FOOTER', 'Nota pgTAP interna',     false)) AS x(posizione, testo, in_stampa)
 WHERE o.lato = 'A';

-- ⛔ NESSUNA riga di `ordini_righe_componenti` nella fixture, ed e' una scelta.
--   Un componente pretende `componente_id` verso `catalogo.articoli_componenti`,
--   cioe' una distinta base: 25 righe su dbdev, ZERO su un database ricostruito
--   dai changelog. Costruirne una e' una catena che non appartiene a questa
--   slice, e usarne una esistente renderebbe il file verde qui e saltato la'.
--   ⭐ La risalita a due livelli si prova meglio in un altro modo: il test 9
--   interroga direttamente il risolutore (`ordine_riga`), che e' la cosa da
--   verificare. Non serve una riga per chiedere a una funzione se dice il vero.

-- ============================================================
-- 1..2. La struttura: due vesti per tabella, e l'armamento
-- ============================================================
SELECT is(
    (SELECT count(*)::int FROM pg_policies
      WHERE schemaname = 'vendite'
        AND tablename IN ('ordini_righe', 'ordini_indirizzi', 'note_ordini',
                          'ordini_righe_componenti', 'ordini_righe_fulfillment')),
    10,
    '1. i cinque satelliti portano tutte e due le vesti della testata'
);

-- ⛔ Non e' il doppione del test 1: una policy senza ENABLE sta in pg_policy e
--   non filtra niente. Succede: tre tabelle del database erano cosi'.
SELECT is(
    (SELECT count(*)::int FROM pg_class c
       JOIN pg_namespace n ON n.oid = c.relnamespace AND n.nspname = 'vendite'
      WHERE c.relname IN ('ordini_righe', 'ordini_indirizzi', 'note_ordini',
                          'ordini_righe_componenti', 'ordini_righe_fulfillment')
        AND c.relrowsecurity),
    5,
    '2. e su tutti e cinque la RLS e'' ACCESA, non solo dichiarata'
);

-- ============================================================
-- Il perimetro, esercitato
-- ============================================================
ALTER TABLE vendite.ordini                   FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.ordini_righe             FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.ordini_righe_componenti  FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.note_ordini              FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.note                     FORCE ROW LEVEL SECURITY;

DO $perimetro$
DECLARE
    v_a record;
    v_b record;
    v_n integer;
BEGIN
    SELECT o.*, m.auth_user_id, m.identita_id INTO v_a
      FROM _ordini o JOIN _mondi m ON m.emittente_fiscale_id = o.emittente_fiscale_id
     WHERE o.lato = 'A';
    SELECT o.* INTO v_b FROM _ordini o WHERE o.lato = 'B';

    PERFORM script.fn_pgtap_set_contesto_operatore(v_a.auth_user_id);

    -- Le note dell'ordine di A, con gli occhi dell'operatore: tutte e due.
    PERFORM set_config('pgtap.note_operatore',
        (SELECT count(*) FROM vendite.note_ordini n WHERE n.target_id = v_a.ordine_id)::text
        || '/' ||
        (SELECT count(*) FROM vendite.note n
          WHERE n.target_tipo = 'ORDINE_VENDITA' AND n.target_id = v_a.ordine_id)::text,
        true);

    SELECT count(*) INTO v_n FROM vendite.ordini_righe r WHERE r.ordine_id = v_a.ordine_id;
    PERFORM set_config('pgtap.righe_a', v_n::text, true);
    SELECT count(*) INTO v_n FROM vendite.ordini_righe r WHERE r.ordine_id = v_b.ordine_id;
    PERFORM set_config('pgtap.righe_b', v_n::text, true);

    -- ⭐ L'INVARIANTE: il satellite non puo' essere piu' permissivo della
    --   testata. Si misura sulle righe che l'operatore vede il cui ordine,
    --   invece, non vede: devono essere ZERO.
    SELECT count(*) INTO v_n
      FROM vendite.ordini_righe r
     WHERE NOT EXISTS (SELECT 1 FROM vendite.ordini o WHERE o.id = r.ordine_id);
    PERFORM set_config('pgtap.orfane', v_n::text, true);

    -- ⚠️ La risalita a DUE livelli, chiesta al risolutore invece che alle
    --   righe: e' lui che i componenti useranno, e la sua risposta non dipende
    --   da quali distinte base la macchina contiene.
    PERFORM set_config('pgtap.riga2',
        script.fn_check_user_emittente_scope(v_a.auth_user_id,
            script.fn_resolve_emittente_fiscale_id('ordine_riga', (SELECT riga_id FROM _righe WHERE lato = 'A')))::text
        || '/' ||
        script.fn_check_user_emittente_scope(v_a.auth_user_id,
            script.fn_resolve_emittente_fiscale_id('ordine_riga', (SELECT riga_id FROM _righe WHERE lato = 'B')))::text,
        true);

    -- ⛔ La scrittura sull'ordine altrui.
    BEGIN
        INSERT INTO vendite.ordini_righe
            (ordine_id, riga_nr, articolo_id, descrizione, quantita, qta_operativa, prezzo_unitario)
        VALUES (v_b.ordine_id, 99,
                (SELECT id FROM _art),
                'intrusione', 1, 1, 1.00);
        PERFORM set_config('pgtap.scrittura', 'PASSATA', true);
    EXCEPTION WHEN insufficient_privilege OR check_violation THEN
        PERFORM set_config('pgtap.scrittura', 'RIFIUTATA', true);
    END;

    -- I due ordini escono dalla bozza, ognuno per mano dell'operatore della sua
    -- azienda: il cliente legge l'ordine uscito dalla bozza
    -- (script.fn_scope_ordine_letto_dal_cliente), e la riga di B deve restargli
    -- nascosta per il conto, non perche' l'ordine e' ancora una bozza.
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.ordini', v_a.ordine_id, 'CONFERMATO');
    PERFORM script.fn_pgtap_set_contesto_operatore(
        (SELECT m.auth_user_id FROM _mondi m WHERE m.emittente_fiscale_id = v_b.emittente_fiscale_id));
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.ordini', v_b.ordine_id, 'CONFERMATO');

    -- ⭐ La veste CLIENTE del cliente A, come la darebbe il middleware: la riga
    --   del suo ordine (nato da ADMIN), non quella di B, e nessuna riga il cui
    --   ordine le resta nascosto.
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', true);
    PERFORM set_config('app.current_identita_id', (SELECT identita_id FROM _veste)::text, true);
    PERFORM set_config('app.current_user_id', (SELECT auth_user_id FROM _veste)::text, true);
    PERFORM set_config('pgtap.cliente',
        (SELECT count(*) FROM vendite.ordini_righe r WHERE r.ordine_id = v_a.ordine_id)::text
        || '/' ||
        (SELECT count(*) FROM vendite.ordini_righe r WHERE r.ordine_id = v_b.ordine_id)::text
        || '/' ||
        (SELECT count(*) FROM vendite.ordini_righe r
          WHERE NOT EXISTS (SELECT 1 FROM vendite.ordini o WHERE o.id = r.ordine_id))::text,
        true);
    -- ⭐ Le note dell'ordine di A con gli occhi del cliente: quella da stampare,
    --   dalla partizione e dal padre; mai l'annotazione interna.
    PERFORM set_config('pgtap.note_cliente',
        (SELECT string_agg(n.testo, ',' ORDER BY n.testo) FROM vendite.note_ordini n
          WHERE n.target_id = v_a.ordine_id)
        || ' / ' ||
        (SELECT string_agg(n.testo, ',' ORDER BY n.testo) FROM vendite.note n
          WHERE n.target_tipo = 'ORDINE_VENDITA' AND n.target_id = v_a.ordine_id),
        true);

    -- ⛔ Nessuna veste: fail-closed.
    PERFORM set_config('app.ruolo_applicativo', '', true);
    PERFORM set_config('app.current_identita_id', '', true);
    PERFORM set_config('app.current_user_id', '', true);
    SELECT count(*) INTO v_n
      FROM vendite.ordini_righe r WHERE r.ordine_id IN (v_a.ordine_id, v_b.ordine_id);
    PERFORM set_config('pgtap.senza_veste', v_n::text, true);
END
$perimetro$;

ALTER TABLE vendite.note                     NO FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.note_ordini              NO FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.ordini_righe_componenti  NO FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.ordini_righe             NO FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.ordini                   NO FORCE ROW LEVEL SECURITY;

SELECT is(current_setting('pgtap.righe_a', true), '1',
          '3. l''operatore A vede la riga del proprio ordine');

SELECT is(current_setting('pgtap.righe_b', true), '0',
          '4. e NON vede la riga dell''ordine di un''altra azienda');

SELECT is(current_setting('pgtap.scrittura', true), 'RIFIUTATA',
          '5. e non puo'' appendere una riga all''ordine altrui (WITH CHECK)');

SELECT is(current_setting('pgtap.senza_veste', true), '0',
          '6. senza veste applicativa non vede niente: fail-closed');

SELECT is(current_setting('pgtap.orfane', true), '0',
          '7. nessuna riga visibile il cui ORDINE non lo e'': il satellite non e'' piu'' permissivo della testata');

SELECT is(current_setting('pgtap.cliente', true), '1/0/0',
          '8. la veste CLIENTE vede la riga del suo ordine nato da ADMIN, non quella di B, e nessuna riga il cui ordine non vede');

SELECT is(current_setting('pgtap.riga2', true), 'true/false',
          '9. il risolutore a due livelli risale davvero: vero sulla riga di A, falso su quella di B');

SELECT is(current_setting('pgtap.note_operatore', true) || ' | ' || current_setting('pgtap.note_cliente', true),
          '2/2 | Nota pgTAP da stampare / Nota pgTAP da stampare',
          '10. il cliente legge solo la nota da stampare del suo ordine, dalla partizione e dal padre; l''operatore le legge tutte e due');

SELECT * FROM finish();

ROLLBACK;
