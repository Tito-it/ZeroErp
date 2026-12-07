## 📘 Documentazione Concettuale – Funzione `dbops.fn_lucchetto_colonne`

> **Ultimo aggiornamento**: 7 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.lock_columns_conditional](/dbzero/dbops/tabelle/lock_columns_conditional) — le regole di blocco che dipendono dalla riga
> * [dbops.automation_lock_columns](/dbzero/dbops/tabelle/automation_lock_columns) — le colonne bloccate sempre
>
> Approfondimento viste:
>
> * [dbops.vw_non_editable_fields](/dbzero/dbops/views/vw_non_editable_fields) — i blocchi incondizionati, letti dai trigger di lock vivi
>
> Approfondimento funzioni:
>
> * [dbops.fn_lucchetto_colonne_origine](/dbzero/dbops/funzioni/fn_lucchetto_colonne_origine) — la stessa risposta con l'origine di ogni colonna: questa ne è l'elenco
> * [dbops.fn_non_editable_fields](/dbzero/dbops/funzioni/fn_non_editable_fields) — la stessa risposta per il form, per schema e nome di tabella
> * [script.fn_doc_testata_in_stato](/dbzero/script/funzioni/fn_doc_testata_in_stato) — la capability delle testate dei documenti, che la legge per il documento
> * [catalogo.fn_articolo_usato](/dbzero/catalogo/funzioni/fn_articolo_usato) e [anagrafiche.fn_soggetto_id_fiscale_bloccato](/dbzero/anagrafiche/funzioni/fn_soggetto_id_fiscale_bloccato) — due predicati che le regole condizionali condividono coi guard
>
> Guide:
>
> * [Automazione DB](/guide/automazione-db) — §4.1, LOCK_COLUMNS
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — le colonne ferme della testata

---

### 🎯 Scopo Principale

Il **lucchetto di colonna di una riga**: le colonne di una tabella che su quella riga non si
modificano. Restituisce un elenco senza ripetizioni, in ordine alfabetico, e mai nullo: vuoto se
non c'è nessun blocco o se la tabella non esiste.

È l'elenco di `dbops.fn_lucchetto_colonne_origine`, che dice anche **perché** ogni colonna è
ferma (il lock vivo col suo codice, o una regola): le regole che seguono stanno lì, e qui si
leggono. Chi ha bisogno del solo elenco legge questa. La leggono il form, attraverso
`dbops.fn_non_editable_fields`, e le capability dei documenti di vendita, attraverso
`script.fn_doc_testata_in_stato`: una colonna ferma è la stessa per tutti.

---

### Due fonti, una risposta

| Blocco | Da dove | Quando vale |
| --- | --- | --- |
| incondizionato | `dbops.vw_non_editable_fields` (le colonne che un trigger di lock vivo blocca, `codice_interno` compreso) | sempre |
| condizionale | le regole accese di `dbops.lock_columns_conditional` per quella tabella | quando la condizione, valutata sull'identificativo della riga, è vera |

Ogni regola condizionale è un'espressione booleana che riceve l'identificativo della riga come
parametro, passato come testo: la conversione al tipo della chiave la fa l'espressione stessa
(`$1::uuid` per un soggetto, `$1::bigint` per un documento di vendita). L'identificativo entra come
parametro, non incollato nel testo, quindi non può iniettare niente; l'espressione invece viene dal
registro, e la scrive chi scrive il seed. Una condizione che non dà vero (falsa o nulla) non blocca.

⚠️ Un'espressione condizionale che fallisce fa fallire la chiamata intera, non solo la sua regola.

---

### ⭐ Senza una riga

Chi chiede senza una riga (lo stato di un documento in generale, una matrice per stato) non ha una
risposta da dare a una regola condizionale. Allora la regola accesa **conta come bloccata**, senza
valutarla: il form spegne la colonna anche se il database potrebbe accettarla. L'errore va dalla
parte sicura. Le capability dei documenti passano sempre l'id del documento, e la domanda senza
riga resta per chi chiede davvero dello stato.

---

### ⚠️ Annuncia, non difende

La funzione dice che cosa è bloccato; a rifiutare il salvataggio sono i trigger del database. Sono
due difese indipendenti di proposito: se l'annuncio manca, il database rifiuta lo stesso.

⭐ **Perché l'annuncio sia vero, legge le stesse regole di chi difende.** I blocchi incondizionati
vengono dai trigger stessi, quindi coincidono con ciò che l'UPDATE rifiuta. Un blocco condizionale
chiama lo **stesso predicato** del guard che rifiuterebbe la modifica: per l'articolo i predicati
della distinta e `catalogo.fn_articolo_usato`, per il soggetto
`anagrafiche.fn_soggetto_id_fiscale_bloccato`. Una regola che ricopiasse la condizione del guard
prima o poi risponderebbe in un altro modo.

---

### Una condizione legge e non scrive

La funzione è stabile: nella stessa istruzione risponde uguale. Una condizione quindi legge e non
scrive, e chiama solo funzioni che non scrivono (stabili o immutabili). ⚠️ PostgreSQL non lo
impedisce: una funzione che scrive, chiamata da un'espressione, scriverebbe anche da qui. Lo
presidia un pgTAP sul registro, che rifiuta una regola accesa che chiama una funzione volatile,
col nome dello schema o senza. Vede le chiamate dirette: una funzione stabile che a sua volta ne
chiama una volatile è un difetto suo, e da qui non si vede.

---

### Legge con gli occhi di chi chiama

La funzione gira coi privilegi del chiamante: le tabelle che le espressioni condizionali leggono
devono essere leggibili dal ruolo applicativo, e con la row level security accesa le espressioni
vedono solo le righe del perimetro di chi chiama.

---

### Test

* `db/pgtap/dbops/test-lucchetto-colonne-v1.sql` — la riga che soddisfa la regola, l'altra, la
  domanda senza riga; la regola spenta; l'adattatore del form; una regola condizionale su una testata
  di vendita, vista dalla testata e dalla capability per colonna; le capability che passano l'id; il
  presidio delle funzioni volatili, con la regola che lo fa scattare; l'origine, e l'elenco che ne è
  la proiezione.
* `db/pgtap/dbops/test-fn-non-editable-fields-conditional.sql` e
  `db/pgtap/dbops/test-non-editable-fields-dal-lock-vivo-v1.sql` — le due fonti insieme, dal form.
* `db/pgtap/catalogo/test-distinta-predicati-guard-e-form-v1.sql` e
  `db/pgtap/anagrafiche/test-soggetti-id-fiscale-immutabile-v1.sql` — il form e il guard rispondono
  uguale.

---

### Note di migrazione

* 2026-12-06 — nasce dal corpo di `dbops.fn_non_editable_fields`, con la tabella per `regclass`, per
  dare la stessa risposta anche alle capability dei documenti (`20261206-49`,
  brief-db-immutabilita-parla-per-prima §10.12, D-IM-11).
* 2026-12-07 — il corpo passa a `dbops.fn_lucchetto_colonne_origine`, e questa ne diventa la
  proiezione, in `LANGUAGE sql` `BEGIN ATOMIC`; firma e risposta invariate (`20261207-08`, stesso
  brief §10.17, Q-IM-DC-1 (b)).

---

{% include-markdown "signature-core.md" %}
