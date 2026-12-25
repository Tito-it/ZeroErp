-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: sette asserzioni su otto leggono il CATALOGO e il
--   vocabolario dei legami, che la RLS non filtra. Il test 5 e l unico che
--   CONTA RIGHE, e su quello zero si fonda l eccezione del tipo CONSUMO: sotto
--   RLS uno zero non distingue «la tabella e vuota» da «non la vedo». Da owner
--   il conteggio e una misura. Nessuna copertura RLS si perde: in questo file
--   non ce n era.
-- pgTAP test per Zero ERP
-- Test: la pulizia della fattura fa cio che il vocabolario dei legami dice
--       (piano-db-ritorno-lotto-a-draft.md §5.5; brief-db-fattura-numerata-
--       non-inviata, D-12)
-- ------------------------------------------------------------
-- A cosa serve, in una frase
--   vendite.tipi_legami_fattura dice, per ogni cosa attaccata a una fattura,
--   CHI LA DISFA. Questo file tiene la pulizia e le chiavi esterne
--   responsabili di quella dichiarazione: una riga del vocabolario che dice
--   una cosa mentre il database ne fa un altra lo rende ROSSO.
--
-- ⛔ rev 2026-12-23 — I DUE INVENTARI A MANO SONO RITIRATI
--   Fino a oggi il file portava due elenchi scritti a mano (le figlie di
--   vendite.fatture per tabella, quelle di vendite.fatture_righe per vincolo)
--   con quattro categorie. Il vocabolario dei legami porta la stessa
--   informazione, per colonna, e la leggono anche la funzione
--   vendite.fn_fatture_legami e il pannello: tenerla in due posti voleva dire
--   scrivere due volte ogni tabella nuova. Le categorie di prima si leggono
--   cosi:
--     GESTITA        -> chi_disfa = PULIZIA
--     CASCADE_DB     -> chi_disfa = FATTURA
--     BLOCCO_VOLUTO  -> chi_disfa = RECUPERO, CONTROPARTE o NESSUNO
--     SCOPERTA_NOTA  -> il tipo CONSUMO (NESSUNO), sorvegliato dal test 5
--   ⭐ «Ogni figlia e classificata» e «nessuna voce e sparita dal catalogo»
--   (i vecchi test 1, 2, 6 e 7) stanno ora in
--   db/pgtap/vendite/test-tipi-legami-fattura-v1.sql, test 1 e 2, e coprono
--   anche le figlie dei satelliti (rate, tentativo SDI, atti, atto di fondo):
--   il terzo livello, che qui era un debito dichiarato.
--
-- ⚠️ COME SI REAGISCE A UN ROSSO
--   Non si cambia chi_disfa per far tornare il verde. Si decide che cosa deve
--   succedere a quel legame quando la fattura si disfa, e si allineano il
--   vocabolario, la chiave esterna e la pulizia.
--
-- ⚠️ La chiave e la COLONNA (tabella, colonna, tramite), non la tabella: una
--   tabella puo avere due chiavi esterne verso lo stesso padre con la stessa
--   azione referenziale e il trattamento opposto. vendite.attivita_fatturabili
--   ne ha due verso fatture_righe: una la pulizia la sgancia (ATTIVITA_FATTURATA),
--   l altra non deve toccarla mai (ATTIVITA_DI_RETTIFICA).
--
-- Indice test
-- 1) Il vocabolario e caricato e ha tutti e cinque i valori di chi_disfa
-- 2) PULIZIA: la sede e nominata nella catena della pulizia
-- 3) FATTURA: la chiave esterna e ON DELETE CASCADE
-- 4) Cio che ferma (RECUPERO, CONTROPARTE, NESSUNO) non va via in cascata
-- 5) Il tipo CONSUMO: la tabella e ancora vuota (l eccezione e scaduta se si popola)
-- 6) Il guard che rende quei blocchi una risposta e non un incidente esiste
-- 7) 🔴 PULIZIA di secondo livello: nominata PRIMA del DELETE sul padre
-- 8) fk_attivita_fatturabili_fattura_riga e ancora il muro (NO ACTION)
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo. Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(8);

