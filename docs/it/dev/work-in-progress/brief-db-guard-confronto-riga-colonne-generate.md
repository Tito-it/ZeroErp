# Brief DB — I guard che confrontano la riga vedono cambiare le colonne generate

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: Tid, col via al giro** (aperto, non iniziato). La regola è decisa (F-2 **a**, Tid, 2026-12-01): nel
confronto fra la riga di prima e quella nuova le colonne generate restano fuori, come le colonne tecniche. Il giro
comincia dal censimento sul corpo dei guard e da un pgTAP che mostra il rifiuto sbagliato. Nasce da F-2 di
[brief-db-storico-continuo-versioni-e-tabelle](../work-done/2026/brief-db-storico-continuo-versioni-e-tabelle.md) (§8.1), portato
qui perché quel brief possa chiudersi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il via al giro e il range | §4 | — |
| 2 | team DB | Censimento sul corpo dei guard; pgTAP rossi; il BB e il ritiro delle copie; guide; prova sullo scratch | §4 | 1 |
| 3 | team DB | `/verifica-db` in una sessione nuova | — | 2 |
| 4 | Tid | Apply, pgTAP col runner, doc rigenerata; commit | — | 3 |
| 5 | team DB | Archiviazione (la suite pgTAP intera prima, la lancia Tid) | — | 4 |

**Decisioni aperte di Tid:** nessuna di modello. ✅ F-2 **a** (Tid, 2026-12-01).
**Da committare:** questo brief.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid e team DB.
>
> **Brief vicini verificati** (2026-12-01, ricerca su «colonna generata», `attgenerated`, `GENERATED ALWAYS` in
> `work-in-progress/`):
> * [brief-db-storico-continuo-versioni-e-tabelle](../work-done/2026/brief-db-storico-continuo-versioni-e-tabelle.md): l'origine.
>   Ha estratto il BB delle colonne tecniche (`script.fn_colonne_tecniche`, blocco A1) che i guard usano, e ha portato
>   lo storico ad `AFTER` (giro C), che risolve lo stesso difetto per lo storico. Per i guard la strada non vale: devono
>   fermare la modifica prima che sia scritta. Si chiude prima di questo, che parte dal corpo vivo che lascia.
> * `brief-db-reseller`, `brief-db-revisione-anagrafiche`, `analisi-db-magazzino-carico-e-scarico`: nominano colonne
>   generate (`validita`, `id_fiscale_univoco_cf_piva`, una stringa leggibile), per altri temi. Nessuno tocca il
>   confronto della riga nei guard.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sul BB e su sette guard del censimento, 2026-12-01):
> `storicizzazione-tabelle`, nota `dbzero/storico/_tabelle-storico` (il BB); `emittenti-fiscali`,
> `generazione-cliente`, `gestione-delle-istanze-utility`, nota `anagrafiche/_emittente-del-billing-account`
> (`trgfn_prevent_modification_generic`); `gestione-contratti` (`trgfn_doc_testata_lock_fuori_bozza`). Esiti
> **preliminari**: si danno al giro, sul censimento completo. **Orfani**: `script.fn_colonne_audit`,
> `script.fn_doc_lock_regola`, `script.trgfn_righe_guard_esclusione_immutabile`, i guard dei listini e
> `catalogo.trgfn_uom_guard_storia`. Si guarda al giro se sono concetti del dominio o dettagli interni.

## 0. Il piano da percorrere

**Le decisioni**
- [x] F-2 **a**: le colonne generate fuori dal confronto della riga, come le tecniche (Tid, 2026-12-01)

**Il giro**
- [ ] Il via e il range (Tid)
- [ ] Censimento sul corpo vivo: quali guard confrontano la riga intera (o una sua parte che contiene colonne
  generate), su quali tabelle, e in che direzione sbagliano (§3)
- [ ] pgTAP rossi: un salvataggio identico, e un cambio vero, su una tabella con colonne generate, per ogni guard
  che sbaglia
- [ ] Il BB: l'elenco delle colonne fuori dal confronto per una tabella; le copie si ritirano nello stesso giro, la
  sezione `BEFORE` dello storico compresa (§4)
- [ ] Guide, note, pagine `manual/`; prova sullo scratch e regressione
- [ ] `/verifica-db`; apply (Tid); commit
- [ ] Archiviazione

## 1. Il problema, sul modello

Una colonna **generata** la calcola il database dalle altre colonne della riga. PostgreSQL la calcola **dopo** i
trigger `BEFORE`: in un `BEFORE UPDATE`, la riga nuova (`NEW`) la porta vuota, la riga di prima (`OLD`) col valore
salvato. Un guard `BEFORE` che si chiede «la modifica cambia qualcosa?» confrontando le due righe intere vede quindi
cambiare la colonna generata **sempre**, anche quando l'utente salva la riga identica.

