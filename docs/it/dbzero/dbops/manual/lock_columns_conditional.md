## 📘 Documentazione Concettuale – Tabella `dbops.lock_columns_conditional`

> **Ultimo aggiornamento**: 7 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.automation_lock_columns](/dbzero/dbops/tabelle/automation_lock_columns) — i lock che valgono sempre, per ogni riga
>
> Approfondimento viste:
>
> * [dbops.vw_non_editable_fields](/dbzero/dbops/views/vw_non_editable_fields) — i lock statici, che il form riceve insieme a quelli di qui
>
> Approfondimento funzioni:
>
> * [dbops.fn_lucchetto_colonne_origine](/dbzero/dbops/funzioni/fn_lucchetto_colonne_origine) — valuta le regole su una riga: la sede del lucchetto, con l'origine di ogni colonna
> * [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — lo stesso lucchetto come elenco: lo leggono il form e le capability dei documenti
> * [dbops.fn_non_editable_fields](/dbzero/dbops/funzioni/fn_non_editable_fields) — la stessa risposta per il form, per schema e nome di tabella
> * [catalogo.fn_articolo_colonne_struttura](/dbzero/catalogo/funzioni/fn_articolo_colonne_struttura) — legge da qui le colonne strutturali di un articolo
> * [catalogo.fn_articolo_usato](/dbzero/catalogo/funzioni/fn_articolo_usato) — il predicato condiviso dalla regola del form e dal guard
> * [catalogo.fn_articolo_padre_di_distinta_da_oggi](/dbzero/catalogo/funzioni/fn_articolo_padre_di_distinta_da_oggi), [catalogo.fn_articolo_componente_di_distinta_in_vigore](/dbzero/catalogo/funzioni/fn_articolo_componente_di_distinta_in_vigore), [catalogo.fn_articolo_primo_padre_da_oggi](/dbzero/catalogo/funzioni/fn_articolo_primo_padre_da_oggi) — i predicati della distinta, condivisi con il guard
> * [catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva](/dbzero/catalogo/funzioni/trgfn_articoli_guard_flags_struttura_bom_attiva) — il guard che rifiuta, gemello delle regole sulla distinta
> * [catalogo.trgfn_articoli_guard_struttura_se_usato](/dbzero/catalogo/funzioni/trgfn_articoli_guard_struttura_se_usato) — il guard che rifiuta, gemello delle regole sull'uso
> * [anagrafiche.fn_id_fiscale_bloccato](/dbzero/anagrafiche/manual/fn_id_fiscale_bloccato) — la regola di CF e P.IVA di un soggetto, condivisa dal form e dal guard
> * [anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile](/dbzero/anagrafiche/manual/trgfn_soggetti_guard_id_fiscale_immutabile) — il guard che rifiuta, gemello delle regole sui soggetti

---

### 🎯 Scopo Principale

Il registro dei **lock condizionali**: colonne che non si possono modificare solo quando una
condizione sulla riga è vera — per esempio un flag di struttura di un articolo che è padre di una
distinta in vigore, una colonna strutturale di un articolo già usato, o il codice fiscale di un
soggetto già scritto. Serve al **form** e alle **capability dei documenti**: dice quali campi
spegnere per quella riga.

Le regole stanno su due tabelle: `catalogo.articoli` e, dal 2026-11-09,
`anagrafiche.soggetti`.

È il complemento dei lock statici di `dbops.automation_lock_columns`, che valgono sempre. Le due
fonti le unisce `dbops.fn_lucchetto_colonne_origine`, che dice di ogni colonna da quale delle due
viene; il suo elenco, `dbops.fn_lucchetto_colonne`, il form lo legge attraverso
`dbops.fn_non_editable_fields` e le capability dei documenti attraverso
`script.fn_doc_testata_in_stato`. Senza una riga, una regola accesa conta come bloccata.

---

### ⭐ Segnala, non rifiuta

Una regola di qui non ferma nessuna scrittura: a rifiutare il salvataggio è un guard trigger
sulla tabella, che ha la regola scritta per conto suo. La riga di qui è il suo **gemello per il
form**: spegne il campo prima che l'operatore provi a cambiarlo.

Per questo togliere o disattivare una regola non apre la colonna: il guard continua a rifiutare,
e la colonna smette solo di apparire spenta. È la direzione sicura.

⭐ Due copie della stessa regola prima o poi divergono (è successo col giorno di riferimento,
passato da quello del server a quello aziendale in una sola delle due). Per questo una regola
**chiama lo stesso predicato** del guard, e non ne ricopia la condizione:

| Regole su `catalogo.articoli` | Predicato | Guard |
| --- | --- | --- |
| `is_composito`, `requires_serial`: padre di una distinta in vigore o futura | `catalogo.fn_articolo_padre_di_distinta_da_oggi` | check 1 di `trgfn_articoli_guard_flags_struttura_bom_attiva` |
| `is_solo_componente`: componente di una distinta in vigore | `catalogo.fn_articolo_componente_di_distinta_in_vigore` | check 2 dello stesso |
| `is_composito`: componente di una distinta in vigore o futura | `catalogo.fn_articolo_primo_padre_da_oggi` (non NULL) | check 3 dello stesso |
| le otto colonne strutturali: articolo usato | `catalogo.fn_articolo_usato` | `trgfn_articoli_guard_struttura_se_usato` |

| Regole su `anagrafiche.soggetti` | Predicato | Guard |
| --- | --- | --- |
| `codice_fiscale`, `partita_iva`: valore già scritto, e chi agisce non è SUPER_ADMIN | `anagrafiche.fn_soggetto_id_fiscale_bloccato($1::uuid, '<colonna>')`, che chiama `anagrafiche.fn_id_fiscale_bloccato` | `trgfn_soggetti_guard_id_fiscale_immutabile` |

Sui soggetti un campo vuoto resta acceso: si può riempire.

La regola del check 3 aggiunge la sua metà di stato, «l'articolo non è già composito»: nel guard
la stessa condizione è la transizione da falso a vero. Il presidio è
`catalogo/test-distinta-predicati-guard-e-form-v1`: nessuna regola legge la distinta da sé, e form
e guard rispondono uguale.

---

### La condizione

`condition_expr` è un'espressione booleana che si valuta sulla riga: `$1` è l'id della riga,
passato come testo, e il cast al tipo giusto lo fa l'espressione. Vero spegne il campo; falso o
vuoto no. L'id entra come parametro, quindi non può iniettare codice; l'espressione invece si
esegue così com'è scritta, e non deve avere effetti.

La valutazione gira con i diritti e la row level security di chi chiede: le tabelle che
l'espressione legge devono essere leggibili da chi usa il form. Un predicato che deve vedere oltre
la RLS — l'uso di un articolo nei documenti di altre aziende — è una funzione `SECURITY DEFINER`
che la condizione chiama.

---

### Chi scrive e chi legge

* Si scrive **solo da migrazione**: nessuna API espone il registro, e la revisione del codice è
  la protezione dell'espressione. Non c'è una validazione della sintassi.
* ⛔ **Un'espressione legge e non scrive**, e chiama solo funzioni stabili o immutabili: la valuta
  una funzione stabile, ma PostgreSQL non ferma una funzione volatile chiamata da lei. Lo presidia
  `db/pgtap/dbops/test-lucchetto-colonne-v1.sql`, che rifiuta una regola accesa con una chiamata
  volatile diretta, col nome dello schema o senza.
* `enabled` falso spegne la regola senza cancellarla.
* La chiave unica è (`schema_name`, `table_name`, `column_name`, `condition_expr`): più regole
  sulla stessa colonna sono ammesse, e il campo si spegne se una qualsiasi vale.
* ⚠️ C'è un secondo lettore: `catalogo.fn_articolo_colonne_struttura` ricava le colonne
  strutturali di un articolo dalle regole accese di `catalogo.articoli` la cui condizione è,
  testualmente, la chiamata a `catalogo.fn_articolo_usato`. Una regola riscritta con un testo
  diverso esce da quell'elenco.

---

### Test

* `db/pgtap/dbops/test-fn-non-editable-fields-conditional.sql` — le regole sulla distinta: i flag
  spenti per il padre di una distinta in vigore o futura, per il figlio in vigore e per il figlio di una
  distinta futura.
* `db/pgtap/catalogo/test-distinta-predicati-guard-e-form-v1.sql` — le regole sulla distinta chiamano i
  predicati del guard, e per i tre flag form e guard rispondono uguale.
* `db/pgtap/catalogo/test-articolo-usato-struttura-v1.sql` — un articolo usato ha le colonne
  strutturali spente nel form.
* `db/pgtap/catalogo/test-articolo-colonne-struttura-v1.sql` — l'elenco delle colonne strutturali
  letto da qui coincide con quello scritto nel guard.
* `db/pgtap/catalogo/test-distinta-un-livello-e-onere-natura-v1.sql`,
  `db/pgtap/vendite/test-righe-articolo-ammesso-v1.sql` — le regole gemelle dei guard sulla
  distinta a un livello e sul solo componente.
* `db/pgtap/anagrafiche/test-soggetti-id-fiscale-immutabile-v1.sql` — sui soggetti il form spegne
  CF e P.IVA scritti per l'operatore, li lascia accesi al SUPER_ADMIN e lascia acceso un campo
  vuoto; il guard rifiuta gli stessi cambi.

---

### Note di migrazione

* 2026-05-22 — nasce, con le regole sui flag di struttura di un articolo padre o figlio di una
  distinta attiva.
* 2026-10-10 — le regole sulla distinta confrontano col giorno aziendale invece della data del
  server, come il guard.
* 2026-10-13 — entrano la regola del componente che non diventa composito e quelle
  sull'articolo usato (`brief-db-articoli-ammessi-per-documento`); esce la regola del solo
  componente in bozza, assorbita dall'uso.
* 2026-11-08 — perde `data_update` e `user_update`, che nessuno aggiornava: la tabella la
  scrive solo la migrazione (regola dello scrittore, `automazione-db.md` §1.1;
  `brief-db-revisione-dbops`, giro 7-bis).
* 2026-11-08 — le quattro regole sulla distinta chiamano i predicati del guard invece di
  ricopiarne la condizione (`20261109-64`, brief-db-revisione-dbops D28).
* 2026-11-09 — entrano le prime regole fuori da `catalogo.articoli`: `codice_fiscale` e
  `partita_iva` di `anagrafiche.soggetti`, gemelle del guard sull'immutabilità (`20261110-97`,
  `brief-db-revisione-dbops`, S-BE-3).
* 2026-12-06 — il lettore diventa `dbops.fn_lucchetto_colonne`, e le regole arrivano anche alle
  capability dei documenti di vendita (`20261206-49`, brief-db-immutabilita-parla-per-prima
  §10.12).
* 2026-12-07 — il lettore diventa `dbops.fn_lucchetto_colonne_origine`, che distingue la regola dal
  lock vivo; `dbops.fn_lucchetto_colonne` ne dà l'elenco (`20261207-08`, stesso brief §10.17).

---

{% include-markdown "signature-core.md" %}