-- ============================================================
-- I tipi con la loro chiave esterna, letta dal catalogo
-- ============================================================
-- La chiave esterna di un tipo: dalla sua sede verso la fattura, o verso il
-- satellite nominato in tramite, sulla sua colonna. Un tipo senza chiave
-- esterna (il numero, la quota di arrotondamento, il PDF per sorgente) ha
-- on_delete NULL. I nomi si confrontano per OID.
CREATE TEMP TABLE tmp_tipi AS
SELECT v.codice_interno, v.chi_disfa, v.tabella, v.tramite,
       to_regclass(v.tabella)::oid AS tab_oid,
       k.conname   AS vincolo,
       k.confdeltype AS on_delete
  FROM vendite.tipi_legami_fattura v
  LEFT JOIN pg_constraint k
         ON k.contype = 'f'
        AND k.conrelid = to_regclass(v.tabella)
        AND k.confrelid = COALESCE(to_regclass(v.tramite)::oid, 'vendite.fatture'::regclass::oid)
        AND EXISTS (SELECT 1 FROM pg_attribute a
                     WHERE a.attrelid = k.conrelid
                       AND a.attnum = ANY (k.conkey)
                       AND a.attname = v.colonna);

-- Il corpo della pulizia: la primitiva PIU le funzioni dei fondi, che la
-- primitiva chiama. Sono piu oggetti ma una catena sola.
-- ⚠️ L ELENCO DELLE FUNZIONI E IL PERIMETRO DEL PRESIDIO, e va esteso ogni
--   volta che un pezzo della pulizia si SPOSTA: una tabella cancellata da una
--   funzione non elencata risulterebbe «non nominata», un rosso per il motivo
--   sbagliato. Storia: 20260831-65 (fn_cancella_fondo_fattura), giro 8 di
--   brief-db-porte-aperte-dalla-sola-guc (fn_applica_cancellazione_fondo_fattura);
--   20261223-92 (fn_svuota_fatture_by_ids: lo svuotamento esce dalla pulizia in
--   un nucleo, che serve anche la procedura di recupero dei numeri).
-- Sono plpgsql: prosrc e il testo com e scritto, coi nomi qualificati.
CREATE TEMP TABLE tmp_corpo AS
SELECT string_agg(p.prosrc, E'\n') AS src
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
 WHERE n.nspname = 'vendite'
   AND p.proname IN ('fn_cleanup_fatture_by_ids',
                     'fn_svuota_fatture_by_ids',
                     'fn_reset_fondi_fattura',
                     'fn_applica_cancellazione_fondo_fattura',
                     'fn_cancella_fondo_fattura');

-- ============================================================
-- 1) Senza il vocabolario i test seguenti sarebbero verdi per sottrazione
-- ============================================================
SELECT is(
  (SELECT string_agg(DISTINCT t.chi_disfa, ',' ORDER BY t.chi_disfa) FROM tmp_tipi t),
  'CONTROPARTE,FATTURA,NESSUNO,PULIZIA,RECUPERO',
  '1) il vocabolario dei legami e caricato, con tutti e cinque i valori di chi_disfa'
);

-- ============================================================
-- 2) «La disfa la pulizia» deve voler dire qualcosa
-- ============================================================
-- Senza questo, bastava scrivere PULIZIA nel vocabolario per avere il verde.
-- ⚠️ Una sede che e la PARTIZIONE di una tabella (vendite.note_fatture, di
--   vendite.note) si cerca anche col nome del padre: la pulizia cancella da li.
SELECT is(
  (SELECT string_agg(t.codice_interno, ', ' ORDER BY t.codice_interno)
     FROM tmp_tipi t, tmp_corpo c
    WHERE t.chi_disfa = 'PULIZIA'
      AND position(t.tabella IN c.src) = 0
      AND NOT EXISTS (
          SELECT 1
            FROM pg_inherits i
            JOIN pg_class pc ON pc.oid = i.inhparent
            JOIN pg_namespace pn ON pn.oid = pc.relnamespace
           WHERE i.inhrelid = t.tab_oid
             AND c.src ~ ('\m' || pn.nspname || '\.' || pc.relname || '\M'))),
  NULL,
  '2) ogni legame che disfa la PULIZIA ha la sede nominata nella catena della pulizia'
);

