-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_is_super_admin filtro ruolo_applicativo='OPERATORE'
-- Riferimento: migration 20260420-11-01 (§13 guida permessi).
--
-- Semantica post 20-04-2026:
--   fn_is_super_admin(auth_user_id) -> true SOLO se esiste un'identita
--   OPERATORE attiva per quell'user con binding SUPER_ADMIN. Un binding
--   su un'identita non-OPERATORE (scenario patologico) non attiva il
--   bypass.
--
-- ⭐ I soggetti si COSTRUISCONO (regola zero; rev 2026-12-04, brief
--   brief-db-accessi-area-clienti §5.13, G6): il SUPER_ADMIN e l'operatore
--   dai builder dbops.fn_pgtap_crea_operatore_umano (persone: un tecnico non
--   e' mai SUPER_ADMIN), il cliente da dbops.fn_pgtap_crea_cliente_ba, la sua
--   veste da dbops.fn_pgtap_crea_veste. Fino al 2026-12-04 li cercava nei dati
--   e saltava il caso se non li trovava: su un database ricostruito da zero
--   il file passava per skip().
--
-- Indice test (1..4):
--    1. Precondizione: i soggetti costruiti
--    2. User con OPERATORE + binding SUPER_ADMIN attivo (dal builder)
--       -> fn_is_super_admin = true
--    3. User OPERATORE senza binding SUPER_ADMIN -> fn_is_super_admin = false
--    4. User con sola identita CLIENTE: il binding SUPER_ADMIN su
--       quella veste non nasce (E_PROFILO_PERSONALE_SOLO_OPERATORE)
--
-- ⚠️ Rev 2026-11-29: fino al 20261127-49 il caso 4 costruiva il binding
--   SUPER_ADMIN su una veste CLIENTE_PORTALE («tecnicamente ammesso dal
--   modello, nessun guard») e provava che fn_is_super_admin lo ignorasse.
--   Dal 20261127-49 il modello non lo ammette piu': un profilo personale si
--   lega solo a una veste OPERATORE. Il caso diventa il rifiuto; il filtro
--   ruolo_applicativo = 'OPERATORE' di fn_is_super_admin resta come difesa in
--   profondita', e da un pgTAP non si costruisce piu': e' un presidio, non un
--   ramo provato. Il guard e' provato per intero in
--   config/test-profilo-personale-solo-operatore-v1.sql.
--
-- BEGIN; + rollback implicito.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Un trigger DEFERRABLE INITIALLY DEFERRED scatta al COMMIT, e qui il COMMIT
--   non arriva mai (si chiude in ROLLBACK): sarebbero saltati in silenzio, e il
--   file sarebbe verde per sottrazione. IMMEDIATE li riporta a scattare a fine
--   di ogni istruzione. In testa e non in coda: in coda scatterebbero dopo il
--   cleanup, su righe ormai cancellate.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: questo test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner. Senza, con FORCE ROW LEVEL
-- SECURITY disattivo l'owner salta la RLS e il test non la esercita mai.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(4);

-- =========================================================
-- 1) I soggetti, costruiti
-- =========================================================
CREATE TEMP TABLE _t_ctx AS
SELECT (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('SA operatore-only', true) o)  AS super_admin_user_id,
       (SELECT o.auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('Op operatore-only', false) o) AS op_non_admin_user_id,
       (SELECT c.soggetto_ruolo_id FROM dbops.fn_pgtap_crea_cliente_ba('SA operatore-only') c)         AS sr_cl_id;
SET CONSTRAINTS ALL IMMEDIATE;

-- La credenziale del cliente, con la sola veste CLIENTE (l'azienda dal conto).
CREATE TEMP TABLE _t_veste_cl (identita_id bigint);
DO $$
DECLARE v_id int;
BEGIN
    INSERT INTO django.auth_user (
        username, password, is_active, is_staff, is_superuser,
        first_name, last_name, email, date_joined
    )
    VALUES (
        '_pgtap_sa_cp_' || substring(md5(clock_timestamp()::text) from 1 for 8),
        '!', false, false, false, '', '', '', now()
    )
    RETURNING id INTO v_id;
    INSERT INTO _t_veste_cl (identita_id)
    VALUES (dbops.fn_pgtap_crea_veste(v_id, (SELECT sr_cl_id FROM _t_ctx), 'CLIENTE'::config.ruolo_applicativo, NULL, true));
END
$$;

SELECT is(
    (SELECT num_nulls(super_admin_user_id, op_non_admin_user_id, sr_cl_id) FROM _t_ctx)
    + (SELECT (count(*) FILTER (WHERE identita_id IS NULL))::int FROM _t_veste_cl),
    0,
    '1. Precondizione: SUPER_ADMIN, operatore, cliente e la sua veste costruiti'
);

-- =========================================================
-- 2) Il SUPER_ADMIN -> fn_is_super_admin = true
-- =========================================================
SELECT is(
    script.fn_is_super_admin((SELECT super_admin_user_id FROM _t_ctx)),
    true,
    '2. User OPERATORE con binding SUPER_ADMIN -> fn_is_super_admin=true'
);

-- =========================================================
-- 3) User OPERATORE senza binding SUPER_ADMIN
--    -> fn_is_super_admin = false
-- =========================================================
SELECT is(
    script.fn_is_super_admin((SELECT op_non_admin_user_id FROM _t_ctx)),
    false,
    '3. User OPERATORE senza binding SUPER_ADMIN -> fn_is_super_admin=false'
);

-- =========================================================
-- 4) User con sola identita CLIENTE: il binding SUPER_ADMIN su
--    quella veste si ferma (E_PROFILO_PERSONALE_SOLO_OPERATORE).
-- =========================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'SELECT dbops.fn_pgtap_lega_profilo_identita(%s, %s)',
        (SELECT pa.id FROM config.profili_accesso pa WHERE pa.codice = 'SUPER_ADMIN'),
        (SELECT identita_id FROM _t_veste_cl))),
    'E_PROFILO_PERSONALE_SOLO_OPERATORE',
    '4. CLIENTE + binding SUPER_ADMIN -> rifiutato (E_PROFILO_PERSONALE_SOLO_OPERATORE)'
);

SELECT * FROM finish();
ROLLBACK;