Il guard che sbaglia di più è quello di immutabilità: «questa riga non si tocca più» (un contratto fuori bozza, una
versione di listino pubblicata). Un salvataggio identico, che deve passare, viene rifiutato.

Il fatto è provato per lo storico (il civico, `indirizzo_normalizzato`, §8.1 del brief d'origine). Per lo storico la
cura è stata l'`AFTER`. Un guard deve fermare la modifica prima che sia scritta, quindi resta `BEFORE`, e la cura è
nel confronto.

## 2. La decisione

✅ **F-2 a** (Tid, 2026-12-01): una colonna generata è funzione delle altre colonne della riga. Se nessuna di quelle
cambia, non cambia nemmeno lei, quindi lasciarla fuori dal confronto non nasconde nessun cambio vero. È lo stesso
argomento delle colonne tecniche. Strada scartata: (b) un limite dichiarato, perché il rifiuto sbagliato arriva
all'utente.

## 3. Fatti di struttura (catalogo dello scratch, 2026-12-01)

Ricerca larga, da restringere al giro: le funzioni trigger PL/pgSQL il cui corpo contiene `to_jsonb(OLD)` e
`to_jsonb(NEW)`, montate `BEFORE` su una tabella con colonne generate. Sono 12 funzioni, su 22 coppie funzione-tabella:

| Funzione | Tabelle (colonne generate) |
| --- | --- |
| `vendite.trgfn_doc_testata_lock_fuori_bozza`, `trgfn_doc_guard_annullo_con_legami`, `trgfn_doc_guard_chiusura_sorgente` | `vendite.contratti` (`validita`, `partecipa_overlap_snapshot`) |
| `vendite.trgfn_listini_versioni_guard_per_stato`, `trgfn_listini_righe_comp_guard_immutabilita_v5` | `vendite.listini_versioni`, `listini_righe_componenti` (`validita`) |
| `script.trgfn_prevent_modification_generic` | `anagrafiche.billing_account`, `documenti.template_asset` (`validita`) |
| `script.trgfn_doc_stato_solo_dal_verbo`, `script.trgfn_guard_emittente_scope` | `vendite.contratti`, `listini_versioni` |
| `dbops.trgfn_prevent_deactivate_if_children` | `anagrafiche.soggetti`, `indirizzi_dettaglio`, `soggetti_titoli_iva`, … |
| `catalogo.trgfn_uom_guard_storia`, `script.trgfn_righe_guard_articolo_ammesso`, `script.trgfn_seed_primo_impianto` | `catalogo.articoli_uom_operativa`, `vendite.promo_articoli`, `config.utilities_tipi_ruolo` |

⚠️ **Non è ancora un elenco di difetti**: la ricerca dice che il corpo serializza le due righe, non che le confronti
intere. Alcuni guard confrontano solo certe chiavi, o serializzano per scrivere un contesto d'errore. Il censimento
del giro legge il corpo di ognuno e dà l'esito: sbaglia (pgTAP rosso), non sbaglia (perché). L'elenco è una
fotografia datata, e il numero non decide niente: la regola vale anche se sbaglia un guard solo, anche su una tabella
che oggi non ha colonne generate.

## 4. Il giro, a grandi linee

* **Il BB.** Oggi `script.fn_colonne_tecniche()` dà le colonne che il database riscrive a ogni salvataggio. Al
  confronto di una riga servono quelle **più** le colonne generate di **quella** tabella: è una domanda sulla tabella,
  non una costante. La sezione `BEFORE` di `script.trgfn_storico_generic` la calcola già sul posto (`pg_attribute.attgenerated`,
  `20261130-01`): con i guard diventa la seconda occorrenza, e per la regola del 2 si estrae in un BB in `script` che
  prende la tabella (`TG_RELID`), letto dallo storico e dai guard. La forma e il nome li propone il giro.
* **Il ritiro delle copie**, nello stesso giro: i guard che confrontano la riga leggono il BB al posto della loro
  esclusione.
* **pgTAP**, rossi prima dei changeSet: il salvataggio identico passa; un cambio vero di una colonna da cui la
  generata deriva è ancora visto (il guard non diventa cieco).

## Registro

| Data | Chi | Che cosa |
| --- | --- | --- |
| 2026-12-01 | Tid | F-2 **a**, da `brief-db-storico-continuo-versioni-e-tabelle` §8.1: le colonne generate fuori dal confronto della riga nei guard. Brief aperto, non iniziato, perché il brief d'origine possa chiudersi |