-- ============================================================
-- 3) «Segue la fattura» vuol dire che ci pensa la chiave esterna
-- ============================================================
SELECT is(
  (SELECT (count(*) FILTER (WHERE t.vincolo IS NOT NULL) > 0)::text || '|'
          || COALESCE(string_agg(t.codice_interno, ', ' ORDER BY t.codice_interno)
                      FILTER (WHERE t.on_delete IS DISTINCT FROM 'c'), '')
     FROM tmp_tipi t
    WHERE t.chi_disfa = 'FATTURA'),
  'true|',
  '3) ogni legame che segue la FATTURA ha la chiave esterna ON DELETE CASCADE'
);

-- ============================================================
-- 4) Un blocco voluto si perde in silenzio
-- ============================================================
-- ⚠️ Se qualcuno mettesse pagamenti.vendite_movimenti in CASCADE, gli incassi
--   verrebbero cancellati insieme alla fattura senza che niente protesti. E il
--   modo peggiore di perdere una difesa: sembra una semplificazione. Vale per
--   tutto cio che ferma un verbo d uscita ordinario: l incasso, la distinta, il
--   riporto, l accredito di un reso, la nota di credito (secondo tetto dell
--   accredito e DatiFattureCollegate della TD04), il plafond e il tentativo SDI.
--   SET NULL sarebbe lo stesso danno in un altra forma: il legame sparisce.
SELECT is(
  (SELECT (count(*) FILTER (WHERE t.vincolo IS NOT NULL) > 0)::text || '|'
          || COALESCE(string_agg(t.codice_interno || ' (' || t.vincolo || ')', ', ' ORDER BY t.codice_interno)
                      FILTER (WHERE t.on_delete IN ('c', 'n', 'd')), '')
     FROM tmp_tipi t
    WHERE t.chi_disfa IN ('RECUPERO', 'CONTROPARTE', 'NESSUNO')),
  'true|',
  '4) cio che ferma (RECUPERO, CONTROPARTE, NESSUNO) non va via in cascata ne si azzera: nessuno l ha degradato'
);

-- ============================================================
-- 5) L eccezione a tempo, e la sua scadenza
-- ============================================================
-- Il tipo CONSUMO e NESSUNO perche la parte dei consumi non e ancora
-- sviluppata: nessuno scrive vendite.attivita_consumi.fattura_id. Il giorno che
-- il flusso si accende, questo test diventa rosso: e quando serve decidere chi
-- stacca il legame e riscrivere la riga del vocabolario.
-- ⚠️ L elenco resta ESPLICITO: e una seconda firma sulla riga del vocabolario.
-- ⛔ E l unica asserzione del file che conta righe: per questo il runner e owner.
SELECT is(
  (SELECT t.chi_disfa FROM tmp_tipi t WHERE t.codice_interno = 'CONSUMO')
  || '|' || (SELECT count(*) FROM vendite.attivita_consumi WHERE fattura_id IS NOT NULL),
  'NESSUNO|0',
  '5) il tipo CONSUMO: nessun consumo e ancora legato a una fattura, l eccezione e ancora valida'
);

