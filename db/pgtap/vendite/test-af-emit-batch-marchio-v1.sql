-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: il pull FIRMA cio' che consegna — vendite.attivita_fatturabili.emit_batch_id
-- Piano: brief-residuo-fatturabili-e-bandiere-esito-parziale, sezione 9 (D1+D2)
-- ------------------------------------------------------------
-- Cosa presidia questo file
--   La promessa del marchio, che e' una sola:
--
--     ⭐ una riga di attivita_fatturabili ricorda QUALE GIRO l'ha consegnata,
--        anche dopo essere stata liberata da un giro disfatto.
--
--   Senza quella memoria una riga liberata e' indistinguibile da una appena
--   consegnata, la select la raccoglie per COORDINATE, e la commessa che il
--   pull ha RESPINTO viene fatturata lo stesso — senza nessun errore. E' il
--   difetto D1, visto in collaudo il 2026-09-04 (lotti 10140/10141).
--
-- 🔴 IL TEST CHE VALE DI PIU' E' IL 5, e non il 4.
--   Il 4 verifica che il pull marchi cio' che INSERISCE: e' la meta' facile,
--   e da sola non chiude niente. Il 5 verifica il ramo di UPDATE su una riga
--   LIBERATA — cioe' esattamente il residuo. E' li' che il difetto vive: le
--   tre righe del collaudo (26828/26829/26830) erano nate da un giro, sono
--   sopravvissute a una riapertura e a un annullo, ed erano ancora li'.
--   ⛔ Un test che marchia solo all'INSERT sarebbe verde e non direbbe niente:
--   in un giro di collaudo l'INSERT non passa quasi mai, perche' la riga c'e'
--   gia' dal giro precedente.
--
-- ⚠️ IL 6 E' IL SUO CONTRARIO, e serve altrettanto.
--   Un chiamante SENZA giro (i pgTAP storici a 4 argomenti, il backend
--   finche' non passa il parametro) non deve poter SMARCHIARE una riga gia'
--   marchiata. Se lo facesse, ogni chiamata di servizio riporterebbe righe
--   marchiate allo stato anonimo, e il difetto rientrerebbe dalla finestra
--   senza che nessuna riga di codice lo dica.
--
-- rev 2026-12-29: la commessa si costruisce (sorgente ROOT e attivita' approvata), prima si
--   cercava nei dati: su un database vuoto il file saltava 5 casi e usciva rosso dal piano.
-- ------------------------------------------------------------
-- Indice test
-- 1) La colonna emit_batch_id esiste, e uuid e nullable
-- 2) La firma del pull porta p_emit_batch_id
-- 3) Fixture: una commessa con lavoro da consegnare e ancora niente di consegnato
-- 4) Il pull con un giro MARCHIA le righe che consegna (ramo INSERT)
-- 5) 🔴 RI-ADOZIONE: una riga LIBERATA viene rimarchiata dal giro successivo
-- 6) ⚠️ Un pull SENZA giro non smarchia cio' che un giro aveva marchiato
-- 7) La vista di presidio elenca la riga senza giro e non quella marchiata
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Un trigger DEFERRABLE INITIALLY DEFERRED scatta al COMMIT, e qui il COMMIT
--   non arriva mai (si chiude in ROLLBACK): sarebbero saltati in silenzio, e il
--   file sarebbe verde per sottrazione.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: il test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(7);

-- ============================================================
-- Strutturali (girano sempre)
-- ============================================================

-- Nullable, e non e' una mezza misura: alle righe di oggi un giro non si puo'
-- attribuire senza inventarlo. Il NULL e' l'informazione «nessun giro
-- rivendica questo lavoro», che e' cio' che dbops.vw_af_senza_giro elenca.
SELECT ok(
  EXISTS (
    SELECT 1 FROM information_schema.columns
     WHERE table_schema = 'vendite' AND table_name = 'attivita_fatturabili'
       AND column_name = 'emit_batch_id'
       AND data_type = 'uuid'
       AND is_nullable = 'YES'),
  '1) La colonna emit_batch_id esiste, e uuid e nullable');

-- ⚠️ Si guarda il NOME del parametro, non il conteggio degli argomenti: un
-- sesto parametro aggiunto domani non deve far diventare rosso questo test,
-- ma un parametro RINOMINATO deve.
SELECT ok(
  (SELECT count(*) FROM pg_proc p
     JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'vendite'
      AND p.proname = 'fn_emit_attivita_fatturabili_da_commessa'
      AND pg_get_function_arguments(p.oid) ILIKE '%p_emit_batch_id%') = 1,
  '2) La firma del pull porta p_emit_batch_id');

-- ============================================================
-- Fixture: due commesse con la sorgente ROOT e un'attivita' approvata, non emessa.
--   MARCHIO passa per i giri A e B; ANONIMA viene consegnata senza giro (test 7).
-- ============================================================
CREATE TEMP TABLE tmp_m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('marchio del pull');

CREATE TEMP TABLE tmp_c (caso text, commessa_id bigint);
INSERT INTO tmp_c
SELECT 'MARCHIO', c.commessa_id FROM tmp_m m,
       dbops.fn_pgtap_crea_commessa('marchio del pull', NULL, m.billing_account_id, true, true) c;
INSERT INTO tmp_c
SELECT 'ANONIMA', c.commessa_id FROM tmp_m m,
       dbops.fn_pgtap_crea_commessa('pull senza giro', NULL, m.billing_account_id, true, true) c;

