-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- SQL una tantum per Zero ERP — NON e' un changeSet
--
-- La chiave del push dei contratti passa dal mese al giorno d'inizio
-- (brief-db-canone-due-pezzi-nello-stesso-mese §4, D-1 di Tid, 2026-12-19):
--   CONTRATTO:<uid>:R:<riga>:M:<AAAA-MM>[#...]     -> CONTRATTO:<uid>:R:<riga>:D:<AAAA-MM-DD>[#...]
--   CONTRATTO:<uid>:A:<articolo>:M:<AAAA-MM>[#...] -> CONTRATTO:<uid>:A:<articolo>:D:<AAAA-MM-DD>[#...]
-- Le chiavi nuove le scrive script.fn_segment_key dai changeSet 20261218-20 ... -22; queste
-- sono le righe gia' scritte, dati dell'installazione e non catalogo: solo dbdev.
--
-- QUANDO: subito DOPO l'apply di 20261218-16 ... -23, prima di un giro di push dei
--   contratti: fino alla conversione vendite.fn_contratto_canone_pezzi non vede
--   addebitati i pezzi con la chiave al mese, e il lister li ripropone. Da zero (CI,
--   scratch) non serve: le chiavi nascono gia' al giorno.
-- COME:  set -a; . db/internal.env; set +a
--        psql -X -v ON_ERROR_STOP=1 -f <questo file>
--
-- COSA FA (per criterio, non per id; rilanciato non trova piu' niente):
--   Il giorno di una base al mese e' il competenza_dal del suo pezzo: la riga NORMALE,
--   positiva, senza #STO, con quella base (il canone e l'una tantum hanno competenza_dal =
--   inizio del pezzo; i componenti #CMP: di un kit hanno lo stesso giorno). La base nuova
--   sostituisce la vecchia in testa a segment_key, i suffissi (#CMP:, #STO[:<n>]) restano;
--   segment_base e' generata e segue da sola.
--   ⛔ Si ferma, senza scrivere niente, se una base al mese ha piu' giorni fra i suoi pezzi,
--   nessun pezzo, o un giorno fuori dal mese della chiave: sono righe da guardare a mano.
--
-- COSA NON TOCCA: storico.commesse_attivita.snapshot e vendite.commesse_push_log.risultato
--   (la storia di cio' che e' successo, con la chiave di allora); vendite.attivita_fatturabili
--   non porta copie di chiavi dei contratti (censito su dbdev il 2026-12-19).
--
-- ⚠️ I TRIGGER: un UPDATE di commesse_attivita fa scattare guard di riga senza lista di
--   colonne, anche su righe gia' fatturate. Si spengono i trigger UTENTE della tabella solo
--   dentro questa transazione e si riaccendono prima del COMMIT (lo puo' fare il
--   proprietario). Nessuna riga di storico per un cambio tecnico di forma: e' voluto.
-- ------------------------------------------------------------

BEGIN;

CREATE TEMP TABLE una_tantum_basi ON COMMIT DROP AS
SELECT ca.segment_base::text AS base_vecchia,
       count(DISTINCT ca.competenza_dal) FILTER (
           WHERE ca.segment_key::text !~ '#STO'
             AND ca.tipo_movimento = 'NORMALE'
             AND ca.quantita > 0)                    AS giorni,
       min(ca.competenza_dal) FILTER (
           WHERE ca.segment_key::text !~ '#STO'
             AND ca.tipo_movimento = 'NORMALE'
             AND ca.quantita > 0)                    AS giorno
  FROM vendite.commesse_attivita ca
 WHERE ca.segment_base::text ~ '^CONTRATTO:.*:M:[0-9]{4}-[0-9]{2}$'
 GROUP BY ca.segment_base;

\echo 'Basi al mese da guardare a mano (se ce ne sono, la conversione si ferma):'
SELECT b.base_vecchia, b.giorni, b.giorno
  FROM una_tantum_basi b
 WHERE b.giorni <> 1
    OR to_char(b.giorno, 'YYYY-MM') <> substring(b.base_vecchia from ':M:([0-9]{4}-[0-9]{2})$')
 ORDER BY 1;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM una_tantum_basi b
                WHERE b.giorni <> 1
                   OR to_char(b.giorno, 'YYYY-MM') <> substring(b.base_vecchia from ':M:([0-9]{4}-[0-9]{2})$')) THEN
        RAISE EXCEPTION 'Basi al mese senza un giorno solo: elenco sopra. Nessuna chiave convertita.';
    END IF;
END $$;

CREATE TEMP TABLE una_tantum_riepilogo (passo text, righe bigint) ON COMMIT DROP;

ALTER TABLE vendite.commesse_attivita DISABLE TRIGGER USER;

WITH c AS (
    UPDATE vendite.commesse_attivita ca
       SET segment_key = regexp_replace(b.base_vecchia, ':M:[0-9]{4}-[0-9]{2}$',
                                        ':D:' || to_char(b.giorno, 'YYYY-MM-DD'))
                         || substr(ca.segment_key::text, length(b.base_vecchia) + 1)
      FROM una_tantum_basi b
     WHERE ca.segment_base::text = b.base_vecchia
    RETURNING 1)
INSERT INTO una_tantum_riepilogo SELECT 'chiavi dei contratti convertite al giorno', count(*) FROM c;

ALTER TABLE vendite.commesse_attivita ENABLE TRIGGER USER;

\echo 'Riepilogo:'
SELECT * FROM una_tantum_riepilogo;

\echo 'Controllo: chiavi dei contratti rimaste al mese (deve essere zero):'
SELECT count(*) AS al_mese
  FROM vendite.commesse_attivita
 WHERE segment_key::text ~ '^CONTRATTO:[^#]*:M:[0-9]{4}-[0-9]{2}';

COMMIT;