-- ============================================================
-- 6) Un blocco senza spiegazione e un incidente; con la spiegazione e una risposta
-- ============================================================
-- ⚠️ Senza il guard, quelle NO ACTION producono un 23503 grezzo a meta lavoro,
--   dentro una funzione che i suoi chiamanti danno per infallibile. Con il
--   guard producono un errore di dominio che dice cosa fare.
-- Il guard e' UNO, e legge i legami (dal 2026-12-23): le due check di prima,
--   una per le rettifiche e una per il plafond consumato, sono ritirate. Deve
--   esistere, essere chiamato dalla pulizia, e leggere vendite.fn_fatture_legami
--   (se tornasse a cercarsi i legami da se', il vocabolario non lo governerebbe
--   piu'). Le due di prima non devono tornare.
SELECT is(
  (to_regprocedure('script.fn_check_fatture_legami_fermano_pulizia(bigint[],bigint[])') IS NOT NULL)::text
  || '|' || (position('fn_check_fatture_legami_fermano_pulizia' IN (SELECT c.src FROM tmp_corpo c)) > 0)::text
  || '|' || (SELECT (position('fn_fatture_legami(' IN p.prosrc) > 0)::text
               FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
              WHERE n.nspname = 'script' AND p.proname = 'fn_check_fatture_legami_fermano_pulizia')
  || '|' || (SELECT count(*) FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
              WHERE n.nspname = 'script'
                AND p.proname IN ('fn_check_fatture_con_rettifiche', 'fn_check_fatture_con_plafond_consumato')),
  'true|true|true|0',
  '6) il guard dei legami esiste, la pulizia lo chiama, legge vendite.fn_fatture_legami, e le due check di prima sono ritirate'
);

-- ============================================================
-- 7) 🔴 «La disfa la pulizia» non vuol dire «nominata»: vuol dire «nominata PRIMA»
-- ============================================================
-- ⛔ E il test che questo file non aveva fino al 2026-08-26: un legame verso
--   la riga era classificato come gestito, e la pulizia lo nominava DOPO aver
--   cancellato il padre, cioe quando il legame era gia morto
--   (brief-db-lavoro-che-non-torna-indietro §8.3 e §9.4).
-- Vale per i legami di secondo livello che passano dalla RIGA, stanno in
--   un altra tabella e non hanno la cascata: quelli la pulizia deve scioglierli
--   prima del DELETE sulle righe.
-- ⭐ Il corpo si legge SENZA I COMMENTI, e della SOLA fn_svuota_fatture_by_ids
--   (dal 20261223-92 il DELETE sulle righe sta nel nucleo, che la pulizia chiama):
--   coi commenti la posizione misurerebbe la prosa, e l unione di piu funzioni
--   non ha un ordine.
SELECT is(
  (WITH corpo AS (
     SELECT regexp_replace(p.prosrc, E'--[^\n]*', '', 'g') AS src
       FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'vendite' AND p.proname = 'fn_svuota_fatture_by_ids')
   SELECT count(*) || '|' || COALESCE(string_agg(t.codice_interno, ', ' ORDER BY t.codice_interno)
                                       FILTER (WHERE NOT (position(t.tabella IN c.src) > 0
                                                          AND position(t.tabella IN c.src)
                                                              < position('DELETE FROM vendite.fatture_righe' IN c.src))), '')
     FROM tmp_tipi t, corpo c
    WHERE t.chi_disfa = 'PULIZIA'
      AND t.tramite = 'vendite.fatture_righe'
      AND t.tabella <> 'vendite.fatture_righe'
      AND t.on_delete IS DISTINCT FROM 'c'),
  '1|',
  '7) i legami di secondo livello che disfa la PULIZIA sono nominati PRIMA del DELETE sulle righe (oggi uno: ATTIVITA_FATTURATA)'
);

-- ============================================================
-- 8) Il muro non si toglie in silenzio
-- ============================================================
-- ⚠️ Un ALTER futuro che riportasse questa FK a ON DELETE SET NULL non
--   renderebbe rosso NIENTE: la pulizia continuerebbe a funzionare (sgancia
--   prima), e si perderebbe solo la difesa contro la porta che nessuno ha
--   ancora scritto. E' la stessa forma di
--   reference_check_tabella_e_guard_funzione_dissentono: il vincolo non si
--   verifica dal nome di cio' che si crede di aver scritto.
--
-- ⛔ E si asserisce la DEFINIZIONE INTERA, non un frammento: `NO ACTION` e' il
--   default e pg_get_constraintdef NON LO STAMPA. Un test scritto come
--   «~ 'NO ACTION'» sarebbe rosso per sempre — e chi lo «aggiusta»
--   invertendolo lo rende verde per sempre. La stringa intera invece fissa
--   anche le colonne, il bersaglio, l'ON UPDATE e il non essere DEFERRABLE.
SELECT is(
  (SELECT pg_get_constraintdef(c.oid)
     FROM pg_constraint c
    WHERE c.conname = 'fk_attivita_fatturabili_fattura_riga'),
  'FOREIGN KEY (fattura_riga_id) REFERENCES vendite.fatture_righe(id) ON UPDATE CASCADE',
  '8) fk_attivita_fatturabili_fattura_riga e ancora il muro: ON DELETE NO ACTION (implicito), ON UPDATE CASCADE, non deferrable'
);

SELECT * FROM finish();

ROLLBACK;