-- I due giri del test. Fissi e diversi fra loro: il 5 confronta il secondo
-- con il primo, e con uuid casuali un fallimento non sarebbe leggibile.
CREATE TEMP TABLE tmp_giri_marchio AS
SELECT '11111111-1111-4111-8111-111111111111'::uuid AS giro_a,
       '22222222-2222-4222-8222-222222222222'::uuid AS giro_b;

-- Le attivita' fatturabili di una commessa: quante, e di quale giro.
CREATE FUNCTION pg_temp.giri(p_caso text) RETURNS text LANGUAGE sql AS $f$
    SELECT count(*) || ':' || coalesce(string_agg(
               CASE af.emit_batch_id WHEN g.giro_a THEN 'A' WHEN g.giro_b THEN 'B'
                                     ELSE coalesce(af.emit_batch_id::text, 'nessuno') END, ','), '-')
      FROM vendite.attivita_fatturabili af, tmp_giri_marchio g
     WHERE af.commessa_id = (SELECT commessa_id FROM tmp_c WHERE caso = p_caso)
$f$;

SELECT is(
    (SELECT count(*)::text FROM vendite.commesse_attivita ca
      WHERE ca.commessa_id = (SELECT commessa_id FROM tmp_c WHERE caso = 'MARCHIO')
        AND ca.stato_approvazione = 'APPROVATA' AND ca.stato_emissione = 'NON_EMESSA')
        || '/' || pg_temp.giri('MARCHIO'),
    '1/0:-',
    '3) Fixture: un''attivita'' approvata da consegnare, niente di gia'' consegnato');

-- ============================================================
-- 4) Il pull con un giro MARCHIA cio' che consegna
-- ============================================================
DO $giro_a$
BEGIN
    PERFORM * FROM vendite.fn_emit_attivita_fatturabili_da_commessa(
        p_commessa_id   => (SELECT commessa_id FROM tmp_c WHERE caso = 'MARCHIO'),
        p_only_approved => true,
        p_dry_run       => false,
        p_gruppi        => NULL,
        p_emit_batch_id => (SELECT giro_a FROM tmp_giri_marchio));
END
$giro_a$;

SELECT is(pg_temp.giri('MARCHIO'), '1:A',
    '4) Il pull con il giro A consegna una riga e la marchia');

-- ============================================================
-- 5) 🔴 LA RI-ADOZIONE — il ramo dove vive il difetto
-- ============================================================
-- Si riproduce il residuo: la riga viene LIBERATA (e' cio' che fanno
-- l'annullo e il ritorno in bozza, via fn_cleanup_fatture_by_ids), quindi
-- resta li' libera e in competenza. Poi passa un ALTRO giro.
-- ⚠️ La liberazione azzera lock_batch_id e NON emit_batch_id: e' il punto
--   dell'intero disegno. Lo dice il marchio letto fra la liberazione e il giro B.
CREATE TEMP TABLE tmp_liberata (giri text);
DO $residuo$
DECLARE v_commessa vendite.commesse.id%TYPE := (SELECT commessa_id FROM tmp_c WHERE caso = 'MARCHIO');
BEGIN
    PERFORM vendite.fn_libera_attivita_fatturabili(ARRAY(
        SELECT id FROM vendite.attivita_fatturabili WHERE commessa_id = v_commessa));
    INSERT INTO tmp_liberata SELECT pg_temp.giri('MARCHIO');
    PERFORM vendite.fn_emit_attivita_fatturabili_da_commessa(
        v_commessa, true, false, NULL, (SELECT giro_b FROM tmp_giri_marchio));
END
$residuo$;

SELECT is((SELECT giri FROM tmp_liberata) || ' -> ' || pg_temp.giri('MARCHIO'), '1:A -> 1:B',
    '5) RI-ADOZIONE: la riga liberata ricorda il giro A, e il giro B la rimarchia');

-- ============================================================
-- 6) ⚠️ Un pull SENZA giro non smarchia
-- ============================================================
-- ⚠️ La chiamata e' a UN argomento, di proposito: e' la forma di chi non conosce il giro.
DO $senza_giro$
DECLARE v_commessa vendite.commesse.id%TYPE := (SELECT commessa_id FROM tmp_c WHERE caso = 'MARCHIO');
BEGIN
    PERFORM vendite.fn_libera_attivita_fatturabili(ARRAY(
        SELECT id FROM vendite.attivita_fatturabili WHERE commessa_id = v_commessa));
    PERFORM vendite.fn_emit_attivita_fatturabili_da_commessa(v_commessa);
    PERFORM vendite.fn_emit_attivita_fatturabili_da_commessa(
        (SELECT commessa_id FROM tmp_c WHERE caso = 'ANONIMA'));
END
$senza_giro$;

SELECT is(pg_temp.giri('MARCHIO'), '1:B',
    '6) Un pull senza giro NON smarchia la riga gia'' marchiata');

-- ============================================================
-- 7) Il presidio elenca la riga di nessun giro, e solo quella
-- ============================================================
SELECT is(
    (SELECT string_agg(c.caso || '=' || (SELECT count(*) FROM dbops.vw_af_senza_giro v
                                          WHERE v.commessa_id = c.commessa_id), ' ' ORDER BY c.caso)
       FROM tmp_c c),
    'ANONIMA=1 MARCHIO=0',
    '7) dbops.vw_af_senza_giro elenca la riga senza giro, non quella marchiata');

SELECT * FROM finish();
ROLLBACK;
