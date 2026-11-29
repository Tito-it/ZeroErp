## 📘 Documentazione Concettuale – Trigger function `dbops.trgfn_child_requires_non_obsolete_via_ponte`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — figlia cablata: l'azienda dietro il collegamento del billing account
> * [pagamenti.sepa_mandati](/dbzero/pagamenti/tabelle/sepa_mandati) — figlia cablata: il conto dietro il legame del ruolo
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — figlia cablata: il conto dietro il legame del ruolo
>
> Approfondimento funzioni:
>
> * [dbops.trgfn_child_requires_non_obsolete_parent](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_parent) — il guard a un passo: il padre è quello della FK
> * [dbops.fn_trigger_ponte_argomenti](/dbzero/dbops/funzioni/fn_trigger_ponte_argomenti) — la grammatica degli argomenti
> * [dbops.fn_trigger_padre_stato_via_ponte](/dbzero/dbops/funzioni/fn_trigger_padre_stato_via_ponte) — legge ponte e padre, fuori dalla row level security
> * [script.fn_e_obsoleto](/dbzero/script/funzioni/fn_e_obsoleto) — il predicato «ritirato alla data operativa»
> * [script.fn_bersaglio_di_riga](/dbzero/script/funzioni/fn_bersaglio_di_riga) — il bersaglio del padre, dal catalogo dei tipi
>
> Guide:
>
> * [Uso di obsoleto](/guide/uso-di-obsoleto) — l'asse `obsoleto_dal`, e dove è applicato
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — l'azienda ritirata
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — il conto ritirato

---

### 🎯 Scopo Principale

Impedisce di **creare** una riga, o di **cambiarle il ponte**, quando il padre che il ponte nomina è
**ritirato** alla data operativa (`script.fn_e_obsoleto`). È il guard del ritiro per le righe che non
nominano il padre direttamente, ma attraverso un'altra riga:

| Figlia | Ponte | Padre |
| --- | --- | --- |
| `anagrafiche.clienti.billing_account_id` | `anagrafiche.emittenti_fiscali_billing_account` (il collegamento del billing account) | `anagrafiche.emittenti_fiscali` |
| `pagamenti.sepa_mandati.soggetto_ruolo_conto_id` | `anagrafiche.soggetti_ruoli_conti_bancari` (il legame del ruolo) | `anagrafiche.conti_bancari` |
| `pagamenti.enti_incasso.soggetto_ruolo_conto_bancario_id` | `anagrafiche.soggetti_ruoli_conti_bancari` | `anagrafiche.conti_bancari` |

Le righe che esistono restano e avanzano: il controllo scatta alla nascita e al cambio del ponte.

---

### Quando il controllo si fa e quando no

* Una colonna del ponte vuota passa.
* Su un aggiornamento, se la colonna del ponte non cambia il controllo non si fa (`UPDATE OF` scatta anche
  a valore uguale, e il corpo confronta `OLD` e `NEW`).
* Un ponte che non c'è, o che non nomina un padre, passa: lo dicono la FK e il suo messaggio.
* Un padre con `obsoleto_dal` vuoto, o con una data futura (ritiro programmato), si può usare.
* Ponte e padre si leggono con `dbops.fn_trigger_padre_stato_via_ponte`, fuori dalla row level security:
  `anagrafiche.clienti` è sotto RLS, e lo stato di un padre non dipende da chi guarda.

---

### Il cablaggio

Un trigger per relazione, `AFTER INSERT OR UPDATE OF <colonna della figlia>`, con nove argomenti nella
grammatica di `dbops.fn_trigger_ponte_argomenti`, tutti obbligatori: la colonna della figlia; schema e tabella
del ponte; la colonna del ponte che la figlia nomina, che deve avere un indice unico su lei sola; la colonna del
ponte che nomina il padre; schema e tabella del padre; la colonna del padre che il ponte nomina; la colonna
`obsoleto_dal` del padre.

---

### Codici errore

* `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` (conflitto di stato) — il padre è ritirato. Lo stesso codice del guard a
  un passo: per chi riceve il rifiuto «ritirato» è una risposta sola. Il bersaglio sta sul padre; il contesto
  porta `parent_table`, `ref_col`, `ref_val`, `obsoleto_dal`, `ponte_tabella`, `ponte_id` e `campo`.
* `E_TRIGGER_ARGOMENTI_INVALIDI` — il montaggio è fuori grammatica, o nomina una colonna della figlia che non
  c'è, una tabella o una colonna che non esiste, una chiave del ponte che non è unica.

---

### Test

* `db/pgtap/anagrafiche/test-emittente-ritirato-v1.sql` — il cliente nuovo su un billing account che c'è già,
  dell'azienda ritirata (test 7 e 10).
* `db/pgtap/anagrafiche/test-conto-bancario-ritirato-v1.sql` — il mandato e il canale d'incasso nuovi sul legame
  di un conto ritirato, e quelli che esistono che avanzano (test 3, 9-13).

---

### Note di migrazione

* 2026-11-29 — nasce come building block (brief-db-revisione-anagrafiche §27.6 D1-D2). Ritira
  `anagrafiche.trgfn_legame_ruolo_conto_guard_non_ritirato` (2026-11-29, giro del conto bancario), che aveva il
  ponte scritto nel corpo e leggeva da invocante: il cliente ne era la seconda occorrenza. Nel contesto del
  rifiuto la chiave `legame_id` diventa `ponte_id`.

---

{% include-markdown "signature-core.md" %}
