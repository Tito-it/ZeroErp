## 📘 Documentazione Concettuale – Tabella `pagamenti.sepa_mandati`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — il legame del conto da addebitare
> * [anagrafiche.conti_bancari](/dbzero/anagrafiche/tabelle/conti_bancari) — il conto dietro il legame, da cui viene l'IBAN del mandato
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il primo livello del perimetro del mandato
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — il secondo livello, la singola utenza
> * [dbops.rls_perimetro_debito](/dbzero/dbops/tabelle/rls_perimetro_debito) — dove è registrato il perimetro ancora da decidere
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_sepa_mandati_guard](/dbzero/anagrafiche/funzioni/trgfn_sepa_mandati_guard) — stato `ATTIVO` con data di attivazione, UMR senza spazi, IBAN dal conto del legame
> * [dbops.trgfn_child_requires_non_obsolete_via_ponte](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_via_ponte) — nessun mandato nuovo su un conto ritirato
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — il legame del ruolo, il conto ritirato e i mandati
> * [Uso di obsoleto](/guide/uso-di-obsoleto) — il controllo a due passi sul conto ritirato

---

### 🎯 Scopo Principale

La tabella **`pagamenti.sepa_mandati`** registra i **mandati SEPA** (schemi `CORE` e `B2B`):
l'autorizzazione con cui il debitore permette al creditore di addebitare il proprio conto.

Senza un mandato valido un addebito diretto non si può disporre: è il documento che rende
l'incasso legittimo. Ogni mandato lega un **legame di ruolo** del conto del debitore
(`soggetto_ruolo_conto_id`) a un perimetro, e porta l'`umr`, la *Unique Mandate Reference* che
identifica il mandato verso la banca.

---

### ⚠️ Una struttura senza scrittori

Nessuna funzione del database scrive questa tabella: il ciclo degli addebiti diretti non è
ancora costruito. La struttura c'è, il modello d'uso no, e le regole che seguono vanno rilette
quando quel cantiere si apre. L'applicazione la **legge soltanto**: il mandato si scriverà dal
verbo che quel cantiere costruirà, e oggi lo scrivono solo le fixture dei test.

---

### Il perimetro è a due livelli, e almeno uno c'è

`billing_account_id` e `istanza_utility_id` sono facoltativi uno per uno, ma
`chk_sepa_mandati_perimetro` ne vuole **almeno uno**: un mandato «generale del conto», senza
billing account e senza utenza, non è ammesso.

| BA | Istanza | Significato |
| --- | --- | --- |
| valorizzato | nullo | il mandato vale per un billing account |
| valorizzato | valorizzato | il mandato vale per una singola utenza |
| nullo | valorizzato | ⚠️ ammesso dal vincolo, ma il modello non lo prevede |

Per ogni schema c'è **al più un mandato `ATTIVO`** per billing account e al più uno per utenza
(due indici unici parziali).

---

### 🔒 Il perimetro di lettura non è ancora deciso

La tabella non ha row security. Il predicato che sembra ovvio, il conto, è sbagliato: il
`soggetto_ruolo_conto_id` è il conto del **cliente** da addebitare, non quello dell'azienda,
quindi il perimetro giusto è il billing account. Ma il billing account è facoltativo, e un
mandato senza resterebbe fuori da qualunque policy costruita su quella chiave: prima si decide se
quel nulla sia ammesso davvero. Il debito è registrato in `dbops.rls_perimetro_debito`.

---

### Il ciclo di vita sta nello stato e nelle date, tenuti insieme solo in parte

`stato` nasce `IN_VALIDAZIONE` e vale uno fra `IN_VALIDAZIONE`, `ATTIVO`, `SOSPESO`, `REVOCATO`,
`SCADUTO`. Le tre date `data_firma`, `data_attivazione`, `data_revoca` sono facoltative.

Che cosa il database tiene allineato:

* le date sono in ordine a due a due: la firma non segue l'attivazione e l'attivazione non segue
  la revoca, quando le due date del confronto ci sono (`chk_sepa_mandati_date`);
* un mandato `ATTIVO` ha la data di attivazione (il guard, `E_DATA_ERRATA`).

`creditor_id` è l'identificativo del creditore SEPA; è facoltativo perché di norma è unico per
gestore e configurato altrove.

---

### L'IBAN del mandato è quello del conto del legame

`iban_snapshot` non è un dato che si scrive: il guard lo riscrive a **ogni** scrittura con l'IBAN
del conto dietro il legame nominato da `soggetto_ruolo_conto_id`, e un valore mandato da fuori si
sovrascrive. L'IBAN del conto e il conto del legame hanno il lucchetto; il legame del mandato no
(sotto). `intestatario_snapshot` invece è il dato scritto da chi crea il mandato, e il database
non lo tocca. L'UMR si salva senza spazi.

**Il conto ritirato non prende mandati.** Un mandato nuovo, o lo spostamento di un mandato, su un
legame il cui conto è ritirato è rifiutato (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`); i mandati che
esistono avanzano e si modificano.

---

### ⚠️ Che cosa oggi non copre

* **Il mandato cambia legame, e l'IBAN lo segue.** `soggetto_ruolo_conto_id` non ha un lucchetto:
  spostato il mandato su un altro legame, `iban_snapshot` diventa l'IBAN del nuovo conto, e quello
  con cui il mandato è stato firmato resta solo nello storico.
* **Il legame addebitato non è controllato.** Nessuna regola sull'uso del legame (va bene anche un
  legame di pagamento di un'azienda), né sull'appartenenza del legame e dell'utenza al cliente del
  billing account.
* **L'UMR non è unico**, nemmeno per creditore.
* **Le date non si confrontano tutte**: senza data di attivazione, una revoca precedente alla firma
  passa. Nessun vincolo lega `REVOCATO` a `data_revoca`, e un mandato `ATTIVO` può avere
  `data_revoca` valorizzata: chi verifica se un mandato è utilizzabile guarda **entrambi** gli assi.
* **L'utenza senza billing account** è ammessa dal vincolo del perimetro, mentre il modello non la
  prevede.

---

### Codici errore

* `E_DATA_ERRATA`: un mandato `ATTIVO` senza `data_attivazione` (dal guard).
* `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`: mandato nuovo, o spostato, su un legame il cui conto è ritirato.
* `E_PADRE_INESISTENTE`: una chiave esterna scritta punta a una riga che non c'è.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — l'IBAN del mandato è quello
  del conto del legame, qualunque valore si mandi.
* `db/pgtap/anagrafiche/test-conto-bancario-ritirato-v1.sql` — un mandato nuovo su un legame del
  conto ritirato è rifiutato; quello che esiste avanza anche dopo il ritiro.
* `db/pgtap/dbops/test-stati-check-scrittori-v1.sql` — la tabella è esente dal censimento degli
  scrittori di stato, perché scrittori non ne ha.

* `db/pgtap/pagamenti/test-sepa-mandati-date-v1.sql` — un mandato `ATTIVO` senza data di attivazione
  è rifiutato, alla nascita e dopo; l'ordine fra firma, attivazione e revoca.

Nessun test prova le unicità del mandato attivo.

---

### Note di migrazione

* 2026-09-09 — il perimetro di lettura entra nel registro del debito RLS.
* 2026-12-14 — l'applicazione perde la scrittura diretta.
* 2026-09-21 — i valori di `stato` sono dichiarati esenti dal censimento degli scrittori: la
  tabella è candidata a un'analisi sul modello d'uso, da decidere a parte.
* 2026-11-27 — `iban_snapshot` diventa un derivato del conto del legame, scritto dal guard; prima
  il guard ripuliva il valore ricevuto.

---

{% include-markdown "signature-core.md" %}
