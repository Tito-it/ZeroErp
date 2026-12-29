-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Regressione: operatore JSONB ? nelle 4 fn_*_riga_componenti_init
-- Bug: ?? (doppio) non riconosciuto da PG anche dentro $function$;
--      fix con ? singolo in migration 20260513-25..28.
--
-- Indice test:
--   1) jsonb ? text: chiave presente -> TRUE  (regression sempre eseguita)
--   2) jsonb ? text: chiave assente  -> FALSE (regression sempre eseguita)
--   3) jsonb ? in blocco PL/pgSQL: lives_ok (replica contesto fn_init)
--   4) fn_preventivo_riga_componenti_init, override di una chiave che non e' un componente:
--      si passa dal listino, nessun crash sull'operatore ?
--   5) override a 0 su un componente obbligatorio -> E_PARAMETRO_INVALIDO
--   6) override con un prezzo valido -> il componente nasce con quel prezzo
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

SELECT plan(6);

-- =========================================================
-- 1) Regressione: jsonb ? text ritorna TRUE se chiave presente
-- =========================================================
SELECT ok(
    ('{"comp-uuid": 99.50}'::jsonb ? 'comp-uuid'),
    '1) jsonb ? text: chiave presente -> TRUE (regression fix ?? bug)'
);

-- =========================================================
-- 2) Regressione: jsonb ? text ritorna FALSE se chiave assente
-- =========================================================
SELECT ok(
    NOT ('{"comp-uuid": 99.50}'::jsonb ? 'altro-uuid'),
    '2) jsonb ? text: chiave assente -> FALSE'
);

-- =========================================================
-- 3) Operatore ? funziona dentro blocco PL/pgSQL
--    Replica il contesto del loop FOR in fn_*_riga_componenti_init.
--    Se il bug ?? fosse presente, questo DO block solleva
--    ERROR 42883: operatore non esiste: jsonb ?? text.
-- =========================================================
SELECT lives_ok(
    $$
    DO $inner$
    DECLARE
        v_overrides jsonb := '{"some-uuid-key": 15.00}'::jsonb;
        v_chiave    text  := 'some-uuid-key';
        v_trovato   boolean;
    BEGIN
        v_trovato := (v_overrides ? v_chiave);
        IF NOT v_trovato THEN
            RAISE EXCEPTION 'jsonb ? non ha trovato la chiave attesa';
        END IF;
    END
    $inner$
    $$,
    '3) jsonb ? in blocco PL/pgSQL: nessuna eccezione (regression ?? bug)'
);

-- =========================================================
-- Fixture dei test 4-6 (rev 2026-12-29: costruita, prima si cercava un kit nei preventivi).
--   Un preventivo in bozza con tre righe, ognuna un kit suo con lo stesso componente
--   obbligatorio. Il cliente ha una categoria tutta sua, senza listino: un componente senza
--   prezzo dato a mano non lo trova, su qualunque database.
-- =========================================================
CREATE TEMP TABLE _p AS
SELECT * FROM dbops.fn_pgtap_crea_preventivo('override dei componenti');

CREATE TEMP TABLE _cat AS
WITH ins AS (
    INSERT INTO anagrafiche.categorie_clienti (codice, codice_interno, descrizione, partecipa_promo)
    SELECT x.sigla, x.sigla, 'Fixture pgTAP: override dei componenti', false
      FROM (SELECT 'PGTAP-OVR-' || substr(md5(clock_timestamp()::text || random()::text), 1, 12) AS sigla) x
    RETURNING id
)
SELECT id FROM ins;
UPDATE anagrafiche.billing_account SET categoria_cliente_id = (SELECT id FROM _cat)
 WHERE id = (SELECT billing_account_id FROM _p);

CREATE TEMP TABLE _cmp AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-OVR-COMP', false) AS id;
CREATE TEMP TABLE _r AS
SELECT v.caso, NULL::bigint AS riga_id,
       dbops.fn_pgtap_crea_articolo('PGT-OVR-' || v.caso, false, p_is_composito => true) AS articolo_id
  FROM (VALUES ('ALTRA'), ('ZERO'), ('PREZZO')) AS v(caso);

INSERT INTO catalogo.articoli_componenti (prodotto_id, componente_id, coeff_qta, valido_dal, obbligatorio)
SELECT r.articolo_id, c.id, 1, script.fn_data_operativa() - 30, true FROM _r r, _cmp c;

DO $righe$
DECLARE
    r      record;
    v_riga bigint;
BEGIN
    FOR r IN SELECT * FROM _r ORDER BY caso LOOP
        INSERT INTO vendite.preventivi_righe
            (preventivo_id, articolo_id, descrizione, qta_operativa, uom_operativa_id, prezzo_unitario, iva_id)
        SELECT (SELECT preventivo_id FROM _p), a.id, 'Fixture pgTAP: ' || r.caso, 1, a.uom_id, 1,
               (SELECT i.id FROM config.iva i WHERE i.attivo AND i.aliquota_iva > 0 ORDER BY i.id LIMIT 1)
          FROM catalogo.articoli a WHERE a.id = r.articolo_id
        RETURNING id INTO v_riga;
        UPDATE _r SET riga_id = v_riga WHERE caso = r.caso;
    END LOOP;
END
$righe$;

-- Chi rifiuta l'inizializzazione di una riga con questi override; NULL = passata.
CREATE FUNCTION pg_temp.init(p_caso text, p_override jsonb) RETURNS text LANGUAGE sql AS $f$
    SELECT dbops.fn_pgtap_codice_errore(format(
        'SELECT vendite.fn_preventivo_riga_componenti_init(%s, %s, script.fn_data_operativa(), %L::jsonb)',
        (SELECT riga_id FROM _r WHERE caso = p_caso),
        (SELECT emittente_soggetto_ruolo_id FROM _p), p_override))
$f$;
CREATE TEMP TABLE _esiti (caso text, errore text);
INSERT INTO _esiti SELECT 'ALTRA',  pg_temp.init('ALTRA', '{"chiave-di-nessun-componente": 50}');
INSERT INTO _esiti SELECT 'ZERO',   pg_temp.init('ZERO',   jsonb_build_object(id::text, 0))  FROM _cmp;
INSERT INTO _esiti SELECT 'PREZZO', pg_temp.init('PREZZO', jsonb_build_object(id::text, 15)) FROM _cmp;

-- =========================================================
-- 4) La chiave non e' di nessun componente: il prezzo si chiede al listino
--    L'operatore ? risponde «no» senza rompersi (col bug ?? sarebbe 42883), e il rifiuto e'
--    quello del listino che non c'e'.
-- =========================================================
SELECT is((SELECT errore FROM _esiti WHERE caso = 'ALTRA'), 'E_CATEGORIA_LISTINO_NON_MAPPATA',
    '4) override di un''altra chiave: il componente passa dal listino, che non c''e''');

-- =========================================================
-- 5) Chiave trovata, prezzo 0 su un componente obbligatorio: rifiutato
-- =========================================================
SELECT is((SELECT errore FROM _esiti WHERE caso = 'ZERO'), 'E_PARAMETRO_INVALIDO',
    '5) override a 0 su un componente obbligatorio: E_PARAMETRO_INVALIDO');

-- =========================================================
-- 6) Chiave trovata, prezzo valido: il componente nasce con quel prezzo (controllo di 4 e 5)
-- =========================================================
SELECT is(
    (SELECT coalesce(errore, 'passa') FROM _esiti WHERE caso = 'PREZZO') || '/' ||
    (SELECT string_agg(trim_scale(c.prezzo_unitario) || ' ' || c.origine_prezzo, ',')
       FROM vendite.preventivi_righe_componenti c
      WHERE c.riga_preventivo_id = (SELECT riga_id FROM _r WHERE caso = 'PREZZO')),
    'passa/15 MANUALE',
    '6) override a 15: il componente nasce a 15, provenienza MANUALE');

SELECT * FROM finish();
ROLLBACK;
